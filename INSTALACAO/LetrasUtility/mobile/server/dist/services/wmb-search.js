import fs from 'node:fs';
import { createRequire } from 'node:module';
import { env } from '../config/env.js';
import { fbQuery } from '../db/firebird.js';
import { extrairPalavrasBusca } from './termo-busca.js';
import { pedirMotorIA, pedirMotorLocal } from './wmb-motor.js';
const requireNode = createRequire(import.meta.url);
const STOP_WORDS = new Set([
    'a', 'o', 'os', 'as', 'um', 'uma', 'uns', 'umas', 'de', 'do', 'da', 'dos', 'das',
    'em', 'no', 'na', 'nos', 'nas', 'por', 'pelo', 'pela', 'pelos', 'pelas', 'para', 'pra',
    'com', 'como', 'que', 'qual', 'quais', 'quando', 'onde', 'quem', 'e', 'ou', 'se', 'mas',
    'ele', 'ela', 'eles', 'elas', 'eu', 'voce', 'irmao', 'branham', 'mensagem', 'mensagens',
    'fala', 'falou', 'diz', 'disse', 'sobre', 'apos', 'depois', 'ter', 'tinha', 'foi', 'era',
    'estava', 'estavam', 'teve', 'deus', 'senhor', 'quase', 'num', 'numa', 'coisa', 'dia',
    'muito', 'pouco', 'bem', 'aqui', 'ali', 'isso', 'aquilo', 'ser', 'algo', 'tudo',
]);
const FTS_RESERVED = new Set(['AND', 'OR', 'NOT', 'NEAR']);
function normalizarWmb(texto) {
    if (!texto)
        return '';
    return texto
        .toLowerCase()
        .normalize('NFD')
        .replace(/[\u0300-\u036f]/g, '')
        .replace(/[^a-z0-9\s]/g, ' ')
        .replace(/\s+/g, ' ')
        .trim();
}
function sanitizarTokenFts(termo) {
    const norm = normalizarWmb(termo);
    return norm
        .split(' ')
        .filter((w) => w.length > 0 && !FTS_RESERVED.has(w.toUpperCase()))
        .join(' ');
}
function extrairTermosChave(texto) {
    const norm = normalizarWmb(texto);
    const seen = new Set();
    const out = [];
    for (const w of norm.split(' ')) {
        if (!w)
            continue;
        if ((w.length > 2 || /^\d+$/.test(w)) && !STOP_WORDS.has(w) && !FTS_RESERVED.has(w.toUpperCase())) {
            if (!seen.has(w)) {
                seen.add(w);
                out.push(w);
            }
        }
    }
    return out;
}
let sqliteDb = null;
let sqliteTotalDocs = 0;
function getWmbSqliteDb() {
    if (sqliteDb)
        return sqliteDb;
    const dbPath = env.paths.wmbSqlite;
    if (!dbPath || !fs.existsSync(dbPath))
        return null;
    try {
        const sqliteMod = requireNode('node:sqlite');
        sqliteDb = new sqliteMod.DatabaseSync(dbPath, { readOnly: true });
        const row = sqliteDb.prepare('SELECT COUNT(*) AS CNT FROM wmb_paragrafos').get();
        sqliteTotalDocs = Math.max(1, Number(row?.CNT || 91165));
        return sqliteDb;
    }
    catch {
        sqliteDb = null;
        return null;
    }
}
let mensagens = null;
let mensagensLidasEm = 0;
async function mensagensPorCodigo() {
    if (mensagens && Date.now() - mensagensLidasEm < 5 * 60 * 1000)
        return mensagens;
    const rows = await fbQuery('SELECT ID_MENSAGEM, CODIGO, TITULO, ANO, DATA_FORMATADA, LOCAL_SERMAO FROM WMB_MENSAGENS');
    mensagens = new Map(rows.map((r) => [
        (r.CODIGO || '').trim().toUpperCase(),
        {
            id: Number(r.ID_MENSAGEM),
            codigo: (r.CODIGO || '').trim(),
            titulo: (r.TITULO || '').trim(),
            ano: Number(r.ANO || 0),
            data: (r.DATA_FORMATADA || '').trim(),
            local: (r.LOCAL_SERMAO || '').trim(),
        },
    ]));
    mensagensLidasEm = Date.now();
    return mensagens;
}
async function enrichMensagemIds(items) {
    if (items.length === 0)
        return items;
    const map = await mensagensPorCodigo();
    return items.map((item) => ({
        ...item,
        data: (item.data || '').replace(/^(\d{4})(\d{2})(\d{2})$/, '$3/$2/$1'),
        id_mensagem: item.id_mensagem || map.get((item.codigo || '').trim().toUpperCase())?.id || 0,
    }));
}
/**
 * Busca local instantanea (< 10 ms) em 91.165 paragrafos WMB usando node:sqlite FTS5 + BM25 + IDF.
 */
