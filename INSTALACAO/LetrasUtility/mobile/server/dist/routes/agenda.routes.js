import { fbExecute, fbNextId, fbQuery, fbQueryOne, fbTransaction } from '../db/firebird.js';
import { requireAuth } from '../services/auth-middleware.js';
import { notifyDesktopRefresh } from '../services/desktop-bridge.js';
import { broadcastRealtimeEvent } from '../services/realtime-hub.js';
import { parseIntClamped, parsePositiveInt } from '../utils/parse.js';
export async function registerAgendaRoutes(app) {
    app.get('/api/agenda', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const rows = await fbQuery(`SELECT ID_AGENDA, ORDEM, TIPO_MODULO, TITULO, SUBTITULO,
              REF_ID, REF_CHAVE, OBSERVACAO, CONCLUIDO, DATA_CRIACAO
       FROM AGENDA_CULTO
       ORDER BY ORDEM, ID_AGENDA`);
        return {
            ok: true,
            items: rows.map((a) => ({
                id: Number(a.ID_AGENDA),
                ordem: Number(a.ORDEM || 0),
                tipoModulo: (a.TIPO_MODULO || 'HINO').trim().toUpperCase(),
                titulo: (a.TITULO || '').trim(),
                subtitulo: (a.SUBTITULO || '').trim(),
                refId: a.REF_ID ? Number(a.REF_ID) : 0,
                refChave: (a.REF_CHAVE || '').trim(),
                observacao: (a.OBSERVACAO || '').trim(),
                concluido: (a.CONCLUIDO || '').trim().toUpperCase() === 'S',
                dataCriacao: a.DATA_CRIACAO,
            })),
        };
    });
    app.post('/api/agenda', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const body = (req.body || {});
        const titulo = (body.titulo || '').trim();
        if (!titulo) {
            return reply.code(400).send({ ok: false, error: 'Informe o titulo do item da agenda.' });
        }
        const maxOrd = await fbQueryOne('SELECT MAX(ORDEM) AS MAX_ORD FROM AGENDA_CULTO');
        const ordem = Number(maxOrd?.MAX_ORD || 0) + 1;
        const id = await fbNextId('GEN_AGENDA_CULTO_ID');
        await fbExecute(`INSERT INTO AGENDA_CULTO (
         ID_AGENDA, ORDEM, TIPO_MODULO, TITULO, SUBTITULO,
         REF_ID, REF_CHAVE, OBSERVACAO, CONCLUIDO, DATA_CRIACAO
       ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'N', CURRENT_TIMESTAMP)`, [
            id,
            ordem,
            (body.tipoModulo || 'HINO').trim().toUpperCase().slice(0, 20),
            titulo.slice(0, 180),
            (body.subtitulo || '').trim().slice(0, 180),
            parseIntClamped(body.refId, 0, 0, 2_000_000_000),
            (body.refChave || '').trim().slice(0, 300),
            (body.observacao || '').trim().slice(0, 250),
        ]);
        notifyDesktopRefresh('agenda');
        broadcastRealtimeEvent('agenda_changed', { id, action: 'created' });
        return { ok: true, id, ordem };
    });
    app.patch('/api/agenda/:id', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const id = parsePositiveInt(req.params.id);
        if (!id) {
            return reply.code(400).send({ ok: false, error: 'ID invalido.' });
        }
        const body = (req.body || {});
        const sets = [];
        const params = [];
        if (typeof body.concluido === 'boolean') {
            sets.push('CONCLUIDO = ?');
            params.push(body.concluido ? 'S' : 'N');
        }
        if (typeof body.observacao === 'string') {
            sets.push('OBSERVACAO = ?');
            params.push(body.observacao.trim().slice(0, 250));
        }
        if (typeof body.titulo === 'string' && body.titulo.trim()) {
            sets.push('TITULO = ?');
            params.push(body.titulo.trim().slice(0, 180));
        }
        if (typeof body.subtitulo === 'string') {
            sets.push('SUBTITULO = ?');
            params.push(body.subtitulo.trim().slice(0, 180));
        }
        if (sets.length === 0) {
            return reply.code(400).send({ ok: false, error: 'Nenhum campo informado para atualizar.' });
        }
        params.push(id);
        await fbExecute(`UPDATE AGENDA_CULTO SET ${sets.join(', ')} WHERE ID_AGENDA = ?`, params);
        notifyDesktopRefresh('agenda');
        broadcastRealtimeEvent('agenda_changed', { id, action: 'updated' });
        return { ok: true };
    });
    app.put('/api/agenda/reordenar', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const body = (req.body || {});
        const ids = Array.isArray(body.ids)
            ? body.ids.map((n) => parsePositiveInt(n)).filter((n) => n !== null)
            : [];
        if (ids.length === 0) {
            return reply.code(400).send({ ok: false, error: 'Lista de IDs obrigatoria.' });
        }
        await fbTransaction(async (tx) => {
            for (let i = 0; i < ids.length; i++) {
                await tx.execute('UPDATE AGENDA_CULTO SET ORDEM = ? WHERE ID_AGENDA = ?', [i + 1, ids[i]]);
            }
        });
        notifyDesktopRefresh('agenda');
        broadcastRealtimeEvent('agenda_changed', { action: 'reordered', ids });
        return { ok: true };
    });
    app.delete('/api/agenda/:id', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const id = parsePositiveInt(req.params.id);
        if (!id) {
            return reply.code(400).send({ ok: false, error: 'ID invalido.' });
        }
        await fbExecute('DELETE FROM AGENDA_CULTO WHERE ID_AGENDA = ?', [id]);
        notifyDesktopRefresh('agenda');
        broadcastRealtimeEvent('agenda_changed', { id, action: 'deleted' });
        return { ok: true };
    });
    app.delete('/api/agenda', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const qs = req.query;
        if (qs.modo === 'concluidos') {
            await fbExecute(`DELETE FROM AGENDA_CULTO WHERE CONCLUIDO = 'S'`);
        }
        else {
            await fbExecute('DELETE FROM AGENDA_CULTO');
        }
        notifyDesktopRefresh('agenda');
        broadcastRealtimeEvent('agenda_changed', { action: 'cleared', modo: qs.modo || 'todos' });
        return { ok: true };
    });
}
