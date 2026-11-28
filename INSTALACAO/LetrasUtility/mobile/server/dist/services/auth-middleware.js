import { fbQueryOne } from '../db/firebird.js';
import { verifySessionToken } from './crypto.js';
const OPERATOR_CACHE_TTL_MS = 15_000;
const operatorCache = new Map();
export function isAdminPermissao(perm) {
    return (perm || '').toUpperCase().includes('ADMIN');
}
export function invalidateOperatorAuthCache(operatorId) {
    if (typeof operatorId === 'number') {
        operatorCache.delete(operatorId);
    }
    else {
        operatorCache.clear();
    }
}
export function extractBearerToken(req) {
    const auth = req.headers.authorization || '';
    if (!auth.toLowerCase().startsWith('bearer '))
        return '';
    return auth.slice(7).trim();
}
export function extractSessionUser(req) {
    const token = extractBearerToken(req);
    if (!token)
        return null;
    return verifySessionToken(token);
}
async function resolveLiveOperatorState(user) {
    const now = Date.now();
    const cached = operatorCache.get(user.id);
    if (cached && cached.exp > now) {
        return { ativo: cached.ativo, permissao: cached.permissao };
    }
    const row = await fbQueryOne('SELECT ATIVO, PERMISSAO FROM OPERADORES WHERE ID_OPERADOR = ?', [user.id]);
    const state = {
        ativo: Boolean(row && (row.ATIVO || '').trim().toUpperCase() === 'S'),
        permissao: (row?.PERMISSAO || user.permissao || 'OPERADOR').trim().toUpperCase(),
    };
    operatorCache.set(user.id, { ...state, exp: now + OPERATOR_CACHE_TTL_MS });
    return state;
}
export async function requireAuth(req, reply) {
    const user = extractSessionUser(req);
    if (!user) {
        reply.code(401).send({ ok: false, error: 'Sessao expirada ou nao autenticada. Faca login.' });
        return null;
    }
    const live = await resolveLiveOperatorState(user);
    if (!live.ativo) {
        reply.code(401).send({ ok: false, error: 'Operador inativo ou removido. Faca login novamente.' });
        return null;
    }
    return {
        ...user,
        permissao: live.permissao,
    };
}
export async function requireAdmin(req, reply) {
    const user = await requireAuth(req, reply);
    if (!user)
        return null;
    if (!isAdminPermissao(user.permissao)) {
        reply.code(403).send({ ok: false, error: 'Permissao de Administrador obrigatoria.' });
        return null;
    }
    return user;
}
