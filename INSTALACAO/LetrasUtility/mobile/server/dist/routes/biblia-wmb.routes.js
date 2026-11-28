import { fbExecute, fbNextId, fbQuery, fbQueryOne, fbTransaction } from '../db/firebird.js';
import { requireAuth } from '../services/auth-middleware.js';
import { notifyDesktopRefresh } from '../services/desktop-bridge.js';
import { broadcastRealtimeEvent } from '../services/realtime-hub.js';
import { buscarWmbComIA, buscarWmbLocalFts5 } from '../services/wmb-search.js';
import { parseIntClamped, parsePositiveInt } from '../utils/parse.js';
function foldStr(s) {
    return (s || '')
        .normalize('NFD')
        .replace(/[\u0300-\u036f]/g, '')
        .toLowerCase()
        .trim();
}
export function parseBibliaReferenceInput(raw) {
    const clean = (raw || '').trim().replace(/\s+/g, ' ');
    const m = clean.match(/^([1-3]?\s*[\p{L}.]+)\s+(\d{1,3})(?:\s*[:.,v]\s*(\d{1,3})(?:\s*[-–a]\s*(\d{1,3}))?)?$/iu);
    if (!m)
        return null;
    const bookQuery = foldStr(m[1].replace(/\./g, '').replace(/\s+/g, ''));
    const capitulo = Number(m[2]);
    if (!bookQuery || !Number.isInteger(capitulo) || capitulo < 1)
        return null;
    const vIni = m[3] ? Number(m[3]) : null;
    const vFim = m[4] ? Number(m[4]) : vIni;
    return {
        bookQuery,
        capitulo,
        versiculoIni: vIni && vIni > 0 ? vIni : null,
        versiculoFim: vFim && vFim > 0 ? vFim : null,
    };
}
export async function registerBibliaWmbRoutes(app) {
    /* ===================== BIBLIA ARC & MULTI-VERSAO ===================== */
    app.get('/api/biblia/versoes', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        try {
            const rows = await fbQuery(`SELECT DISTINCT COALESCE(VERSAO, 'ARC') AS VERSAO FROM BIBLIA_VERSICULOS ORDER BY 1`);
            const list = rows.map((r) => (r.VERSAO || 'ARC').trim().toUpperCase()).filter(Boolean);
            return { ok: true, versoes: list.length ? list : ['ARC'] };
        }
        catch {
            return { ok: true, versoes: ['ARC'] };
        }
    });
    app.get('/api/biblia/ref', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const qs = req.query;
        const parsed = parseBibliaReferenceInput(qs.ref || '');
        if (!parsed) {
            return reply.code(400).send({
                ok: false,
                error: 'Formato de referencia invalido. Exemplo: Jo 3:16, Gn 1:1-5, 1Sm 3:4.',
            });
        }
        const livros = await fbQuery('SELECT ID_LIVRO, TESTAMENTO, NOME, ABREVIACAO, QTD_CAPITULOS FROM BIBLIA_LIVROS ORDER BY ID_LIVRO');
        const bq = parsed.bookQuery;
        const matchedBook = livros.find((l) => foldStr(l.ABREVIACAO).replace(/\s+/g, '') === bq) ||
            livros.find((l) => foldStr(l.NOME).replace(/\s+/g, '') === bq) ||
            livros.find((l) => foldStr(l.NOME).replace(/\s+/g, '').startsWith(bq)) ||
            livros.find((l) => foldStr(l.ABREVIACAO).replace(/\s+/g, '').startsWith(bq));
        if (!matchedBook) {
            return reply.code(404).send({
                ok: false,
                error: `Livro biblico nao encontrado para "${qs.ref}".`,
            });
        }
        const livroId = Number(matchedBook.ID_LIVRO);
        const maxCap = Number(matchedBook.QTD_CAPITULOS || 150);
        const capitulo = Math.max(1, Math.min(maxCap, parsed.capitulo));
        const where = ['ID_LIVRO = ?', 'CAPITULO = ?'];
        const params = [livroId, capitulo];
        if (parsed.versiculoIni !== null && parsed.versiculoFim !== null) {
            where.push('VERSICULO BETWEEN ? AND ?');
            params.push(Math.min(parsed.versiculoIni, parsed.versiculoFim), Math.max(parsed.versiculoIni, parsed.versiculoFim));
        }
        const rows = await fbQuery(`SELECT ID_VERSICULO, ID_LIVRO, NOME_LIVRO, ABREVIACAO, CAPITULO, VERSICULO, REFERENCIA, TEXTO
       FROM BIBLIA_VERSICULOS
       WHERE ${where.join(' AND ')}
       ORDER BY VERSICULO`, params);
        return {
            ok: true,
            livroId,
            nomeLivro: (matchedBook.NOME || '').trim(),
            abreviacao: (matchedBook.ABREVIACAO || '').trim(),
            capitulo,
            versiculoIni: parsed.versiculoIni,
            versiculoFim: parsed.versiculoFim,
            versiculos: rows.map((v) => ({
                id: Number(v.ID_VERSICULO),
                livroId: Number(v.ID_LIVRO),
                nomeLivro: (v.NOME_LIVRO || '').trim(),
                abreviacao: (v.ABREVIACAO || '').trim(),
                capitulo: Number(v.CAPITULO),
                versiculo: Number(v.VERSICULO),
                referencia: (v.REFERENCIA || '').trim(),
                texto: (v.TEXTO || '').trim(),
            })),
        };
    });
    app.get('/api/biblia/livros', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const rows = await fbQuery('SELECT ID_LIVRO, TESTAMENTO, NOME, ABREVIACAO, QTD_CAPITULOS FROM BIBLIA_LIVROS ORDER BY ID_LIVRO');
        return {
            ok: true,
            livros: rows.map((r) => ({
                id: Number(r.ID_LIVRO),
                testamento: (r.TESTAMENTO || '').trim(),
                nome: (r.NOME || '').trim(),
                abreviacao: (r.ABREVIACAO || '').trim(),
                qtdCapitulos: Number(r.QTD_CAPITULOS || 1),
            })),
        };
    });
    app.get('/api/biblia/capitulo', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const qs = req.query;
        const livroId = parseIntClamped(qs.livroId, 1, 1, 66);
        const capitulo = parseIntClamped(qs.capitulo, 1, 1, 150);
        const rows = await fbQuery(`SELECT ID_VERSICULO, ID_LIVRO, NOME_LIVRO, ABREVIACAO, CAPITULO, VERSICULO, REFERENCIA, TEXTO
       FROM BIBLIA_VERSICULOS
       WHERE ID_LIVRO = ? AND CAPITULO = ?
       ORDER BY VERSICULO`, [livroId, capitulo]);
        return {
            ok: true,
            livroId,
            capitulo,
            versiculos: rows.map((v) => ({
                id: Number(v.ID_VERSICULO),
                livroId: Number(v.ID_LIVRO),
                nomeLivro: (v.NOME_LIVRO || '').trim(),
                abreviacao: (v.ABREVIACAO || '').trim(),
                capitulo: Number(v.CAPITULO),
                versiculo: Number(v.VERSICULO),
                referencia: (v.REFERENCIA || '').trim(),
                texto: (v.TEXTO || '').trim(),
            })),
        };
    });
    app.get('/api/biblia/buscar', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const qs = req.query;
        const q = (qs.q || '').trim();
        const testamento = (qs.testamento || '').trim().toUpperCase();
        const livroId = parseIntClamped(qs.livroId, 0, 0, 66);
        const limit = parseIntClamped(qs.limit, 60, 1, 120);
        if (!q) {
            return { ok: true, items: [] };
        }
        const where = ['(TEXTO CONTAINING ? OR REFERENCIA CONTAINING ?)'];
        const params = [q, q];
        if (testamento === 'AT' || testamento === 'NT') {
            where.push('TESTAMENTO = ?');
            params.push(testamento);
        }
        if (livroId > 0) {
            where.push('ID_LIVRO = ?');
            params.push(livroId);
        }
        const rows = await fbQuery(`SELECT FIRST ${limit}
         ID_VERSICULO, ID_LIVRO, NOME_LIVRO, ABREVIACAO, TESTAMENTO, CAPITULO, VERSICULO, REFERENCIA, TEXTO
       FROM BIBLIA_VERSICULOS
       WHERE ${where.join(' AND ')}
       ORDER BY ID_LIVRO, CAPITULO, VERSICULO`, params);
        return {
            ok: true,
            items: rows.map((v) => ({
                id: Number(v.ID_VERSICULO),
                livroId: Number(v.ID_LIVRO),
                nomeLivro: (v.NOME_LIVRO || '').trim(),
                abreviacao: (v.ABREVIACAO || '').trim(),
                testamento: (v.TESTAMENTO || '').trim(),
                capitulo: Number(v.CAPITULO),
                versiculo: Number(v.VERSICULO),
                referencia: (v.REFERENCIA || '').trim(),
                texto: (v.TEXTO || '').trim(),
            })),
        };
    });
    /* ===================== MENSAGENS WMB ===================== */
    app.get('/api/wmb/mensagens', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const qs = req.query;
        const q = (qs.q || '').trim();
        const ano = parseIntClamped(qs.ano, 0, 0, 2100);
        const limit = parseIntClamped(qs.limit, 50, 1, 120);
        const offset = parseIntClamped(qs.offset, 0, 0, 1_000_000);
        const where = [];
        const params = [];
        if (ano > 1900) {
            where.push('ANO = ?');
            params.push(ano);
        }
        if (q) {
            where.push('(TITULO CONTAINING ? OR CODIGO CONTAINING ? OR LOCAL_SERMAO CONTAINING ?)');
            params.push(q, q, q);
        }
        const whereSql = where.length > 0 ? `WHERE ${where.join(' AND ')}` : '';
        const countRow = await fbQueryOne(`SELECT COUNT(*) AS TOTAL FROM WMB_MENSAGENS ${whereSql}`, params);
        const rows = await fbQuery(`SELECT FIRST ${limit} SKIP ${offset}
         ID_MENSAGEM, CODIGO, TITULO, LOCAL_SERMAO, DATA_FORMATADA, ANO, TRADUCAO, QTD_PARAGRAFOS
       FROM WMB_MENSAGENS
       ${whereSql}
       ORDER BY ANO DESC, CODIGO`, params);
        return {
            ok: true,
            total: Number(countRow?.TOTAL || 0),
            items: rows.map((m) => ({
                id: Number(m.ID_MENSAGEM),
                codigo: (m.CODIGO || '').trim(),
                titulo: (m.TITULO || '').trim(),
                local: (m.LOCAL_SERMAO || '').trim(),
                dataFormatada: (m.DATA_FORMATADA || '').trim(),
                ano: Number(m.ANO || 0),
                traducao: (m.TRADUCAO || '').trim(),
                qtdParagrafos: Number(m.QTD_PARAGRAFOS || 0),
            })),
        };
    });
    app.get('/api/wmb/mensagens/:id/paragrafos', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const id = parsePositiveInt(req.params.id);
        if (!id) {
            return reply.code(400).send({ ok: false, error: 'ID de mensagem invalido.' });
        }
        const qs = req.query;
        const q = (qs.q || '').trim();
        const limit = parseIntClamped(qs.limit, 120, 1, 300);
        const offset = parseIntClamped(qs.offset, 0, 0, 1_000_000);
        const msg = await fbQueryOne(`SELECT ID_MENSAGEM, CODIGO, TITULO, LOCAL_SERMAO, DATA_FORMATADA, ANO, QTD_PARAGRAFOS
       FROM WMB_MENSAGENS WHERE ID_MENSAGEM = ?`, [id]);
        if (!msg) {
            return reply.code(404).send({ ok: false, error: 'Mensagem WMB nao encontrada.' });
        }
        const where = ['ID_MENSAGEM = ?'];
        const params = [id];
        if (q) {
            const asNum = Number(q);
            if (Number.isInteger(asNum) && asNum > 0) {
                where.push('(NUM_PARAGRAFO = ? OR TEXTO CONTAINING ?)');
                params.push(asNum, q);
            }
            else {
                where.push('TEXTO CONTAINING ?');
                params.push(q);
            }
        }
        const rows = await fbQuery(`SELECT FIRST ${limit} SKIP ${offset}
         ID_PARAGRAFO, NUM_PARAGRAFO, TEXTO
       FROM WMB_PARAGRAFOS
       WHERE ${where.join(' AND ')}
       ORDER BY NUM_PARAGRAFO`, params);
        return {
            ok: true,
            mensagem: {
                id: Number(msg.ID_MENSAGEM),
                codigo: (msg.CODIGO || '').trim(),
                titulo: (msg.TITULO || '').trim(),
                local: (msg.LOCAL_SERMAO || '').trim(),
                dataFormatada: (msg.DATA_FORMATADA || '').trim(),
                ano: Number(msg.ANO || 0),
                qtdParagrafos: Number(msg.QTD_PARAGRAFOS || 0),
            },
            paragrafos: rows.map((p) => ({
                id: Number(p.ID_PARAGRAFO),
                numero: Number(p.NUM_PARAGRAFO),
                texto: (p.TEXTO || '').trim(),
            })),
        };
    });
    app.get('/api/wmb/buscar-local', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const qs = req.query;
        const q = (qs.q || '').trim();
        const limit = parseIntClamped(qs.limit, 25, 1, 60);
        if (q.length < 2) {
            return reply.code(400).send({ ok: false, error: 'Informe pelo menos 2 caracteres para a busca FTS5.' });
        }
        const res = await buscarWmbLocalFts5(q, limit);
        return { ok: true, ...res };
    });
    app.get('/api/wmb/buscar-ia', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const qs = req.query;
        const q = (qs.q || '').trim();
        if (q.length < 2) {
            return reply.code(400).send({ ok: false, error: 'Informe pelo menos 2 caracteres para a busca IA.' });
        }
        try {
            const res = await buscarWmbComIA(q);
            return { ok: true, ...res };
        }
        catch (err) {
            return reply.code(500).send({
                ok: false,
                error: err instanceof Error ? err.message : 'Falha na busca IA WMB.',
            });
        }
    });
    /* ===================== ESTUDOS & ITENS ===================== */
    app.get('/api/estudos', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const rows = await fbQuery(`SELECT e.ID_ESTUDO, e.TITULO, e.DESCRICAO, e.DATA_CRIACAO, e.DATA_ATUALIZACAO,
              (SELECT COUNT(*) FROM ESTUDOS_ITENS i WHERE i.ID_ESTUDO = e.ID_ESTUDO) AS QTD_ITENS
       FROM ESTUDOS e
       ORDER BY e.DATA_ATUALIZACAO DESC, e.ID_ESTUDO DESC`);
        return {
            ok: true,
            items: rows.map((e) => ({
                id: Number(e.ID_ESTUDO),
                titulo: (e.TITULO || '').trim(),
                descricao: (e.DESCRICAO || '').trim(),
                dataCriacao: e.DATA_CRIACAO,
                dataAtualizacao: e.DATA_ATUALIZACAO,
                qtdItens: Number(e.QTD_ITENS || 0),
            })),
        };
    });
    app.post('/api/estudos', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const body = (req.body || {});
        const titulo = (body.titulo || '').trim();
        if (!titulo) {
            return reply.code(400).send({ ok: false, error: 'Titulo do estudo obrigatorio.' });
        }
        const id = await fbNextId('GEN_ESTUDOS_ID');
        await fbExecute(`INSERT INTO ESTUDOS (ID_ESTUDO, TITULO, DESCRICAO, DATA_CRIACAO, DATA_ATUALIZACAO)
       VALUES (?, ?, ?, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)`, [id, titulo.slice(0, 150), (body.descricao || '').trim().slice(0, 500)]);
        notifyDesktopRefresh('estudos');
        broadcastRealtimeEvent('estudo_changed', { id, action: 'created' });
        return { ok: true, id };
    });
    app.delete('/api/estudos/:id', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const id = parsePositiveInt(req.params.id);
        if (!id) {
            return reply.code(400).send({ ok: false, error: 'ID invalido.' });
        }
        await fbTransaction(async (tx) => {
            await tx.execute('DELETE FROM ESTUDOS_ITENS WHERE ID_ESTUDO = ?', [id]);
            await tx.execute('DELETE FROM ESTUDOS WHERE ID_ESTUDO = ?', [id]);
        });
        notifyDesktopRefresh('estudos');
        broadcastRealtimeEvent('estudo_changed', { id, action: 'deleted' });
        return { ok: true };
    });
    app.get('/api/estudos/:id/itens', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const id = parsePositiveInt(req.params.id);
        if (!id) {
            return reply.code(400).send({ ok: false, error: 'ID de estudo invalido.' });
        }
        const rows = await fbQuery(`SELECT ei.ID_ITEM, ei.ID_ESTUDO, ei.ORDEM, ei.TIPO_ITEM, ei.REFERENCIA, ei.SUBTITULO,
              ei.CODIGO_ORIGEM, ei.NUM_PARAGRAFO, ei.ID_LIVRO, ei.CAPITULO, ei.VERSICULO,
              CAST(SUBSTRING(ei.TEXTO FROM 1 FOR 8000) AS VARCHAR(8000)) AS TEXTO,
              ei.NOTA,
              (SELECT FIRST 1 m.ID_MENSAGEM FROM WMB_MENSAGENS m WHERE m.CODIGO = ei.CODIGO_ORIGEM) AS ID_MENSAGEM
       FROM ESTUDOS_ITENS ei
       WHERE ei.ID_ESTUDO = ?
       ORDER BY ei.ORDEM, ei.ID_ITEM`, [id]);
        return {
            ok: true,
            itens: rows.map((i) => ({
                id: Number(i.ID_ITEM),
                estudoId: Number(i.ID_ESTUDO),
                ordem: Number(i.ORDEM || 0),
                tipoItem: (i.TIPO_ITEM || '').trim(),
                referencia: (i.REFERENCIA || '').trim(),
                subtitulo: (i.SUBTITULO || '').trim(),
                codigoOrigem: (i.CODIGO_ORIGEM || '').trim(),
                idMensagem: i.ID_MENSAGEM ? Number(i.ID_MENSAGEM) : null,
                numParagrafo: i.NUM_PARAGRAFO ? Number(i.NUM_PARAGRAFO) : null,
                livroId: i.ID_LIVRO ? Number(i.ID_LIVRO) : null,
                capitulo: i.CAPITULO ? Number(i.CAPITULO) : null,
                versiculo: i.VERSICULO ? Number(i.VERSICULO) : null,
                texto: (i.TEXTO || '').trim(),
                nota: (i.NOTA || '').trim(),
            })),
        };
    });
    app.post('/api/estudos/:id/itens', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const estudoId = parsePositiveInt(req.params.id);
        if (!estudoId) {
            return reply.code(400).send({ ok: false, error: 'ID de estudo invalido.' });
        }
        const body = (req.body || {});
        const maxOrd = await fbQueryOne('SELECT MAX(ORDEM) AS MAX_ORD FROM ESTUDOS_ITENS WHERE ID_ESTUDO = ?', [estudoId]);
        const nextOrd = Number(maxOrd?.MAX_ORD || 0) + 1;
        const itemId = await fbNextId('GEN_ESTUDOS_ITENS_ID');
        await fbExecute(`INSERT INTO ESTUDOS_ITENS (
         ID_ITEM, ID_ESTUDO, ORDEM, TIPO_ITEM, REFERENCIA, SUBTITULO,
         CODIGO_ORIGEM, NUM_PARAGRAFO, ID_LIVRO, CAPITULO, VERSICULO, TEXTO, NOTA
       ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`, [
            itemId,
            estudoId,
            nextOrd,
            (body.tipoItem || 'NOTA').toUpperCase().slice(0, 20),
            (body.referencia || '').slice(0, 200),
            (body.subtitulo || '').slice(0, 200),
            (body.codigoOrigem || '').slice(0, 40),
            body.numParagrafo ?? null,
            body.livroId ?? null,
            body.capitulo ?? null,
            body.versiculo ?? null,
            (body.texto || '').slice(0, 7500),
            (body.nota || '').slice(0, 1000),
        ]);
        await fbExecute('UPDATE ESTUDOS SET DATA_ATUALIZACAO = CURRENT_TIMESTAMP WHERE ID_ESTUDO = ?', [estudoId]);
        notifyDesktopRefresh('estudos');
        broadcastRealtimeEvent('estudo_changed', { id: estudoId, itemId, action: 'item_added' });
        return { ok: true, id: itemId };
    });
    app.delete('/api/estudos/:id/itens/:itemId', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const params = req.params;
        const id = parsePositiveInt(params.id);
        const itemId = parsePositiveInt(params.itemId);
        if (!id || !itemId) {
            return reply.code(400).send({ ok: false, error: 'IDs invalidos.' });
        }
        await fbExecute('DELETE FROM ESTUDOS_ITENS WHERE ID_ESTUDO = ? AND ID_ITEM = ?', [id, itemId]);
        await fbExecute('UPDATE ESTUDOS SET DATA_ATUALIZACAO = CURRENT_TIMESTAMP WHERE ID_ESTUDO = ?', [id]);
        notifyDesktopRefresh('estudos');
        broadcastRealtimeEvent('estudo_changed', { id, itemId, action: 'item_deleted' });
        return { ok: true };
    });
}
