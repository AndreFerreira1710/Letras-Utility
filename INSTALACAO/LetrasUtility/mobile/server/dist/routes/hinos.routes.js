import fs from 'node:fs';
import fsp from 'node:fs/promises';
import { env } from '../config/env.js';
import { fbExecute, fbQueryOne } from '../db/firebird.js';
import { gravarLogSistema } from '../services/audit.js';
import { requireAuth } from '../services/auth-middleware.js';
import { notifyDesktopRefresh } from '../services/desktop-bridge.js';
import { broadcastRealtimeEvent } from '../services/realtime-hub.js';
import { parseIntClamped, parsePositiveInt } from '../utils/parse.js';
import { dtDefaultOptions, dtExpandSynonyms, ensureHinosIndexLoaded, invalidateHinosIndexCache, } from '../services/dtsearch.js';
import { loadHinoDeck } from '../services/hino-pptx.js';
import { desmarcarDoMedley, lerMedley, marcarNoMedley, medleyDisponivel } from '../services/medley.js';
function deckToLegacySlides(deck) {
    const blocks = [];
    for (const s of deck) {
        if (s.kind === 'coro' || s.kind === 'estrofe') {
            blocks.push({
                tipo: s.kind,
                indice: blocks.length + 1,
                texto: s.text,
            });
        }
    }
    return blocks;
}
async function buildHinoDetailResponse(params) {
    const deckRes = await loadHinoDeck({
        caminhoArquivo: params.caminhoArquivo,
        numero: params.numero,
        titulo: params.titulo,
        autor: params.autor,
        letra: params.letra,
    });
    return {
        id: params.id,
        numero: params.numero,
        titulo: params.titulo,
        autor: params.autor,
        pasta: params.pasta,
        caminhoArquivo: params.caminhoArquivo,
        categoria: params.categoria,
        letra: params.letra,
        observacoes: params.observacoes,
        slides: deckToLegacySlides(deckRes.slides),
        deck: deckRes.slides,
        deckSource: deckRes.source,
        dataAtualizacao: params.dataAtualizacao,
    };
}
function parsePastasList(raw, totalHinarios = 0) {
    const text = (raw || '').trim();
    if (!text)
        return null;
    const parts = text
        .split('|')
        .map((p) => p.trim())
        .filter((p) => p.length > 0);
    if (parts.length === 0)
        return null;
    if (totalHinarios > 0 && parts.length >= totalHinarios)
        return null;
    return parts;
}
function mapFieldScope(campo) {
    const c = (campo || 'todos').trim().toLowerCase();
    if (c === 'numero' || c === 'num')
        return 'numero';
    if (c === 'titulo' || c === 'nome')
        return 'titulo';
    if (c === 'letra' || c === 'texto')
        return 'letra';
    if (c === 'autor')
        return 'autor';
    if (c === 'pasta' || c === 'hinario')
        return 'pasta';
    return 'any';
}
function clampMode(raw) {
    const n = Number.parseInt(raw ?? '0', 10);
    if (n === 1 || n === 2 || n === 3)
        return n;
    return 0;
}
function clampSortMode(raw) {
    const n = Number.parseInt(raw ?? '0', 10);
    if (n === 1 || n === 2)
        return n;
    return 0;
}
export async function registerHinosRoutes(app) {
    app.get('/api/hinos/background', async (req, reply) => {
        const bgPath = env.paths.backgroundHino;
        if (!bgPath || !fs.existsSync(bgPath)) {
            return reply.code(404).send({ ok: false, error: 'background_hino.png nao encontrado.' });
        }
        const st = await fsp.stat(bgPath);
        const etag = `W/"${st.size}-${Math.trunc(st.mtimeMs)}"`;
        if (req.headers['if-none-match'] === etag) {
            return reply.header('ETag', etag).code(304).send();
        }
        const buf = await fsp.readFile(bgPath);
        return reply
            .header('Content-Type', 'image/png')
            .header('Cache-Control', 'public, max-age=3600')
            .header('ETag', etag)
            .send(buf);
    });
    app.get('/api/hinos/hinarios', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const { index } = await ensureHinosIndexLoaded(false);
        const counts = new Map();
        for (const doc of index.docs) {
            if (doc.pasta) {
                counts.set(doc.pasta, (counts.get(doc.pasta) || 0) + 1);
            }
        }
        const hinarios = Array.from(counts.entries())
            .sort((a, b) => a[0].localeCompare(b[0]))
            .map(([pasta, total]) => ({ pasta, total }));
        return { ok: true, hinarios };
    });
    app.get('/api/hinos/palavras', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const qs = req.query;
        const { index, totalHinarios } = await ensureHinosIndexLoaded(false);
        const pastasPermitidas = parsePastasList(qs.pastas, totalHinarios);
        const prefixo = (qs.prefixo || '').trim();
        const ocultarCurtas = qs.ocultarCurtas !== '0';
        const limit = parseIntClamped(qs.limit, 200, 10, 400);
        const items = index.getWordFrequencies(pastasPermitidas, prefixo, limit, ocultarCurtas);
        return {
            ok: true,
            totalWords: index.wordCount,
            totalDocs: index.docCount,
            items,
        };
    });
    app.get('/api/hinos/sinonimos', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const qs = req.query;
        const clean = (qs.palavra || '')
            .trim()
            .replace(/["()]/g, '');
        const list = clean ? dtExpandSynonyms(clean) : [];
        const expressao = list.length > 1 ? `(${list.join(' OR ')})` : '(ceu OR gloria OR paraiso)';
        return {
            ok: true,
            palavra: clean,
            sinonimos: list,
            expressao,
        };
    });
    app.post('/api/hinos/reindexar', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const t0 = Date.now();
        const { index, totalHinarios } = await ensureHinosIndexLoaded(true);
        return {
            ok: true,
            totalDocs: index.docCount,
            totalWords: index.wordCount,
            totalHinarios,
            elapsedMs: Date.now() - t0,
        };
    });
    app.get('/api/hinos', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const qs = req.query;
        const rawQ = (qs.q || '').trimStart();
        const q = rawQ.trim();
        const limit = parseIntClamped(qs.limit, 60, 1, 300);
        const offset = parseIntClamped(qs.offset, 0, 0, 1_000_000);
        const t0 = Date.now();
        const { index, totalHinarios } = await ensureHinosIndexLoaded(false);
        const pastasPermitidas = parsePastasList(qs.pastas || qs.pasta, totalHinarios);
        if (q) {
            const opts = {
                ...dtDefaultOptions(),
                mode: clampMode(qs.modo),
                fieldScope: mapFieldScope(qs.campo),
                semAcentos: qs.semAcentos !== '0',
                usarSinonimos: qs.sinonimos === '1',
                usarStemming: qs.stemming === '1',
                fuzziness: Math.max(0, Math.min(10, Number.parseInt(qs.fuzziness ?? '0', 10) || 0)),
                sortMode: clampSortMode(qs.ordenacao),
            };
            const { results, totalHitsAll, parseError } = index.search(rawQ, opts, pastasPermitidas);
            const highlightTokens = index.extractHighlightTokens(rawQ, opts);
            const pageItems = results.slice(offset, offset + limit).map((r) => ({
                id: r.id,
                numero: r.numero,
                titulo: r.titulo,
                autor: r.autor,
                pasta: r.pasta,
                categoria: r.categoria,
                scorePercent: r.scorePercent,
                hitsCount: r.hitsCount,
                snippet: r.snippet,
            }));
            return {
                ok: true,
                total: results.length,
                totalHitsAll,
                parseError,
                elapsedMs: Date.now() - t0,
                highlightTokens,
                limit,
                offset,
                items: pageItems,
            };
        }
        const pastaSet = pastasPermitidas ? new Set(pastasPermitidas) : null;
        const filtered = pastaSet
            ? index.docs.filter((d) => pastaSet.has(d.pasta))
            : index.docs;
        const pageItems = filtered.slice(offset, offset + limit).map((d) => ({
            id: d.idHino,
            numero: d.numero,
            titulo: d.titulo,
            autor: d.autor,
            pasta: d.pasta,
            categoria: d.categoria,
        }));
        return {
            ok: true,
            total: filtered.length,
            totalHitsAll: 0,
            parseError: '',
            elapsedMs: Date.now() - t0,
            highlightTokens: [],
            limit,
            offset,
            items: pageItems,
        };
    });
    app.get('/api/medley', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        return { ok: true, disponivel: await medleyDisponivel(), ...(await lerMedley()) };
    });
    const medleyMudou = async () => {
        notifyDesktopRefresh('hinos');
        broadcastRealtimeEvent('medley_changed', {});
        return { ok: true, disponivel: true, ...(await lerMedley()) };
    };
    app.post('/api/medley/:id', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const id = parsePositiveInt(req.params.id);
        if (!id) {
            return reply.code(400).send({ ok: false, error: 'ID de hino invalido.' });
        }
        if (!(await medleyDisponivel())) {
            return reply.code(409).send({ ok: false, error: 'Atualize o Letras Utility no computador para usar o medley.' });
        }
        await marcarNoMedley(id);
        return medleyMudou();
    });
    app.delete('/api/medley/:id', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const id = parsePositiveInt(req.params.id);
        if (!id) {
            return reply.code(400).send({ ok: false, error: 'ID de hino invalido.' });
        }
        await desmarcarDoMedley(id);
        return medleyMudou();
    });
    app.delete('/api/medley', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        await desmarcarDoMedley();
        return medleyMudou();
    });
    app.get('/api/hinos/:id', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const id = parsePositiveInt(req.params.id);
        if (!id) {
            return reply.code(400).send({ ok: false, error: 'ID de hino invalido.' });
        }
        const h = await fbQueryOne(`SELECT ID_HINO, NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO,
              LETRA_TEXTO, OBSERVACOES,
              CATEGORIA, DATA_ATUALIZACAO
       FROM HINOS
       WHERE ID_HINO = ?`, [id]);
        if (!h) {
            return reply.code(404).send({ ok: false, error: 'Hino nao encontrado.' });
        }
        const letra = (h.LETRA_TEXTO || '').trim();
        return {
            ok: true,
            hino: await buildHinoDetailResponse({
                id: Number(h.ID_HINO),
                numero: (h.NUMERO || '').trim(),
                titulo: (h.TITULO || '').trim(),
                autor: (h.AUTOR || '').trim(),
                pasta: (h.PASTA || '').trim(),
                caminhoArquivo: (h.CAMINHO_ARQUIVO || '').trim(),
                categoria: (h.CATEGORIA || '').trim(),
                letra,
                observacoes: (h.OBSERVACOES || '').trim(),
                dataAtualizacao: h.DATA_ATUALIZACAO,
            }),
        };
    });
    app.put('/api/hinos/:id/letra', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const id = parsePositiveInt(req.params.id);
        if (!id) {
            return reply.code(400).send({ ok: false, error: 'ID de hino invalido.' });
        }
        const body = (req.body || {});
        const letra = (body.letra ?? '').trim();
        if (!letra) {
            return reply.code(400).send({ ok: false, error: 'A letra do hino nao pode ficar vazia.' });
        }
        const existing = await fbQueryOne(`SELECT ID_HINO, NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO,
              OBSERVACOES,
              CATEGORIA
       FROM HINOS
       WHERE ID_HINO = ?`, [id]);
        if (!existing) {
            return reply.code(404).send({ ok: false, error: 'Hino nao encontrado.' });
        }
        const novoTitulo = (body.titulo ?? existing.TITULO ?? '').trim().slice(0, 200) || existing.TITULO;
        const novoAutor = (body.autor ?? existing.AUTOR ?? '').trim().slice(0, 150);
        const novaObs = (body.observacoes ?? existing.OBSERVACOES ?? '').trim();
        const novaCat = (body.categoria ?? existing.CATEGORIA ?? '').trim().slice(0, 80);
        await fbExecute(`UPDATE HINOS
       SET TITULO = ?, AUTOR = ?, LETRA_TEXTO = ?, OBSERVACOES = ?, CATEGORIA = ?, DATA_ATUALIZACAO = CURRENT_TIMESTAMP
       WHERE ID_HINO = ?`, [novoTitulo, novoAutor, letra, novaObs, novaCat, id]);
        invalidateHinosIndexCache();
        void ensureHinosIndexLoaded(true);
        await gravarLogSistema(user.usuario, 'HINOS', 'EDITAR_LETRA', `#${id} ${novoTitulo}`);
        notifyDesktopRefresh('hinos');
        broadcastRealtimeEvent('hino_changed', { id, titulo: novoTitulo });
        return {
            ok: true,
            hino: await buildHinoDetailResponse({
                id: Number(existing.ID_HINO),
                numero: (existing.NUMERO || '').trim(),
                titulo: novoTitulo,
                autor: novoAutor,
                pasta: (existing.PASTA || '').trim(),
                caminhoArquivo: (existing.CAMINHO_ARQUIVO || '').trim(),
                categoria: novaCat,
                letra,
                observacoes: novaObs,
                dataAtualizacao: new Date().toISOString(),
            }),
        };
    });
}
