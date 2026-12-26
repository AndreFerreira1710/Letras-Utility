import os from 'node:os';
import zlib from 'node:zlib';
import Fastify from 'fastify';
import cors from '@fastify/cors';
import websocket from '@fastify/websocket';
import { env } from './config/env.js';
import { destroyFirebirdPool, fbCheckHealth } from './db/firebird.js';
import { dispatchDesktopAction, fetchDesktopState, getBridgeTelemetry, startDesktopStatePoller, stopDesktopStatePoller, } from './services/desktop-bridge.js';
import { broadcastRealtimeEvent, disconnectAllRealtimeClients, disconnectRealtimeClientsByType, getPresenceState, getRealtimeClientCounts, isControlLockedByAnother, registerRealtimeClient, setStageAlert, } from './services/realtime-hub.js';
import { parseFloatClamped } from './utils/parse.js';
import { getWebServerStatus, serveSpaFromFastify, startWebServer, stopWebServer, } from './services/web-server.js';
import { ensureHinosIndexLoaded } from './services/dtsearch.js';
import { encerrarMotores } from './services/wmb-motor.js';
import { requireAdmin } from './services/auth-middleware.js';
import { consumeWsTicket, INTERNAL_SECRET, safeCompareSecret, verifySessionToken } from './services/crypto.js';
import { registerModuleRoutes } from './routes/index.js';
const shouldAutoStartWeb = process.argv.includes('--web')
    ? true
    : process.argv.includes('--no-web')
        ? false
        : env.web.enabled;
