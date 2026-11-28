import { fbExecute, fbQueryOne } from '../db/firebird.js';
import { ehHashPbkdf2, gerarHashSenha, issueWsTicket, revokeSessionToken, signSessionToken, verificarSenha, } from '../services/crypto.js';
import { extractBearerToken, requireAuth } from '../services/auth-middleware.js';
import { gravarLogSistema } from '../services/audit.js';
const IP_WINDOW_MS = 5 * 60 * 1000;
const IP_BLOCK_MS = 5 * 60 * 1000;
const IP_MAX_FAILS = 15;
const ipFailTracker = new Map();
function recordIpLoginFailure(ip) {
    const now = Date.now();
    const prev = ipFailTracker.get(ip);
    if (!prev || now - prev.windowStart > IP_WINDOW_MS) {
        ipFailTracker.set(ip, { fails: 1, windowStart: now, blockedUntil: 0 });
        return;
    }
    prev.fails += 1;
    if (prev.fails >= IP_MAX_FAILS) {
        prev.blockedUntil = now + IP_BLOCK_MS;
    }
}
export async function registerAuthRoutes(app) {
    app.post('/api/auth/login', async (req, reply) => {
        const clientIp = (req.ip || 'unknown').trim();
        const ipState = ipFailTracker.get(clientIp);
        if (ipState && ipState.blockedUntil > Date.now()) {
            const seg = Math.ceil((ipState.blockedUntil - Date.now()) / 1000);
            return reply.code(429).send({
                ok: false,
                error: `Muitas tentativas de login deste IP. Aguarde ${seg}s.`,
            });
        }
        const body = (req.body || {});
        const usuario = (body.usuario || '').trim();
        const senha = body.senha || '';
        if (!usuario || !senha) {
            return reply.code(400).send({ ok: false, error: 'Informe usuario e senha.' });
        }
        const op = await fbQueryOne(`SELECT ID_OPERADOR, NOME, USUARIO, SENHA, PERMISSAO, ATIVO, TENTATIVAS_FALHAS, BLOQUEADO_ATE
       FROM OPERADORES
       WHERE UPPER(USUARIO) = UPPER(?)`, [usuario]);
        if (!op) {
            recordIpLoginFailure(clientIp);
            await gravarLogSistema(usuario, 'MOBILE_LOGIN', 'LOGIN_FALHA', 'Usuario nao encontrado via APK/Mobile');
            return reply.code(401).send({ ok: false, error: 'Usuario ou senha invalidos.' });
        }
        if ((op.ATIVO || '').trim().toUpperCase() !== 'S') {
            return reply.code(403).send({ ok: false, error: 'Operador inativo no sistema.' });
        }
        let tentBase = Number(op.TENTATIVAS_FALHAS || 0);
        if (op.BLOQUEADO_ATE) {
            const bloqueio = new Date(op.BLOQUEADO_ATE);
            if (!Number.isNaN(bloqueio.getTime()) && bloqueio.getTime() > Date.now()) {
                const seg = Math.ceil((bloqueio.getTime() - Date.now()) / 1000);
                return reply.code(429).send({
                    ok: false,
                    error: `Operador temporariamente bloqueado. Aguarde ${seg}s.`,
                });
            }
            // Bloqueio expirou: reinicia contador de tentativas
            tentBase = 0;
        }
        const ok = verificarSenha(senha, op.SENHA || '');
        if (!ok) {
            recordIpLoginFailure(clientIp);
            const tent = tentBase + 1;
            if (tent >= 5) {
                const ate = new Date(Date.now() + 60 * 1000);
                await fbExecute(`UPDATE OPERADORES SET TENTATIVAS_FALHAS = ?, BLOQUEADO_ATE = ? WHERE ID_OPERADOR = ?`, [tent, ate, op.ID_OPERADOR]);
            }
            else {
                await fbExecute(`UPDATE OPERADORES SET TENTATIVAS_FALHAS = ?, BLOQUEADO_ATE = NULL WHERE ID_OPERADOR = ?`, [tent, op.ID_OPERADOR]);
            }
            await gravarLogSistema(op.USUARIO, 'MOBILE_LOGIN', 'LOGIN_FALHA', `Senha invalida (tentativa ${tent})`);
            return reply.code(401).send({ ok: false, error: 'Usuario ou senha invalidos.' });
        }
        ipFailTracker.delete(clientIp);
        if (!ehHashPbkdf2(op.SENHA || '')) {
            const novoHash = gerarHashSenha(senha.trim());
            await fbExecute(`UPDATE OPERADORES
         SET SENHA = ?, TENTATIVAS_FALHAS = 0, BLOQUEADO_ATE = NULL, ULTIMO_ACESSO = CURRENT_TIMESTAMP
         WHERE ID_OPERADOR = ?`, [novoHash, op.ID_OPERADOR]);
        }
        else {
            await fbExecute(`UPDATE OPERADORES
         SET TENTATIVAS_FALHAS = 0, BLOQUEADO_ATE = NULL, ULTIMO_ACESSO = CURRENT_TIMESTAMP
         WHERE ID_OPERADOR = ?`, [op.ID_OPERADOR]);
        }
        const userPayload = {
            id: Number(op.ID_OPERADOR),
            usuario: (op.USUARIO || '').trim(),
            nome: (op.NOME || '').trim(),
            permissao: (op.PERMISSAO || 'OPERADOR').trim(),
        };
        const token = signSessionToken(userPayload);
        await gravarLogSistema(userPayload.usuario, 'MOBILE_LOGIN', 'LOGIN_SUCESSO', 'Autenticado via Letras Utility Mobile');
        return {
            ok: true,
            token,
            operador: userPayload,
        };
    });
    app.post('/api/auth/logout', async (req) => {
        const token = extractBearerToken(req);
        if (token) {
            revokeSessionToken(token);
        }
        return { ok: true };
    });
    app.post('/api/auth/ws-ticket', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        return { ok: true, ticket: issueWsTicket(user) };
    });
    app.get('/api/auth/me', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        return { ok: true, operador: user };
    });
}
