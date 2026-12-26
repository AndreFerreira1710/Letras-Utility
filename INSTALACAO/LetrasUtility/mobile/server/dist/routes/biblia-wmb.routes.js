import { fbExecute, fbNextId, fbQuery, fbQueryOne, fbTransaction } from '../db/firebird.js';
import { requireAuth } from '../services/auth-middleware.js';
import { notifyDesktopRefresh } from '../services/desktop-bridge.js';
import { broadcastRealtimeEvent } from '../services/realtime-hub.js';
import { buscarNaBiblia, interpretarReferencia, lerLivros } from '../services/biblia-busca.js';
import { buscarPalavrasMensagens, pesquisarMensagens } from '../services/wmb-search.js';
import { parseIntClamped, parsePositiveInt } from '../utils/parse.js';
const lerModo = (raw) => parseIntClamped(raw, 0, 0, 2);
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
        const ref = interpretarReferencia(qs.ref || '', await lerLivros());
        if (!ref) {
            return reply.code(400).send({
                ok: false,
                error: `Referencia nao reconhecida: "${qs.ref || ''}". Exemplos: Jo 3:16, Gn 1:1-5, 1Sm 3:4.`,
            });
        }
        const { livro, capitulo } = ref;
        const livroId = livro.id;
        const where = ['ID_LIVRO = ?', 'CAPITULO = ?'];
        const params = [livroId, capitulo];
        if (ref.versiculoIni !== null && ref.versiculoFim !== null) {
            where.push('VERSICULO BETWEEN ? AND ?');
            params.push(ref.versiculoIni, ref.versiculoFim);
        }
        const rows = await fbQuery(`SELECT ID_VERSICULO, ID_LIVRO, NOME_LIVRO, ABREVIACAO, CAPITULO, VERSICULO, REFERENCIA, TEXTO
       FROM BIBLIA_VERSICULOS
       WHERE ${where.join(' AND ')}
       ORDER BY VERSICULO`, params);
        return {
            ok: true,
            livroId,
            nomeLivro: livro.nome,
            abreviacao: livro.abreviacao,
            capitulo,
            versiculoIni: ref.versiculoIni,
            versiculoFim: ref.versiculoFim,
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
        return { ok: true, livros: await lerLivros() };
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
        const consulta = (qs.q || '').trim();
        const testamento = (qs.testamento || '').trim().toUpperCase();
        if (!consulta) {
            return { ok: true, total: 0, soPedacos: false, contagens: [], items: [] };
        }
        const res = await buscarNaBiblia({
            consulta,
            modo: lerModo(qs.modo),
            testamento: testamento === 'AT' || testamento === 'NT' ? testamento : '',
            livroId: parseIntClamped(qs.livroId, 0, 0, 66),
            limite: parseIntClamped(qs.limit, 200, 1, 600),
        });
        return {
            ok: true,
            total: res.total,
            soPedacos: res.soPedacos,
            contagens: res.contagens,
            items: res.itens.map(({ palavras: _palavras, ...v }) => v),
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
        const de = parseIntClamped(qs.de, 0, 0, 100_000);
        if (de > 0) {
            where.push('NUM_PARAGRAFO >= ?');
            params.push(de);
        }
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
    app.get('/api/wmb/palavras', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const qs = req.query;
        const consulta = (qs.q || '').trim();
        if (consulta.length < 2) {
            return reply.code(400).send({ ok: false, error: 'Informe pelo menos 2 caracteres.' });
        }
        const res = await buscarPalavrasMensagens({
            consulta,
            modo: lerModo(qs.modo),
            anoIni: parseIntClamped(qs.anoIni, 0, 0, 9999),
            anoFim: parseIntClamped(qs.anoFim, 9999, 0, 9999),
            ordem: parseIntClamped(qs.ordem, 0, 0, 2),
            limite: parseIntClamped(qs.limit, 200, 1, 600),
        });
        return { ok: true, ...res };
    });
    for (const [rota, soLocal] of [
        ['/api/wmb/buscar-local', true],
        ['/api/wmb/buscar-ia', false],
    ]) {
        app.get(rota, async (req, reply) => {
            const user = await requireAuth(req, reply);
            if (!user)
                return;
            const consulta = (req.query.q || '').trim();
            if (consulta.length < 2) {
                return reply.code(400).send({ ok: false, error: 'Informe pelo menos 2 caracteres para a busca.' });
            }
            return { ok: true, ...(await pesquisarMensagens(consulta, soLocal)) };
        });
    }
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