export async function buscarWmbLocalFts5(consulta, maxResults = 20) {
    const t0 = Date.now();
    const padrao = { modo: 'local', final: true, aviso: '', destaques: [] };
    const db = getWmbSqliteDb();
    if (!db) {
        return {
            ...padrao,
            success: false,
            resumo: 'Indice SQLite FTS5 (wmb_index.db) nao encontrado.',
            total_encontrados: 0,
            resultados: [],
            elapsedMs: Date.now() - t0,
        };
    }
    const fraseLimpa = sanitizarTokenFts(consulta);
    const termos = extrairTermosChave(consulta);
    if (!fraseLimpa && termos.length === 0) {
        return {
            ...padrao,
            success: false,
            resumo: 'Consulta vazia.',
            total_encontrados: 0,
            resultados: [],
            elapsedMs: Date.now() - t0,
        };
    }
    const countStmt = db.prepare('SELECT count(*) AS CNT FROM wmb_fts WHERE wmb_fts MATCH ?');
    const wordIdfs = [];
    for (const w of termos.slice(0, 8)) {
        try {
            const r = countStmt.get(`"${w}"`);
            const cnt = Number(r?.CNT || 0);
            if (cnt > 0) {
                const idf = Math.log(sqliteTotalDocs / (cnt + 1.0));
                wordIdfs.push({ word: w, idf, cnt });
            }
        }
        catch {
            // ignore token error
        }
    }
    wordIdfs.sort((a, b) => b.idf - a.idf);
    const ordered = wordIdfs.map((x) => x.word);
    const ancoras = new Set(wordIdfs.filter((x) => x.cnt < 300).map((x) => x.word));
    const ftsParts = [];
    if (fraseLimpa.includes(' ')) {
        ftsParts.push(`"${fraseLimpa}"`);
    }
    if (ordered.length >= 2) {
        for (const other of ordered.slice(1, 4)) {
            ftsParts.push(`NEAR("${ordered[0]}" "${other}", 15)`);
        }
        ftsParts.push(`("${ordered[0]}" AND "${ordered[1]}")`);
        if (ordered.length >= 3) {
            ftsParts.push(`("${ordered[0]}" AND "${ordered[2]}")`);
        }
    }
    for (const t of ordered.slice(0, 5)) {
        ftsParts.push(`"${t}"`);
    }
    if (ftsParts.length === 0 && fraseLimpa) {
        ftsParts.push(`"${fraseLimpa}"`);
    }
    const matchExpr = ftsParts.join(' OR ');
    const searchStmt = db.prepare(`
    SELECT p.codigo, p.titulo, p.ano, p.data, p.local, p.paragrafo, p.texto, bm25(wmb_fts) AS rank
    FROM wmb_fts f
    JOIN wmb_paragrafos p ON p.id = f.rowid
    WHERE wmb_fts MATCH ?
    ORDER BY rank
    LIMIT 80
  `);
    const rows = searchStmt.all(matchExpr);
    const cands = new Map();
    for (const r of rows) {
        const cod = String(r.codigo || '').trim();
        const par = Number(r.paragrafo || 0);
        const txt = String(r.texto || '').trim();
        const txtNorm = normalizarWmb(txt);
        const bm25Rank = Number(r.rank || 0);
        let score = Math.max(15, Math.trunc(Math.abs(bm25Rank) * 8));
        let matchedCnt = 0;
        let hasAncora = false;
        for (const item of wordIdfs) {
            if (txtNorm.includes(item.word)) {
                score += Math.trunc(item.idf * 35);
                matchedCnt += 1;
                if (ancoras.has(item.word))
                    hasAncora = true;
            }
        }
        if (fraseLimpa.includes(' ') && txtNorm.includes(fraseLimpa)) {
            score += 260;
        }
        if (hasAncora && matchedCnt >= 2) {
            score += 180;
        }
        const key = `${cod}:${par}`;
        const existing = cands.get(key);
        if (existing) {
            existing.score += score;
        }
        else {
            cands.set(key, {
                score,
                id_mensagem: 0,
                codigo: cod,
                titulo: String(r.titulo || '').trim(),
                ano: Number(r.ano || 0),
                data: String(r.data || '').trim(),
                local: String(r.local || '').trim(),
                paragrafo: par,
                texto: txt,
            });
        }
    }
    const sorted = Array.from(cands.values()).sort((a, b) => b.score - a.score);
    const topItems = await enrichMensagemIds(sorted.slice(0, Math.max(1, Math.min(60, maxResults))));
    const elapsedMs = Date.now() - t0;
    const resumo = topItems.length > 0
        ? `Encontrados ${topItems.length} parágrafos relevantes em ${elapsedMs} ms (destaque: '${topItems[0].titulo}' §${topItems[0].paragrafo}).`
        : 'Nenhum parágrafo encontrado para os termos pesquisados.';
    return {
        ...padrao,
        success: true,
        destaques: ordered.slice(0, 6),
        resumo,
        total_encontrados: topItems.length,
        resultados: topItems,
        elapsedMs,
    };
}
const motivoDe = (err) => (err instanceof Error ? err.message : String(err));
/** Sem o motor (Python ausente, script fora do lugar), ainda da para achar algo no indice. */
async function semMotor(consulta, err) {
    const res = await buscarWmbLocalFts5(consulta, 20);
    return {
        ...res,
        aviso: `Pesquisa inteligente indisponível neste computador (${motivoDe(err)}). Mostrando a busca simples.`,
    };
}
/**
 * Pesquisa inteligente das Mensagens, em duas etapas como no desktop: a local responde na hora e
 * diz (`final`) se ainda vale perguntar a IA.
 */
