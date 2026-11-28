import { fbQuery, fbQueryOne } from '../db/firebird.js';
import { requireAuth } from '../services/auth-middleware.js';
import { dispatchDesktopAction } from '../services/desktop-bridge.js';
import { isControlLockedByAnother } from '../services/realtime-hub.js';
import { parseIntClamped, parsePositiveInt } from '../utils/parse.js';
export async function registerHistoricoRoutes(app) {
    app.get('/api/historico', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const qs = req.query;
        const modulo = (qs.modulo || '').trim().toUpperCase();
        const dentroCulto = (qs.dentroCulto || '').trim().toUpperCase();
        const q = (qs.q || '').trim();
        const limit = parseIntClamped(qs.limit, 100, 1, 200);
        const where = [];
        const params = [];
        if (modulo && modulo !== 'TODOS') {
            where.push('UPPER(MODULO) = ?');
            params.push(modulo);
        }
        if (dentroCulto === 'S' || dentroCulto === 'N') {
            where.push('DENTRO_CULTO = ?');
            params.push(dentroCulto);
        }
        if (q) {
            where.push('(TITULO_RESUMO CONTAINING ? OR DETALHES CONTAINING ? OR OPERADOR_NOME CONTAINING ?)');
            params.push(q, q, q);
        }
        const whereSql = where.length > 0 ? `WHERE ${where.join(' AND ')}` : '';
        const rows = await fbQuery(`SELECT FIRST ${limit}
         ID_HISTORICO, DATA_HORA, USUARIO, OPERADOR_NOME, MODULO, TIPO_ACAO,
         TITULO_RESUMO, DETALHES, REF_ID, REF_CHAVE, DENTRO_CULTO, ID_CULTO_SEMANA, NOME_CULTO_REF
       FROM HISTORICO_CULTO
       ${whereSql}
       ORDER BY DATA_HORA DESC, ID_HISTORICO DESC`, params);
        return {
            ok: true,
            items: rows.map((h) => ({
                id: Number(h.ID_HISTORICO),
                dataHora: h.DATA_HORA,
                usuario: (h.USUARIO || '').trim(),
                operadorNome: (h.OPERADOR_NOME || '').trim(),
                modulo: (h.MODULO || '').trim(),
                tipoAcao: (h.TIPO_ACAO || '').trim(),
                tituloResumo: (h.TITULO_RESUMO || '').trim(),
                detalhes: (h.DETALHES || '').trim(),
                refId: h.REF_ID ? Number(h.REF_ID) : 0,
                refChave: (h.REF_CHAVE || '').trim(),
                dentroCulto: (h.DENTRO_CULTO || '').trim().toUpperCase() === 'S',
                idCultoSemana: h.ID_CULTO_SEMANA ? Number(h.ID_CULTO_SEMANA) : null,
                nomeCultoRef: (h.NOME_CULTO_REF || '').trim(),
            })),
        };
    });
    app.get('/api/historico/:id', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const id = parsePositiveInt(req.params.id);
        if (!id) {
            return reply.code(400).send({ ok: false, error: 'ID invalido.' });
        }
        const h = await fbQueryOne(`SELECT ID_HISTORICO, DATA_HORA, USUARIO, OPERADOR_NOME, MODULO, TIPO_ACAO,
              TITULO_RESUMO, DETALHES,
              CAST(SUBSTRING(CONTEUDO_COMPLETO FROM 1 FOR 8000) AS VARCHAR(8000)) AS CONTEUDO_COMPLETO,
              REF_ID, REF_CHAVE,
              DENTRO_CULTO, ID_CULTO_SEMANA, NOME_CULTO_REF
       FROM HISTORICO_CULTO
       WHERE ID_HISTORICO = ?`, [id]);
        if (!h) {
            return reply.code(404).send({ ok: false, error: 'Registro nao encontrado.' });
        }
        return {
            ok: true,
            item: {
                id: Number(h.ID_HISTORICO),
                dataHora: h.DATA_HORA,
                usuario: (h.USUARIO || '').trim(),
                operadorNome: (h.OPERADOR_NOME || '').trim(),
                modulo: (h.MODULO || '').trim(),
                tipoAcao: (h.TIPO_ACAO || '').trim(),
                tituloResumo: (h.TITULO_RESUMO || '').trim(),
                detalhes: (h.DETALHES || '').trim(),
                conteudoCompleto: h.CONTEUDO_COMPLETO || '',
                refId: h.REF_ID ? Number(h.REF_ID) : 0,
                refChave: (h.REF_CHAVE || '').trim(),
                dentroCulto: (h.DENTRO_CULTO || '').trim().toUpperCase() === 'S',
                nomeCultoRef: (h.NOME_CULTO_REF || '').trim(),
            },
        };
    });
    app.post('/api/historico/:id/reprojetar', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const lock = isControlLockedByAnother(user.id);
        if (lock) {
            return reply.code(423).send({
                ok: false,
                error: `Controle bloqueado por ${lock.nome} (${lock.usuario}).`,
            });
        }
        const id = parsePositiveInt(req.params.id);
        if (!id) {
            return reply.code(400).send({ ok: false, error: 'ID invalido.' });
        }
        const h = await fbQueryOne(`SELECT ID_HISTORICO, MODULO, TIPO_ACAO, TITULO_RESUMO, REF_ID, REF_CHAVE
       FROM HISTORICO_CULTO
       WHERE ID_HISTORICO = ?`, [id]);
        if (!h) {
            return reply.code(404).send({ ok: false, error: 'Registro do historico nao encontrado.' });
        }
        const mod = (h.MODULO || '').trim().toUpperCase();
        const refId = h.REF_ID ? Number(h.REF_ID) : 0;
        const refChave = (h.REF_CHAVE || '').trim();
        const titulo = (h.TITULO_RESUMO || '').trim();
        if ((mod === 'HINO' || mod === 'HINOS') && refId > 0) {
            const res = await dispatchDesktopAction('hino_abrir', `${refId}|0`);
            return res.ok ? res : reply.code(502).send(res);
        }
        if ((mod === 'BIBLIA' || mod === 'BÍBLIA') && (refChave || titulo)) {
            const res = await dispatchDesktopAction('biblia_projetar', refChave || titulo);
            return res.ok ? res : reply.code(502).send(res);
        }
        if ((mod === 'MENSAGEM' || mod === 'WMB') && (refId > 0 || refChave.includes(':'))) {
            if (refChave.includes(':')) {
                const [cod, parStr] = refChave.split(':');
                const msgRow = await fbQueryOne('SELECT FIRST 1 ID_MENSAGEM FROM WMB_MENSAGENS WHERE CODIGO = ?', [(cod || '').trim()]);
                const msgId = msgRow?.ID_MENSAGEM ? Number(msgRow.ID_MENSAGEM) : refId;
                const par = parseIntClamped(parStr, 1, 1, 10000);
                if (msgId > 0) {
                    const res = await dispatchDesktopAction('wmb_projetar', `${msgId}|${par}`);
                    return res.ok ? res : reply.code(502).send(res);
                }
            }
            else if (refId > 0) {
                const res = await dispatchDesktopAction('wmb_projetar', `${refId}|1`);
                return res.ok ? res : reply.code(502).send(res);
            }
        }
        if ((mod === 'DESTAQUE' || mod === 'DESTAQUES') && refId > 0) {
            const res = await dispatchDesktopAction('destaque_abrir', String(refId));
            return res.ok ? res : reply.code(502).send(res);
        }
        if ((mod === 'IMAGEM' || mod === 'IMAGENS') && refChave) {
            const res = await dispatchDesktopAction('img_projetar', refChave);
            return res.ok ? res : reply.code(502).send(res);
        }
        if ((mod === 'VMIX' || mod === 'MATERIA' || mod === 'MATERIAS') && refId > 0) {
            const res = await dispatchDesktopAction('vmix_take', `MATERIA_${refId}`);
            return res.ok ? res : reply.code(502).send(res);
        }
        return reply.code(400).send({
            ok: false,
            error: `Este registro (${mod}) nao possui referencia direta reprojetavel.`,
        });
    });
    app.get('/api/historico/relatorio-ccli', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const qs = req.query;
        const dias = parseIntClamped(qs.dias, 90, 1, 3650);
        const cutoff = new Date(Date.now() - dias * 24 * 60 * 60 * 1000);
        const rows = await fbQuery(`SELECT FIRST 100
         COALESCE(REF_ID, 0) AS REF_ID,
         TITULO_RESUMO,
         COUNT(*) AS TOTAL_EXECUCOES,
         MAX(DATA_HORA) AS ULTIMA_VEZ
       FROM HISTORICO_CULTO
       WHERE UPPER(MODULO) IN ('HINO', 'HINOS')
         AND DATA_HORA >= ?
       GROUP BY COALESCE(REF_ID, 0), TITULO_RESUMO
       ORDER BY 3 DESC, 4 DESC`, [cutoff]);
        const items = rows.map((r, idx) => ({
            posicao: idx + 1,
            hinoId: Number(r.REF_ID || 0),
            titulo: (r.TITULO_RESUMO || '').trim(),
            execucoes: Number(r.TOTAL_EXECUCOES || 0),
            ultimaVez: r.ULTIMA_VEZ,
        }));
        if ((qs.format || '').toLowerCase() === 'csv') {
            const header = 'Posicao;HinoID;Titulo;Execucoes;UltimaExecucao';
            const lines = items.map((it) => `${it.posicao};${it.hinoId};"${it.titulo.replace(/"/g, '""')}";${it.execucoes};${new Date(it.ultimaVez).toISOString()}`);
            return reply
                .header('Content-Type', 'text/csv; charset=utf-8')
                .header('Content-Disposition', `attachment; filename="relatorio_hinos_ccli_${dias}d.csv"`)
                .send([header, ...lines].join('\r\n'));
        }
        return {
            ok: true,
            periodoDias: dias,
            totalHinosDistintos: items.length,
            items,
        };
    });
}
