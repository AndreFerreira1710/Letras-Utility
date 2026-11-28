import { fbExecute, fbNextId, fbQuery, fbQueryOne } from '../db/firebird.js';
import { invalidateOperatorAuthCache, isAdminPermissao, requireAdmin, requireAuth, } from '../services/auth-middleware.js';
import { gerarHashSenha } from '../services/crypto.js';
import { gravarLogSistema } from '../services/audit.js';
import { notifyDesktopRefresh } from '../services/desktop-bridge.js';
import { broadcastRealtimeEvent } from '../services/realtime-hub.js';
import { parseIntClamped, parsePositiveInt } from '../utils/parse.js';
export async function registerConfigRoutes(app) {
    app.get('/api/config/operadores', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const rows = await fbQuery(`SELECT ID_OPERADOR, NOME, USUARIO, PERMISSAO, ATIVO, ULTIMO_ACESSO, EMAIL
       FROM OPERADORES
       ORDER BY NOME`);
        return {
            ok: true,
            items: rows.map((o) => ({
                id: Number(o.ID_OPERADOR),
                nome: (o.NOME || '').trim(),
                usuario: (o.USUARIO || '').trim(),
                permissao: (o.PERMISSAO || 'OPERADOR').trim(),
                ativo: (o.ATIVO || '').trim().toUpperCase() === 'S',
                ultimoAcesso: o.ULTIMO_ACESSO,
                email: (o.EMAIL || '').trim(),
            })),
        };
    });
    app.post('/api/config/operadores', async (req, reply) => {
        const admin = await requireAdmin(req, reply);
        if (!admin)
            return;
        const body = (req.body || {});
        const nome = (body.nome || '').trim();
        const usuario = (body.usuario || '').trim();
        const senha = (body.senha || '').trim();
        if (!nome || !usuario || !senha) {
            return reply.code(400).send({ ok: false, error: 'Nome, usuario e senha sao obrigatorios.' });
        }
        if (senha.length < 4) {
            return reply.code(400).send({ ok: false, error: 'A senha deve possuir no minimo 4 caracteres.' });
        }
        const dup = await fbQueryOne('SELECT ID_OPERADOR FROM OPERADORES WHERE UPPER(USUARIO) = UPPER(?)', [usuario]);
        if (dup) {
            return reply.code(409).send({ ok: false, error: 'Ja existe um operador com este usuario.' });
        }
        const id = await fbNextId('GEN_OPERADORES_ID');
        const hash = gerarHashSenha(senha);
        const permissao = (body.permissao || 'OPERADOR').trim().toUpperCase().slice(0, 20);
        const ativo = body.ativo === false ? 'N' : 'S';
        await fbExecute(`INSERT INTO OPERADORES (ID_OPERADOR, NOME, USUARIO, SENHA, PERMISSAO, ATIVO, DATA_CADASTRO, EMAIL, TENTATIVAS_FALHAS)
       VALUES (?, ?, ?, ?, ?, ?, CURRENT_TIMESTAMP, ?, 0)`, [id, nome.slice(0, 100), usuario.slice(0, 50), hash, permissao, ativo, (body.email || '').trim().slice(0, 100)]);
        await gravarLogSistema(admin.usuario, 'MOBILE_CONFIG', 'CRIOU_OPERADOR', `${usuario} (${permissao})`);
        notifyDesktopRefresh('operadores');
        broadcastRealtimeEvent('operador_changed', { id, action: 'created' });
        return { ok: true, id };
    });
    app.put('/api/config/operadores/:id', async (req, reply) => {
        const admin = await requireAdmin(req, reply);
        if (!admin)
            return;
        const id = parsePositiveInt(req.params.id);
        if (!id) {
            return reply.code(400).send({ ok: false, error: 'ID invalido.' });
        }
        const body = (req.body || {});
        const current = await fbQueryOne('SELECT PERMISSAO, ATIVO FROM OPERADORES WHERE ID_OPERADOR = ?', [id]);
        if (!current) {
            return reply.code(404).send({ ok: false, error: 'Operador nao encontrado.' });
        }
        const wasActiveAdmin = isAdminPermissao(current.PERMISSAO) &&
            (current.ATIVO || '').trim().toUpperCase() === 'S';
        const nextPerm = typeof body.permissao === 'string' && body.permissao.trim()
            ? body.permissao.trim().toUpperCase()
            : (current.PERMISSAO || '').trim().toUpperCase();
        const nextAtivo = typeof body.ativo === 'boolean' ? body.ativo : (current.ATIVO || '').trim().toUpperCase() === 'S';
        if (wasActiveAdmin && (!isAdminPermissao(nextPerm) || !nextAtivo)) {
            const admins = await fbQueryOne(`SELECT COUNT(*) AS QTD FROM OPERADORES WHERE UPPER(PERMISSAO) CONTAINING 'ADMIN' AND UPPER(TRIM(ATIVO)) = 'S' AND ID_OPERADOR <> ?`, [id]);
            if (Number(admins?.QTD || 0) === 0) {
                return reply
                    .code(400)
                    .send({ ok: false, error: 'Nao e permitido desativar ou remover permissao do ultimo ADMIN ativo.' });
            }
        }
        const sets = [];
        const params = [];
        if (typeof body.nome === 'string' && body.nome.trim()) {
            sets.push('NOME = ?');
            params.push(body.nome.trim().slice(0, 100));
        }
        if (typeof body.permissao === 'string' && body.permissao.trim()) {
            sets.push('PERMISSAO = ?');
            params.push(body.permissao.trim().toUpperCase().slice(0, 20));
        }
        if (typeof body.ativo === 'boolean') {
            sets.push('ATIVO = ?');
            params.push(body.ativo ? 'S' : 'N');
        }
        if (typeof body.email === 'string') {
            sets.push('EMAIL = ?');
            params.push(body.email.trim().slice(0, 100));
        }
        if (typeof body.senha === 'string' && body.senha.trim()) {
            if (body.senha.trim().length < 4) {
                return reply.code(400).send({ ok: false, error: 'A senha deve possuir no minimo 4 caracteres.' });
            }
            sets.push('SENHA = ?, TENTATIVAS_FALHAS = 0, BLOQUEADO_ATE = NULL');
            params.push(gerarHashSenha(body.senha.trim()));
        }
        if (sets.length === 0) {
            return reply.code(400).send({ ok: false, error: 'Nenhum campo para atualizar.' });
        }
        params.push(id);
        await fbExecute(`UPDATE OPERADORES SET ${sets.join(', ')} WHERE ID_OPERADOR = ?`, params);
        invalidateOperatorAuthCache(id);
        await gravarLogSistema(admin.usuario, 'MOBILE_CONFIG', 'EDITOU_OPERADOR', `ID #${id}`);
        notifyDesktopRefresh('operadores');
        broadcastRealtimeEvent('operador_changed', { id, action: 'updated' });
        return { ok: true };
    });
    app.get('/api/config/cultos-semana', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const rows = await fbQuery(`SELECT ID_CULTO, DIA_SEMANA, TURNO, NOME_CULTO, ATIVO, HORA_INICIO, HORA_FIM, TOLERANCIA_MIN
       FROM CULTOS_SEMANA
       ORDER BY DIA_SEMANA, TURNO`);
        return {
            ok: true,
            items: rows.map((c) => ({
                id: Number(c.ID_CULTO),
                diaSemana: Number(c.DIA_SEMANA),
                turno: Number(c.TURNO),
                nomeCulto: (c.NOME_CULTO || '').trim(),
                ativo: (c.ATIVO || '').trim().toUpperCase() === 'S',
                horaInicio: (c.HORA_INICIO || '').trim(),
                horaFim: (c.HORA_FIM || '').trim(),
                toleranciaMin: Number(c.TOLERANCIA_MIN || 30),
            })),
        };
    });
    app.put('/api/config/cultos-semana/:id', async (req, reply) => {
        const user = await requireAdmin(req, reply);
        if (!user)
            return;
        const id = parsePositiveInt(req.params.id);
        if (!id) {
            return reply.code(400).send({ ok: false, error: 'ID invalido.' });
        }
        const body = (req.body || {});
        await fbExecute(`UPDATE CULTOS_SEMANA
       SET NOME_CULTO = ?, ATIVO = ?, HORA_INICIO = ?, HORA_FIM = ?, TOLERANCIA_MIN = ?, DATA_ATUALIZACAO = CURRENT_TIMESTAMP
       WHERE ID_CULTO = ?`, [
            (body.nomeCulto || 'Culto').trim().slice(0, 80),
            body.ativo ? 'S' : 'N',
            (body.horaInicio || '19:00').trim().slice(0, 5),
            (body.horaFim || '21:30').trim().slice(0, 5),
            parseIntClamped(body.toleranciaMin, 30, 0, 120),
            id,
        ]);
        notifyDesktopRefresh('cultos_semana');
        broadcastRealtimeEvent('cultos_semana_changed', { id });
        return { ok: true };
    });
}
