import fs from 'node:fs';
import fsp from 'node:fs/promises';
import http from 'node:http';
import path from 'node:path';
import zlib from 'node:zlib';
import { env } from '../config/env.js';
const MIME_TYPES = {
    '.html': 'text/html; charset=utf-8',
    '.js': 'application/javascript; charset=utf-8',
    '.mjs': 'application/javascript; charset=utf-8',
    '.css': 'text/css; charset=utf-8',
    '.json': 'application/json; charset=utf-8',
    '.ico': 'image/x-icon',
    '.svg': 'image/svg+xml',
    '.png': 'image/png',
    '.jpg': 'image/jpeg',
    '.jpeg': 'image/jpeg',
    '.webp': 'image/webp',
    '.woff': 'font/woff',
    '.woff2': 'font/woff2',
    '.ttf': 'font/ttf',
    '.map': 'application/json; charset=utf-8',
    '.txt': 'text/plain; charset=utf-8',
};
const ASSET_EXTS = new Set([
    '.js',
    '.mjs',
    '.css',
    '.map',
    '.png',
    '.jpg',
    '.jpeg',
    '.webp',
    '.svg',
    '.ico',
    '.woff',
    '.woff2',
    '.ttf',
    '.json',
]);
let httpServer = null;
let startedAtIso = null;
let lastErrorMsg = '';
let requestsServedCount = 0;
export function isWebDistReady() {
    return fs.existsSync(path.join(env.web.distDir, 'index.html'));
}
export function getWebServerStatus() {
    return {
        running: httpServer !== null && httpServer.listening,
        port: env.web.port,
        distDir: env.web.distDir,
        distReady: isWebDistReady(),
        startedAt: startedAtIso,
        lastError: lastErrorMsg,
        requestsServed: requestsServedCount,
    };
}
function sendJson(res, statusCode, payload) {
    const body = JSON.stringify(payload);
    res.writeHead(statusCode, {
        'Content-Type': 'application/json; charset=utf-8',
        'Cache-Control': 'no-store',
        'Access-Control-Allow-Origin': '*',
        'Content-Length': Buffer.byteLength(body),
    });
    res.end(body);
}
const COMPRESSIBLE_EXTS = new Set(['.html', '.js', '.mjs', '.css', '.json', '.svg', '.txt', '.map']);
const assetCache = new Map();
async function loadAssetWithCache(filePath, stat) {
    const etag = `W/"${stat.size}-${Math.trunc(stat.mtimeMs)}"`;
    const cached = assetCache.get(filePath);
    if (cached && cached.etag === etag) {
        return cached;
    }
    const raw = await fsp.readFile(filePath);
    const ext = path.extname(filePath).toLowerCase();
    const entry = { etag, raw };
    if (COMPRESSIBLE_EXTS.has(ext) && raw.length >= 512) {
        entry.gzip = zlib.gzipSync(raw, { level: 6 });
        entry.br = zlib.brotliCompressSync(raw, {
            params: { [zlib.constants.BROTLI_PARAM_QUALITY]: 4 },
        });
    }
    if (assetCache.size > 120) {
        const firstKey = assetCache.keys().next().value;
        if (firstKey)
            assetCache.delete(firstKey);
    }
    assetCache.set(filePath, entry);
    return entry;
}
async function sendFile(req, res, filePath, cacheControl) {
    const ext = path.extname(filePath).toLowerCase();
    const contentType = MIME_TYPES[ext] || 'application/octet-stream';
    const stat = await fsp.stat(filePath);
    const asset = await loadAssetWithCache(filePath, stat);
    const inm = req.headers['if-none-match'];
    if (inm && inm === asset.etag) {
        res.writeHead(304, {
            ETag: asset.etag,
            'Cache-Control': cacheControl,
        });
        res.end();
        return;
    }
    const acceptEnc = String(req.headers['accept-encoding'] || '');
    let body = asset.raw;
    const headers = {
        'Content-Type': contentType,
        'Cache-Control': cacheControl,
        ETag: asset.etag,
        Vary: 'Accept-Encoding',
    };
    if (asset.br && /\bbr\b/i.test(acceptEnc)) {
        body = asset.br;
        headers['Content-Encoding'] = 'br';
    }
    else if (asset.gzip && /\bgzip\b/i.test(acceptEnc)) {
        body = asset.gzip;
        headers['Content-Encoding'] = 'gzip';
    }
    headers['Content-Length'] = body.length;
    res.writeHead(200, headers);
    if (req.method === 'HEAD') {
        res.end();
        return;
    }
    res.end(body);
}
export async function serveSpaFromFastify(req, reply) {
    if (req.method !== 'GET' && req.method !== 'HEAD')
        return false;
    const rawUrl = req.url || '/';
    const qIdx = rawUrl.indexOf('?');
    const rawPath = qIdx >= 0 ? rawUrl.slice(0, qIdx) : rawUrl;
    if (rawPath.startsWith('/api/') || rawPath === '/ws')
        return false;
    if (!isWebDistReady())
        return false;
    let pathname = '/';
    try {
        pathname = decodeURIComponent(rawPath);
    }
    catch {
        return false;
    }
    const distRoot = path.resolve(env.web.distDir);
    const rel = pathname.replace(/^\/+/, '');
    let candidate = rel ? path.resolve(distRoot, rel) : path.join(distRoot, 'index.html');
    if (candidate !== distRoot && !candidate.startsWith(distRoot + path.sep)) {
        return false;
    }
    let st = await fsp.stat(candidate).catch(() => null);
    if (!st || !st.isFile()) {
        const ext = path.extname(pathname).toLowerCase();
        if (ext && ASSET_EXTS.has(ext)) {
            return false;
        }
        candidate = path.join(distRoot, 'index.html');
        st = await fsp.stat(candidate).catch(() => null);
        if (!st || !st.isFile())
            return false;
    }
    requestsServedCount += 1;
    const fileName = path.basename(candidate);
    const isIndex = fileName.toLowerCase() === 'index.html';
    const isHashed = /-(?:[A-Za-z0-9_-]{8})\.(?:js|css)$/i.test(fileName);
    const cacheControl = isIndex
        ? 'no-cache, no-store, must-revalidate'
        : isHashed
            ? 'public, max-age=31536000, immutable'
            : 'public, max-age=300';
    const ext = path.extname(candidate).toLowerCase();
    const contentType = MIME_TYPES[ext] || 'application/octet-stream';
    const asset = await loadAssetWithCache(candidate, st);
    const inm = req.headers['if-none-match'];
    if (inm && inm === asset.etag) {
        reply.header('ETag', asset.etag).header('Cache-Control', cacheControl).code(304).send();
        return true;
    }
    const acceptEnc = String(req.headers['accept-encoding'] || '');
    let body = asset.raw;
    reply
        .header('Content-Type', contentType)
        .header('Cache-Control', cacheControl)
        .header('ETag', asset.etag)
        .header('Vary', 'Accept-Encoding');
    if (asset.br && /\bbr\b/i.test(acceptEnc)) {
        body = asset.br;
        reply.header('Content-Encoding', 'br');
    }
    else if (asset.gzip && /\bgzip\b/i.test(acceptEnc)) {
        body = asset.gzip;
        reply.header('Content-Encoding', 'gzip');
    }
    reply.code(200).send(req.method === 'HEAD' ? '' : body);
    return true;
}
async function handleRequest(req, res) {
    const method = (req.method || 'GET').toUpperCase();
    if (method !== 'GET' && method !== 'HEAD') {
        res.writeHead(405, { 'Content-Type': 'text/plain; charset=utf-8' });
        res.end('Method Not Allowed');
        return;
    }
    let pathname = '/';
    try {
        const rawUrl = req.url || '/';
        const qIdx = rawUrl.indexOf('?');
        const rawPath = qIdx >= 0 ? rawUrl.slice(0, qIdx) : rawUrl;
        pathname = decodeURIComponent(rawPath);
    }
    catch {
        res.writeHead(400, { 'Content-Type': 'text/plain; charset=utf-8' });
        res.end('Bad Request');
        return;
    }
    requestsServedCount += 1;
    if (pathname === '/web-config.json') {
        sendJson(res, 200, {
            ok: true,
            service: 'letras-utility-web',
            apiPort: env.port,
            webPort: env.web.port,
        });
        return;
    }
    if (pathname === '/web-health') {
        sendJson(res, 200, {
            ok: true,
            service: 'letras-utility-web',
            port: env.web.port,
            apiPort: env.port,
        });
        return;
    }
    const distRoot = path.resolve(env.web.distDir);
    const rel = pathname.replace(/^\/+/, '');
    const candidate = rel ? path.resolve(distRoot, rel) : path.join(distRoot, 'index.html');
    if (candidate !== distRoot && !candidate.startsWith(distRoot + path.sep)) {
        res.writeHead(403, { 'Content-Type': 'text/plain; charset=utf-8' });
        res.end('Forbidden');
        return;
    }
    try {
        const st = await fsp.stat(candidate).catch(() => null);
        if (st && st.isFile()) {
            const fileName = path.basename(candidate);
            const isIndex = fileName.toLowerCase() === 'index.html';
            const isHashed = /-(?:[A-Za-z0-9_-]{8})\.(?:js|css)$/i.test(fileName);
            const cache = isIndex
                ? 'no-cache, no-store, must-revalidate'
                : isHashed
                    ? 'public, max-age=31536000, immutable'
                    : 'public, max-age=300';
            await sendFile(req, res, candidate, cache);
            return;
        }
        const ext = path.extname(pathname).toLowerCase();
        if (ext && ASSET_EXTS.has(ext)) {
            res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' });
            res.end('Not Found');
            return;
        }
        const indexPath = path.join(distRoot, 'index.html');
        await sendFile(req, res, indexPath, 'no-cache, no-store, must-revalidate');
    }
    catch (err) {
        res.writeHead(500, { 'Content-Type': 'text/plain; charset=utf-8' });
        res.end(err instanceof Error ? err.message : 'Internal Server Error');
    }
}
export async function startWebServer() {
    if (httpServer && httpServer.listening) {
        return { ok: true };
    }
    if (!isWebDistReady()) {
        lastErrorMsg = `Build Web nao encontrado em: ${env.web.distDir}`;
        return { ok: false, error: lastErrorMsg };
    }
    const server = http.createServer((req, res) => {
        void handleRequest(req, res);
    });
    return new Promise((resolve) => {
        const onError = (err) => {
            server.removeListener('listening', onListening);
            lastErrorMsg = err.message;
            httpServer = null;
            startedAtIso = null;
            resolve({ ok: false, error: err.message });
        };
        const onListening = () => {
            server.removeListener('error', onError);
            httpServer = server;
            startedAtIso = new Date().toISOString();
            lastErrorMsg = '';
            server.on('error', (runtimeErr) => {
                lastErrorMsg = runtimeErr.message;
            });
            resolve({ ok: true });
        };
        server.once('error', onError);
        server.once('listening', onListening);
        server.listen(env.web.port, env.host);
    });
}
export async function stopWebServer() {
    const srv = httpServer;
    httpServer = null;
    startedAtIso = null;
    if (!srv)
        return;
    await new Promise((resolve) => {
        if (typeof srv.closeAllConnections === 'function') {
            srv.closeAllConnections();
        }
        srv.close(() => resolve());
    });
}
