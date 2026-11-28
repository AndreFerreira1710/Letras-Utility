import crypto from 'node:crypto';
import fs from 'node:fs';
import { env } from '../config/env.js';
const TOKEN_TTL_MS = 7 * 24 * 60 * 60 * 1000;
const WS_TICKET_TTL_MS = 30 * 1000;
const PBKDF2_ITERATIONS = 100_000;
function loadOrCreateSecretFile(secretPath, envVarValue) {
    if (envVarValue && envVarValue.trim().length >= 16) {
        return envVarValue.trim();
    }
    try {
        if (fs.existsSync(secretPath)) {
            const existing = fs.readFileSync(secretPath, 'utf8').trim();
            if (existing.length >= 32)
                return existing;
        }
        const generated = crypto.randomBytes(32).toString('hex');
        fs.writeFileSync(secretPath, generated, { encoding: 'utf8', mode: 0o600 });
        return generated;
    }
    catch {
        return crypto.randomBytes(32).toString('hex');
    }
}
const TOKEN_SECRET = loadOrCreateSecretFile(env.paths.sessionSecretFile, process.env.SESSION_SECRET);
export const INTERNAL_SECRET = loadOrCreateSecretFile(env.paths.internalSecretFile, process.env.INTERNAL_SECRET);
function safeCompareStr(a, b) {
    const bufA = Buffer.from(a, 'utf8');
    const bufB = Buffer.from(b, 'utf8');
    if (bufA.length !== bufB.length)
        return false;
    return crypto.timingSafeEqual(bufA, bufB);
}
export function safeCompareSecret(a, b) {
    const sA = (a || '').trim();
    const sB = (b || '').trim();
    if (!sA || !sB)
        return false;
    return safeCompareStr(sA, sB);
}
function sha256HexUpper(input, encoding = 'latin1') {
    return crypto.createHash('sha256').update(Buffer.from(input, encoding)).digest('hex').toUpperCase();
}
function pbkdf2HexUpper(senha, saltHex, iterations, encoding = 'latin1') {
    return crypto
        .pbkdf2Sync(Buffer.from(senha, encoding), Buffer.from(saltHex, 'latin1'), iterations, 32, 'sha256')
        .toString('hex')
        .toUpperCase();
}
export function ehHashPbkdf2(hashSalvo) {
    const s = (hashSalvo || '').trim();
    return /^PBKDF2\$\d+\$[0-9a-fA-F]{32}\$[0-9a-fA-F]{64}$/.test(s);
}
export function ehHashSenhaValido(hashSalvo) {
    const s = (hashSalvo || '').trim();
    return ehHashPbkdf2(s) || /^[0-9a-fA-F]{32}:[0-9a-fA-F]{64}$/.test(s);
}
/**
 * Compativel com uCriptografia.pas (Delphi 7):
 * PBKDF2$100000$<SALT32HEX_UPPER>$<DK64HEX_UPPER> (111 chars, cabe em VARCHAR(128))
 */
export function gerarHashSenha(senha) {
    const salt = crypto.randomBytes(16).toString('hex').toUpperCase();
    const dk = pbkdf2HexUpper(senha, salt, PBKDF2_ITERATIONS, 'latin1');
    return `PBKDF2$${PBKDF2_ITERATIONS}$${salt}$${dk}`;
}
export function verificarSenha(senhaInformada, hashSalvo) {
    const senha = senhaInformada ?? '';
    const salvo = (hashSalvo ?? '').trim();
    if (!senha.trim() || !salvo)
        return false;
    if (ehHashPbkdf2(salvo)) {
        const parts = salvo.split('$');
        const iters = Number(parts[1]);
        if (!Number.isInteger(iters) || iters < 1000 || iters > 500_000)
            return false;
        const salt = parts[2];
        const esperado = parts[3].toUpperCase();
        return (safeCompareStr(pbkdf2HexUpper(senha, salt, iters, 'latin1'), esperado) ||
            safeCompareStr(pbkdf2HexUpper(senha, salt, iters, 'utf8'), esperado));
    }
    if (/^[0-9a-fA-F]{32}:[0-9a-fA-F]{64}$/.test(salvo)) {
        const salt = salvo.slice(0, 32);
        const esperado = salvo.slice(33, 97).toUpperCase();
        // Delphi 7 usa AnsiString (latin1/cp1252); checa tambem utf8 como fallback
        return (safeCompareStr(sha256HexUpper(salt + senha, 'latin1'), esperado) ||
            safeCompareStr(sha256HexUpper(salt + senha, 'utf8'), esperado));
    }
    // Compatibilidade com senhas legadas em texto puro
    return safeCompareStr(senha.trim(), salvo);
}
const revokedTokenDigests = new Map();
function tokenDigest(token) {
    return crypto.createHash('sha256').update(token, 'utf8').digest('hex');
}
function pruneRevokedTokens() {
    const now = Date.now();
    for (const [k, exp] of revokedTokenDigests.entries()) {
        if (exp <= now)
            revokedTokenDigests.delete(k);
    }
}
export function revokeSessionToken(token) {
    if (!token)
        return;
    const clean = token.trim();
    if (!clean)
        return;
    pruneRevokedTokens();
    revokedTokenDigests.set(tokenDigest(clean), Date.now() + TOKEN_TTL_MS);
}
export function isTokenRevoked(token) {
    if (!token)
        return false;
    const clean = token.trim();
    if (!clean)
        return false;
    const dig = tokenDigest(clean);
    const exp = revokedTokenDigests.get(dig);
    if (exp === undefined)
        return false;
    if (exp <= Date.now()) {
        revokedTokenDigests.delete(dig);
        return false;
    }
    return true;
}
const wsTickets = new Map();
export function issueWsTicket(user) {
    const now = Date.now();
    for (const [k, v] of wsTickets.entries()) {
        if (v.exp <= now)
            wsTickets.delete(k);
    }
    const ticket = crypto.randomBytes(24).toString('base64url');
    wsTickets.set(ticket, { user, exp: now + WS_TICKET_TTL_MS });
    return ticket;
}
export function consumeWsTicket(ticket) {
    if (!ticket)
        return null;
    const clean = ticket.trim();
    if (!clean)
        return null;
    const entry = wsTickets.get(clean);
    if (!entry)
        return null;
    wsTickets.delete(clean);
    if (entry.exp <= Date.now())
        return null;
    return entry.user;
}
export function signSessionToken(payload) {
    const full = { ...payload, iat: Date.now() };
    const body = Buffer.from(JSON.stringify(full), 'utf8').toString('base64url');
    const sig = crypto.createHmac('sha256', TOKEN_SECRET).update(body).digest('base64url');
    return `${body}.${sig}`;
}
export function verifySessionToken(token) {
    if (!token)
        return null;
    const clean = token.trim();
    if (isTokenRevoked(clean))
        return null;
    const parts = clean.split('.');
    if (parts.length !== 2)
        return null;
    const [body, sig] = parts;
    const expectedSig = crypto.createHmac('sha256', TOKEN_SECRET).update(body).digest('base64url');
    if (sig.length !== expectedSig.length)
        return null;
    if (!crypto.timingSafeEqual(Buffer.from(sig), Buffer.from(expectedSig)))
        return null;
    try {
        const parsed = JSON.parse(Buffer.from(body, 'base64url').toString('utf8'));
        if (!parsed || typeof parsed.iat !== 'number' || Date.now() - parsed.iat > TOKEN_TTL_MS) {
            return null;
        }
        return parsed;
    }
    catch {
        return null;
    }
}