export async function pesquisarMensagens(consulta, soLocal) {
    const t0 = Date.now();
    let texto;
    try {
        texto = soLocal
            ? await pedirMotorLocal({ q: consulta, api_key: '', local_only: true }, 90_000)
            : await pedirMotorIA({ q: consulta, api_key: '', local_only: false }, 45_000);
    }
    catch (err) {
        return semMotor(consulta, err);
    }
    const res = JSON.parse(texto);
    const resultados = await enrichMensagemIds(res.resultados || []);
    return {
        success: res.success,
        modo: res.modo === 'ia' ? 'ia' : 'local',
        final: res.final === 'sim',
        aviso: res.aviso || '',
        destaques: (res.destaques || '').split('|').filter(Boolean),
        resumo: res.resumo || '',
        total_encontrados: resultados.length,
        resultados,
        elapsedMs: Date.now() - t0,
    };
}
export async function buscarPalavrasMensagens(opts) {
    let texto;
    try {
        texto = await pedirMotorLocal({
            cmd: 'palavras',
            palavras: extrairPalavrasBusca(opts.consulta).join('|'),
            frase: opts.consulta,
            modo: opts.modo,
            ano_ini: opts.anoIni,
            ano_fim: opts.anoFim,
            ordem: opts.ordem,
            limite: opts.limite,
        }, 30_000);
    }
    catch (err) {
        const res = await semMotor(opts.consulta, err);
        return {
            total: res.resultados.length,
            soPedacos: false,
            contagens: [],
            aviso: res.aviso,
            itens: res.resultados,
        };
    }
    const [cabecalho, ...linhas] = texto.split(/\r?\n/);
    const [total, , pedacos, contagens] = cabecalho.split('\t');
    const map = await mensagensPorCodigo();
    return {
        total: Number(total) || 0,
        soPedacos: pedacos === '1',
        contagens: (contagens || '').split(',').filter(Boolean).map(Number),
        aviso: '',
        itens: linhas.filter(Boolean).map((linha) => {
            const [codigo, paragrafo, ...resto] = linha.split('\t');
            const m = map.get(codigo.trim().toUpperCase());
            return {
                id_mensagem: m?.id || 0,
                codigo,
                titulo: m?.titulo || codigo,
                ano: m?.ano || 0,
                data: m?.data || '',
                local: m?.local || '',
                paragrafo: Number(paragrafo),
                texto: resto.join('\t'),
            };
        }),
    };
}
