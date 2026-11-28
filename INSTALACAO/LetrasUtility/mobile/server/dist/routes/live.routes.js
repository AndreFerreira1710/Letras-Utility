import { requireAuth } from '../services/auth-middleware.js';
import { dispatchDesktopAction, fetchDesktopState } from '../services/desktop-bridge.js';
import { getPresenceState, isControlLockedByAnother, setControlLock, setStageAlert, } from '../services/realtime-hub.js';
import { parseIntClamped, parsePositiveInt } from '../utils/parse.js';
function checkLockOrReject(userId, reply) {
    const lock = isControlLockedByAnother(userId);
    if (lock) {
        void reply.code(423).send({
            ok: false,
            error: `Controle bloqueado por ${lock.nome} (${lock.usuario}).`,
            lock,
        });
        return false;
    }
    return true;
}
export async function registerLiveRoutes(app) {
    app.get('/api/live/state', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const state = await fetchDesktopState();
        return { ok: true, state, presence: getPresenceState() };
    });
    app.get('/api/live/presence', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        return { ok: true, ...getPresenceState() };
    });
    app.post('/api/live/lock', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const body = (req.body || {});
        const res = setControlLock(user, Boolean(body.locked), Boolean(body.force));
        if (!res.ok) {
            return reply.code(423).send(res);
        }
        return { ok: true, lock: res.lock, presence: getPresenceState() };
    });
    app.post('/api/live/stage-alert', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const body = (req.body || {});
        const alert = setStageAlert(body.text || '', user.nome || user.usuario);
        return { ok: true, stageAlert: alert };
    });
    app.post('/api/live/modulo/focar', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        if (!checkLockOrReject(user.id, reply))
            return;
        const body = (req.body || {});
        const modulo = (body.modulo || '').trim().toLowerCase();
        if (!modulo) {
            return reply.code(400).send({ ok: false, error: 'modulo obrigatorio.' });
        }
        const refId = parsePositiveInt(body.refId);
        const param = refId ? `${modulo}|${refId}` : modulo;
        const res = await dispatchDesktopAction('modulo_focar', param);
        return res.ok ? res : reply.code(502).send(res);
    });
    app.post('/api/live/hino/abrir', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        if (!checkLockOrReject(user.id, reply))
            return;
        const body = (req.body || {});
        const hinoId = parsePositiveInt(body.hinoId);
        const slideIdx = parseIntClamped(body.slideIdx, 0, 0, 500);
        if (!hinoId) {
            return reply.code(400).send({ ok: false, error: 'hinoId obrigatorio.' });
        }
        const res = await dispatchDesktopAction('hino_abrir', `${hinoId}|${slideIdx}`);
        return res.ok ? res : reply.code(502).send(res);
    });
    app.post('/api/live/hino/comando', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        if (!checkLockOrReject(user.id, reply))
            return;
        const body = (req.body || {});
        const cmd = (body.cmd || '').toLowerCase().trim();
        const map = {
            slide: { act: 'hino_slide', param: String(parseIntClamped(body.slideIdx, 0, 0, 500)) },
            proximo: { act: 'hino_proximo', param: '' },
            anterior: { act: 'hino_anterior', param: '' },
            coro: { act: 'hino_coro', param: '' },
            blackout: { act: 'hino_blackout', param: '' },
            so_fundo: { act: 'hino_so_fundo', param: '' },
        };
        const mapped = map[cmd];
        if (!mapped) {
            return reply.code(400).send({ ok: false, error: 'Comando de hino invalido.' });
        }
        const res = await dispatchDesktopAction(mapped.act, mapped.param);
        return res.ok ? res : reply.code(502).send(res);
    });
    app.post('/api/live/biblia/projetar', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        if (!checkLockOrReject(user.id, reply))
            return;
        const body = (req.body || {});
        const ref = (body.referencia || '').trim();
        if (!ref) {
            return reply.code(400).send({ ok: false, error: 'Referencia biblica obrigatoria.' });
        }
        const res = await dispatchDesktopAction('biblia_projetar', ref);
        return res.ok ? res : reply.code(502).send(res);
    });
    app.post('/api/live/wmb/projetar', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        if (!checkLockOrReject(user.id, reply))
            return;
        const body = (req.body || {});
        const msgId = parsePositiveInt(body.mensagemId);
        const par = parseIntClamped(body.paragrafo, 1, 1, 10000);
        if (!msgId) {
            return reply.code(400).send({ ok: false, error: 'mensagemId obrigatorio.' });
        }
        const res = await dispatchDesktopAction('wmb_projetar', `${msgId}|${par}`);
        return res.ok ? res : reply.code(502).send(res);
    });
    app.post('/api/live/agenda/disparar', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        if (!checkLockOrReject(user.id, reply))
            return;
        const body = (req.body || {});
        const agendaId = parsePositiveInt(body.agendaId);
        if (!agendaId) {
            return reply.code(400).send({ ok: false, error: 'agendaId obrigatorio.' });
        }
        const res = await dispatchDesktopAction('agenda_disparar', String(agendaId));
        return res.ok ? res : reply.code(502).send(res);
    });
    app.post('/api/live/telao/comando', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        if (!checkLockOrReject(user.id, reply))
            return;
        const body = (req.body || {});
        const cmd = (body.cmd || '').toLowerCase().trim();
        const allowed = {
            parar: 'telao_parar',
            ftb: 'ftb',
            overlay_off_all: 'overlay_off_all',
        };
        const act = allowed[cmd];
        if (!act) {
            return reply.code(400).send({ ok: false, error: 'Comando de telao invalido.' });
        }
        const res = await dispatchDesktopAction(act, '');
        return res.ok ? res : reply.code(502).send(res);
    });
}