const REDACTED_KEYS = new Set([
    'senha',
    'password',
    'pin',
    'token',
    'chavestream',
    'streamkey',
    'apikey',
    'geminiapikey',
    'secret',
]);
function isLocalhostIp(ip) {
    const clean = (ip || '').trim();
    return clean === '127.0.0.1' || clean === '::1' || clean === '::ffff:127.0.0.1';
}
function isLocalhostWithSecret(req) {
    if (!isLocalhostIp(req.ip))
        return false;
    const raw = req.headers['x-internal-secret'];
    const provided = Array.isArray(raw) ? raw[0] : raw;
    return safeCompareSecret(provided, INTERNAL_SECRET);
}
function isAllowedCorsOrigin(origin) {
    if (!origin)
        return true;
    if (env.corsOrigins.includes(origin))
        return true;
    if (/^(capacitor|ionic):\/\/localhost(?::\d+)?$/i.test(origin))
        return true;
    try {
        const parsed = new URL(origin);
        const host = parsed.hostname.toLowerCase();
        if (host === 'localhost' || host === '127.0.0.1' || host === '::1')
            return true;
        if (/^10\.\d{1,3}\.\d{1,3}\.\d{1,3}$/.test(host))
            return true;
        if (/^192\.168\.\d{1,3}\.\d{1,3}$/.test(host))
            return true;
        const m172 = /^172\.(\d{1,2})\.\d{1,3}\.\d{1,3}$/.exec(host);
        if (m172 && Number(m172[1]) >= 16 && Number(m172[1]) <= 31)
            return true;
    }
    catch {
        return false;
    }
    return false;
}
const startedAt = new Date();
const app = Fastify({
    logger: {
        redact: {
            paths: ['req.headers.authorization', 'req.headers["x-internal-secret"]', 'req.headers["x-vmix-pin"]'],
            censor: '<redacted>',
        },
        serializers: {
            req(request) {
                const cleanUrl = (request.url || '').replace(/([?&](?:token|ticket)=)[^&]*/gi, '$1<redacted>');
                return {
                    method: request.method,
                    url: cleanUrl,
                    host: request.host,
                    remoteAddress: request.ip,
                };
            },
        },
    },
    bodyLimit: 25 * 1024 * 1024,
});
function getLocalLanIps() {
    const nets = os.networkInterfaces();
    const out = [];
    for (const [name, addrs] of Object.entries(nets)) {
        for (const addr of addrs || []) {
            if (addr.family === 'IPv4' && !addr.internal && !addr.address.startsWith('169.254.')) {
                out.push({ iface: name, ip: addr.address });
            }
        }
    }
    return out;
}
// O app sempre mandou "application/json", ate sem corpo (DELETE), e o Fastify recusava com 400.
const lerJson = app.getDefaultJsonParser('error', 'error');
app.addContentTypeParser('application/json', { parseAs: 'string' }, (req, body, done) => {
    if (body === '')
        done(null, undefined);
    else
        lerJson(req, body, done);
});
await app.register(cors, {
    origin: (origin, cb) => {
        if (isAllowedCorsOrigin(origin)) {
            cb(null, true);
        }
        else {
            cb(null, false);
        }
    },
    methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    maxAge: 86400,
});
await app.register(websocket);
app.setErrorHandler((err, _req, reply) => {
    app.log.error(err);
    const statusCode = typeof err.statusCode === 'number' &&
        err.statusCode >= 400 &&
        err.statusCode < 500
        ? err.statusCode
        : 500;
    const message = statusCode < 500 && err instanceof Error
        ? err.message
        : 'Erro interno no servidor LAN.';
    return reply.code(statusCode).send({ ok: false, error: message });
});
app.addHook('preHandler', async (req) => {
    if (req.method !== 'GET' && req.method !== 'OPTIONS' && req.url.startsWith('/api/')) {
        const raw = req.body;
        const safeBody = raw && typeof raw === 'object'
            ? Object.fromEntries(Object.entries(raw).map(([k, v]) => [
                k,
                REDACTED_KEYS.has(k.toLowerCase())
                    ? '<redacted>'
                    : k === 'dataBase64' && typeof v === 'string'
                        ? `<base64:${v.length}B>`
                        : v,
            ]))
            : raw;
        req.log.info({ mobileAction: { method: req.method, url: req.url, body: safeBody } }, 'MOBILE_CMD');
    }
});
app.addHook('onSend', async (req, reply, payload) => {
    if (typeof payload === 'string' && payload.length >= 1024 && !reply.getHeader('content-encoding')) {
        const accept = String(req.headers['accept-encoding'] || '');
        if (/\bgzip\b/i.test(accept)) {
            reply.header('Content-Encoding', 'gzip');
            reply.header('Vary', 'Accept-Encoding');
            return zlib.gzipSync(Buffer.from(payload, 'utf8'));
        }
    }
    return payload;
});
app.get('/web-config.json', async () => ({
    ok: true,
    service: 'letras-utility-lan-server',
    apiPort: env.port,
    webPort: env.web.port,
}));
app.get('/api/pairing/info', async () => {
    const lanIps = getLocalLanIps();
    const primaryIp = lanIps[0]?.ip || '127.0.0.1';
    const hostname = os.hostname().toLowerCase().replace(/[^a-z0-9-]/g, '');
    const mdnsHost = hostname ? `${hostname}.local` : 'letras.local';
    const webStatus = getWebServerStatus();
    return {
        ok: true,
        host: primaryIp,
        port: env.port,
        webPort: env.web.port,
        webRunning: webStatus.running,
        mdnsHost,
        apiUrl: `http://${primaryIp}:${env.port}`,
        webUrl: `http://${primaryIp}:${webStatus.running ? env.web.port : env.port}`,
        mdnsUrl: `http://${mdnsHost}:${env.port}`,
        lanIps,
        qrPayload: JSON.stringify({
            app: 'letras-utility',
            v: 2,
            host: primaryIp,
            port: env.port,
            mdns: mdnsHost,
        }),
    };
});
app.get('/api/health', async () => {
    const [fb, desktop] = await Promise.all([fbCheckHealth(), fetchDesktopState()]);
    const wsCounts = getRealtimeClientCounts();
    const webStatus = getWebServerStatus();
    return {
        ok: fb.online,
        service: 'letras-utility-lan-server',
        fase: 2,
        timestamp: new Date().toISOString(),
        pid: process.pid,
        uptimeSec: Math.floor(process.uptime()),
        firebirdTarget: `${env.firebird.host}:${env.firebird.port}`,
        firebirdOnline: fb.online,
        firebirdLatencyMs: fb.latencyMs,
        firebirdError: fb.error,
        desktopBridgeOnline: desktop.online,
        desktopTelaoVisivel: desktop.telaoVisivel,
        desktopProgramOwner: desktop.programOwner,
        wsClients: wsCounts.total,
        wsMobileClients: wsCounts.mobile,
        wsWebClients: wsCounts.web,
        webRunning: webStatus.running,
        webPort: webStatus.port,
    };
});
app.get('/api/diagnostics', async (req, reply) => {
    if (!isLocalhostWithSecret(req)) {
        const admin = await requireAdmin(req, reply);
        if (!admin)
            return;
    }
    const [fb, desktop] = await Promise.all([fbCheckHealth(), fetchDesktopState()]);
    const mem = process.memoryUsage();
    const bridge = getBridgeTelemetry();
    const wsCounts = getRealtimeClientCounts();
    const webStatus = getWebServerStatus();
    return {
        ok: true,
        timestamp: new Date().toISOString(),
        process: {
            pid: process.pid,
            nodeVersion: process.version,
            startedAt: startedAt.toISOString(),
            uptimeSec: Math.floor(process.uptime()),
            rssMB: Number((mem.rss / (1024 * 1024)).toFixed(1)),
            heapUsedMB: Number((mem.heapUsed / (1024 * 1024)).toFixed(1)),
        },
        network: {
            host: env.host,
            port: env.port,
            lanIps: getLocalLanIps(),
            wsClients: wsCounts.total,
            wsMobileClients: wsCounts.mobile,
            wsWebClients: wsCounts.web,
        },
        web: {
            running: webStatus.running,
            port: webStatus.port,
            distReady: webStatus.distReady,
            requestsServed: webStatus.requestsServed,
            lastError: webStatus.lastError,
        },
        firebird: {
            target: `${env.firebird.host}:${env.firebird.port}`,
            database: env.firebird.database,
            online: fb.online,
            latencyMs: fb.latencyMs,
            error: fb.error || '',
        },
        desktopBridge: {
            url: env.desktopBridge.baseUrl,
            online: desktop.online,
            telaoVisivel: desktop.telaoVisivel,
            programOwner: desktop.programOwner,
            programTitle: desktop.programTitle,
            previewTitle: desktop.previewTitle,
            hinoAtivo: desktop.hino.ativo,
            hinoTitulo: desktop.hino.titulo,
            totalDispatched: bridge.totalDispatched,
            totalFailed: bridge.totalFailed,
            recentLogs: bridge.recentLogs,
        },
    };
});
app.get('/ws', { websocket: true }, async (socket, req) => {
    const wsQuery = req.query || {};
    let wsUser = null;
    if (!isLocalhostWithSecret(req)) {
        const qsTicket = (wsQuery.ticket || '').trim();
        const qsToken = (wsQuery.token || '').trim();
        const hdrAuth = req.headers.authorization || '';
        const bearer = hdrAuth.toLowerCase().startsWith('bearer ') ? hdrAuth.slice(7).trim() : '';
        const user = (qsTicket ? consumeWsTicket(qsTicket) : null) || verifySessionToken(qsToken || bearer);
        if (!user) {
            socket.close(4401, 'Unauthorized');
            return;
        }
        wsUser = user;
    }
    else {
        wsUser = { id: 0, usuario: 'desktop', nome: 'Desktop Local', permissao: 'ADMIN' };
    }
    const clientType = (wsQuery.client || '').trim().toLowerCase() === 'web' ? 'web' : 'mobile';
    registerRealtimeClient(socket, clientType, wsUser);
    socket.send(JSON.stringify({
        type: 'welcome',
        service: 'letras-utility-lan-server',
        fase: 2,
        timestamp: new Date().toISOString(),
    }));
    const [state, presence] = await Promise.all([fetchDesktopState(), Promise.resolve(getPresenceState())]);
    if (socket.readyState === 1) {
        socket.send(JSON.stringify({
            type: 'desktop_state',
            timestamp: new Date().toISOString(),
            payload: state,
        }));
        socket.send(JSON.stringify({
            type: 'presence_changed',
            timestamp: new Date().toISOString(),
            payload: presence,
        }));
    }
    let lastLaserAt = 0;
    let lastZoomAt = 0;
    socket.on('message', (raw) => {
        const text = raw.toString();
        if (text === 'ping') {
            socket.send(JSON.stringify({ type: 'pong', timestamp: new Date().toISOString() }));
            return;
        }
        if (!text.startsWith('{'))
            return;
        try {
            const msg = JSON.parse(text);
            if (wsUser && isControlLockedByAnother(wsUser.id))
                return;
            const now = Date.now();
            if (msg.type === 'img_laser') {
                if (msg.ativo && now - lastLaserAt < 40)
                    return;
                lastLaserAt = now;
                const flag = msg.ativo ? 1 : 0;
                const x = parseFloatClamped(msg.x, 0.5, 0, 1).toFixed(4);
                const y = parseFloatClamped(msg.y, 0.5, 0, 1).toFixed(4);
                void dispatchDesktopAction('img_laser', `${flag}|${x}|${y}`);
            }
            else if (msg.type === 'img_zoom_pan') {
                if (now - lastZoomAt < 40)
                    return;
                lastZoomAt = now;
                const z = parseFloatClamped(msg.zoom, 1, 1, 5).toFixed(3);
                const px = parseFloatClamped(msg.panX, 0, -1, 1).toFixed(4);
                const py = parseFloatClamped(msg.panY, 0, -1, 1).toFixed(4);
                void dispatchDesktopAction('img_zoom_pan', `${z}|${px}|${py}`);
            }
            else if (msg.type === 'telestrator') {
                broadcastRealtimeEvent('telestrator', {
                    stroke: msg.stroke ?? null,
                    clear: Boolean(msg.clear),
                    author: wsUser?.nome || 'Operador',
                });
            }
            else if (msg.type === 'stage_alert') {
                setStageAlert(msg.text || '', wsUser?.nome || 'Cabine');
            }
        }
        catch {
            // ignore malformed ws message
        }
    });
});
await registerModuleRoutes(app);
app.setNotFoundHandler(async (req, reply) => {
    const served = await serveSpaFromFastify(req, reply);
    if (served)
        return;
    return reply.code(404).send({ ok: false, error: `Rota nao encontrada: ${req.method} ${req.url}` });
});
startDesktopStatePoller();
ensureHinosIndexLoaded(false).catch(() => { });
let shuttingDown = false;
const shutdown = async () => {
    if (shuttingDown)
        return;
    shuttingDown = true;
    stopDesktopStatePoller();
    encerrarMotores();
    disconnectAllRealtimeClients();
    await stopWebServer();
    await destroyFirebirdPool();
    await app.close();
    process.exit(0);
};
process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);
app.post('/api/internal/web/start', async (req, reply) => {
    if (!isLocalhostWithSecret(req)) {
        return reply.code(403).send({ ok: false, error: 'Acesso interno nao autorizado.' });
    }
    const res = await startWebServer();
    return {
        ok: res.ok,
        error: res.error || '',
        web: getWebServerStatus(),
    };
});
app.post('/api/internal/web/stop', async (req, reply) => {
    if (!isLocalhostWithSecret(req)) {
        return reply.code(403).send({ ok: false, error: 'Acesso interno nao autorizado.' });
    }
    await stopWebServer();
    disconnectRealtimeClientsByType('web');
    return {
        ok: true,
        web: getWebServerStatus(),
    };
});
app.post('/api/internal/shutdown', async (req, reply) => {
    if (!isLocalhostWithSecret(req)) {
        return reply.code(403).send({ ok: false, error: 'Acesso interno nao autorizado.' });
    }
    setTimeout(() => {
        void shutdown();
    }, 50);
    return { ok: true };
});
try {
    await app.listen({ host: env.host, port: env.port });
    if (shouldAutoStartWeb) {
        const webRes = await startWebServer();
        if (webRes.ok) {
            app.log.info({ webPort: env.web.port, distDir: env.web.distDir }, 'Web SPA server started');
        }
        else {
            app.log.warn({ webPort: env.web.port, error: webRes.error }, 'Web SPA server failed to start');
        }
    }
}
catch (err) {
    app.log.error(err);
    process.exit(1);
}
