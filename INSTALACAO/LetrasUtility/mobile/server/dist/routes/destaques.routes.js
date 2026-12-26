import { fbExecute, fbNextId, fbQuery, fbQueryOne } from '../db/firebird.js';
import { requireAuth } from '../services/auth-middleware.js';
import { gravarLogSistema, registrarHistoricoCulto } from '../services/audit.js';
import { esquecerDestaques, lerDestaques } from '../services/destaques-indice.js';
import { exportarDestaqueTxt } from '../services/destaques-txt.js';
import { notifyDesktopRefresh } from '../services/desktop-bridge.js';
import { broadcastRealtimeEvent } from '../services/realtime-hub.js';
import { parseIntClamped, parsePositiveInt } from '../utils/parse.js';
export async function registerDestaquesRoutes(app) {
    app.get('/api/destaques', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const qs = req.query;
        const q = qs.q || '';
        const limit = parseIntClamped(qs.limit, 60, 1, 500);
        const { indice, linhas } = await lerDestaques();
        const { chips, resultados } = indice.buscar(q);
        return {
            ok: true,
            total: resultados.length,
            chips,
            facetas: indice.facetas(),
            items: resultados.slice(0, limit).flatMap((r) => {
                const d = linhas.get(r.id);
                if (!d)
                    return [];
                return [
                    {
                        id: r.id,
                        titulo: (d.TITULO || '').trim(),
                        pregador: (d.PREGADOR || '').trim(),
                        dataCulto: d.DATA_CULTO,
                        dataCadastro: d.DATA_CADASTRO,
                        arquivoTxt: (d.ARQUIVO_TXT || '').trim(),
                        pct: r.pct,
                        trechos: r.trechos,
                        leituras: r.leituras,
                        tipos: r.tipos,
                    },
                ];
            }),
        };
    });
    app.get('/api/destaques/:id', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const id = parsePositiveInt(req.params.id);
        if (!id) {
            return reply.code(400).send({ ok: false, error: 'ID invalido.' });
        }
        const d = await fbQueryOne(`SELECT ID_DESTAQUE, TITULO, PREGADOR, DESCRICAO, DATA_CULTO, DATA_CADASTRO, ARQUIVO_TXT
       FROM DESTAQUES
       WHERE ID_DESTAQUE = ?`, [id]);
        if (!d) {
            return reply.code(404).send({ ok: false, error: 'Destaque nao encontrado.' });
        }
        return {
            ok: true,
            destaque: {
                id: Number(d.ID_DESTAQUE),
                titulo: (d.TITULO || '').trim(),
                pregador: (d.PREGADOR || '').trim(),
                descricao: d.DESCRICAO || '',
                dataCulto: d.DATA_CULTO,
                dataCadastro: d.DATA_CADASTRO,
                arquivoTxt: (d.ARQUIVO_TXT || '').trim(),
            },
        };
    });
    app.post('/api/destaques', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const body = (req.body || {});
        const titulo = (body.titulo || '').trim();
        const pregador = (body.pregador || '').trim();
        const descricao = body.descricao || '';
        if (!titulo) {
            return reply.code(400).send({ ok: false, error: 'Informe o titulo do destaque.' });
        }
        const arquivoTxt = await exportarDestaqueTxt({
            titulo,
            pregador,
            descricao,
            operadorNome: user.nome,
            operadorUsuario: user.usuario,
        });
        const id = await fbNextId('GEN_DESTAQUES_ID');
        const dataCulto = body.dataCulto ? new Date(body.dataCulto) : new Date();
        const dataValida = Number.isNaN(dataCulto.getTime()) ? new Date() : dataCulto;
        await fbExecute(`INSERT INTO DESTAQUES (ID_DESTAQUE, TITULO, PREGADOR, DESCRICAO, DATA_CULTO, DATA_CADASTRO, ARQUIVO_TXT)
       VALUES (?, ?, ?, ?, ?, CURRENT_TIMESTAMP, ?)`, [id, titulo.slice(0, 150), pregador.slice(0, 150), descricao, dataValida, arquivoTxt.slice(0, 255)]);
        await gravarLogSistema(user.usuario, 'MOBILE_DESTAQUES', 'CRIOU_DESTAQUE', `${titulo} (${arquivoTxt})`);
        await registrarHistoricoCulto(user, {
            modulo: 'DESTAQUE',
            tipoAcao: 'CRIOU_DESTAQUE',
            tituloResumo: titulo,
            detalhes: `Pregador: ${pregador} | Arquivo: ${arquivoTxt}`,
            conteudoCompleto: descricao,
            refId: id,
            refChave: arquivoTxt,
        });
        esquecerDestaques();
        notifyDesktopRefresh('destaques');
        broadcastRealtimeEvent('destaque_changed', { id, action: 'created', titulo, arquivoTxt });
        return { ok: true, id, arquivoTxt };
    });
    app.put('/api/destaques/:id', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const id = parsePositiveInt(req.params.id);
        if (!id) {
            return reply.code(400).send({ ok: false, error: 'ID invalido.' });
        }
        const existente = await fbQueryOne('SELECT ID_DESTAQUE, ARQUIVO_TXT FROM DESTAQUES WHERE ID_DESTAQUE = ?', [id]);
        if (!existente) {
            return reply.code(404).send({ ok: false, error: 'Destaque nao encontrado.' });
        }
        const body = (req.body || {});
        const titulo = (body.titulo || '').trim();
        const pregador = (body.pregador || '').trim();
        const descricao = body.descricao || '';
        if (!titulo) {
            return reply.code(400).send({ ok: false, error: 'Informe o titulo do destaque.' });
        }
        const arquivoTxt = await exportarDestaqueTxt({
            titulo,
            pregador,
            descricao,
            arquivoAtual: existente.ARQUIVO_TXT,
            operadorNome: user.nome,
            operadorUsuario: user.usuario,
        });
        await fbExecute(`UPDATE DESTAQUES
       SET TITULO = ?, PREGADOR = ?, DESCRICAO = ?, ARQUIVO_TXT = ?
       WHERE ID_DESTAQUE = ?`, [titulo.slice(0, 150), pregador.slice(0, 150), descricao, arquivoTxt.slice(0, 255), id]);
        await gravarLogSistema(user.usuario, 'MOBILE_DESTAQUES', 'EDITOU_DESTAQUE', `${titulo} (#${id})`);
        await registrarHistoricoCulto(user, {
            modulo: 'DESTAQUE',
            tipoAcao: 'EDITOU_DESTAQUE',
            tituloResumo: titulo,
            detalhes: `Pregador: ${pregador} | Arquivo: ${arquivoTxt}`,
            conteudoCompleto: descricao,
            refId: id,
            refChave: arquivoTxt,
        });
        esquecerDestaques();
        notifyDesktopRefresh('destaques');
        broadcastRealtimeEvent('destaque_changed', { id, action: 'updated', titulo, arquivoTxt });
        return { ok: true, id, arquivoTxt };
    });
    app.delete('/api/destaques/:id', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const id = parsePositiveInt(req.params.id);
        if (!id) {
            return reply.code(400).send({ ok: false, error: 'ID invalido.' });
        }
        await fbExecute('DELETE FROM DESTAQUES WHERE ID_DESTAQUE = ?', [id]);
        await gravarLogSistema(user.usuario, 'MOBILE_DESTAQUES', 'EXCLUIU_DESTAQUE', `ID #${id}`);
        esquecerDestaques();
        notifyDesktopRefresh('destaques');
        broadcastRealtimeEvent('destaque_changed', { id, action: 'deleted' });
        return { ok: true };
    });
    app.get('/api/snippets', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const rows = await fbQuery(`SELECT ID_SNIPPET, TITULO, PREFIXO,
              CAST(SUBSTRING(CONTEUDO FROM 1 FOR 4000) AS VARCHAR(4000)) AS CONTEUDO,
              DESCRICAO
       FROM SNIPPETS_CULTOS
       ORDER BY TITULO`);
        return {
            ok: true,
            items: rows.map((s) => ({
                id: Number(s.ID_SNIPPET),
                titulo: (s.TITULO || '').trim(),
                prefixo: (s.PREFIXO || '').trim(),
                conteudo: s.CONTEUDO || '',
                descricao: (s.DESCRICAO || '').trim(),
            })),
        };
    });
}
