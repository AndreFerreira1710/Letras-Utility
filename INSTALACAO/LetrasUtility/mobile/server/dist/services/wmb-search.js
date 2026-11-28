import { execFile } from 'node:child_process';
import fs from 'node:fs';
import { createRequire } from 'node:module';
import path from 'node:path';
import { promisify } from 'node:util';
import { env } from '../config/env.js';
import { fbQuery } from '../db/firebird.js';
const execFileAsync = promisify(execFile);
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
let codigoToIdCache = null;
let codigoCacheLoadedAt = 0;
async function ensureCodigoToIdMap() {
    const now = Date.now();
    if (codigoToIdCache && now - codigoCacheLoadedAt < 5 * 60 * 1000) {
        return codigoToIdCache;
    }
    const map = new Map();
    try {
        const rows = await fbQuery('SELECT ID_MENSAGEM, CODIGO FROM WMB_MENSAGENS');
        for (const r of rows) {
            const cod = (r.CODIGO || '').trim().toUpperCase();
            if (cod)
                map.set(cod, Number(r.ID_MENSAGEM));
        }
        codigoToIdCache = map;
        codigoCacheLoadedAt = now;
    }
    catch {
        // fallback empty if Firebird unavailable
    }
    return codigoToIdCache || map;
}
async function enrichMensagemIds(items) {
    if (items.length === 0)
        return items;
    const map = await ensureCodigoToIdMap();
    return items.map((item) => {
        if (item.id_mensagem > 0)
            return item;
        const cod = (item.codigo || '').trim().toUpperCase();
        return {
            ...item,
            id_mensagem: map.get(cod) || 0,
        };
    });
}
/**
 * Busca local instantanea (< 10 ms) em 91.165 paragrafos WMB usando node:sqlite FTS5 + BM25 + IDF.
 */
export async function buscarWmbLocalFts5(consulta, maxResults = 20) {
    const t0 = Date.now();
    const db = getWmbSqliteDb();
    if (!db) {
        return {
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
        success: true,
        resumo,
        total_encontrados: topItems.length,
        resultados: topItems,
        elapsedMs,
    };
}
/**
 * Executa o motor hibrido existente gemini_wmb_search.py (SQLite FTS5 + Gemini)
 * na pasta raiz do Letras Utility, com fallback automatico para buscarWmbLocalFts5.
 */
export async function buscarWmbComIA(consulta) {
    const rootDir = path.resolve(env.paths.wmbSqlite, '..', '..');
    const scriptPath = path.join(rootDir, 'gemini_wmb_search.py');
    try {
        const { stdout } = await execFileAsync('python', [scriptPath, consulta], {
            cwd: rootDir,
            timeout: 45_000,
            maxBuffer: 10 * 1024 * 1024,
            env: {
                ...process.env,
                PYTHONIOENCODING: 'utf-8',
            },
        });
        const text = stdout.trim();
        const start = text.indexOf('{');
        const end = text.lastIndexOf('}');
        if (start < 0 || end <= start) {
            throw new Error('Saida inesperada do motor gemini_wmb_search.py');
        }
        const parsed = JSON.parse(text.slice(start, end + 1));
        parsed.resultados = await enrichMensagemIds(parsed.resultados || []);
        return parsed;
    }
    catch {
        return buscarWmbLocalFts5(consulta, 12);
    }
}
