import fs from 'node:fs';
import fsp from 'node:fs/promises';
import path from 'node:path';
import { env } from '../config/env.js';
import { fbQuery } from '../db/firebird.js';
import { requireAuth } from '../services/auth-middleware.js';
import { dispatchDesktopAction } from '../services/desktop-bridge.js';
import { broadcastRealtimeEvent } from '../services/realtime-hub.js';
const IMG_EXTS = new Set(['.jpg', '.jpeg', '.png', '.bmp', '.webp', '.gif']);
const MIME_BY_EXT = {
    '.jpg': 'image/jpeg',
    '.jpeg': 'image/jpeg',
    '.png': 'image/png',
    '.bmp': 'image/bmp',
    '.webp': 'image/webp',
    '.gif': 'image/gif',
};
function hasValidImageMagic(buf, ext) {
    if (buf.length < 4)
        return false;
    if (ext === '.jpg' || ext === '.jpeg') {
        return buf[0] === 0xff && buf[1] === 0xd8 && buf[2] === 0xff;
    }
    if (ext === '.png') {
        return (buf.length >= 8 &&
            buf[0] === 0x89 &&
            buf[1] === 0x50 &&
            buf[2] === 0x4e &&
            buf[3] === 0x47 &&
            buf[4] === 0x0d &&
            buf[5] === 0x0a &&
            buf[6] === 0x1a &&
            buf[7] === 0x0a);
    }
    if (ext === '.gif') {
        return buf[0] === 0x47 && buf[1] === 0x49 && buf[2] === 0x46 && buf[3] === 0x38;
    }
    if (ext === '.bmp') {
        return buf[0] === 0x42 && buf[1] === 0x4d;
    }
    if (ext === '.webp') {
        return (buf.length >= 12 &&
            buf.subarray(0, 4).toString('ascii') === 'RIFF' &&
            buf.subarray(8, 12).toString('ascii') === 'WEBP');
    }
    return false;
}
function sanitizeImageName(name) {
    const clean = path
        .basename(name)
        .replace(/[^a-zA-Z0-9._\-\s]/g, '_')
        .replace(/\s+/g, '_');
    const ext = path.extname(clean).toLowerCase();
    if (!IMG_EXTS.has(ext))
        return `${clean || 'foto'}.jpg`;
    return clean;
}
async function isAllowedImagePath(full) {
    const ext = path.extname(full).toLowerCase();
    if (!full || !IMG_EXTS.has(ext) || !fs.existsSync(full))
        return false;
    const resolved = path.resolve(full).toLowerCase();
    const uploadsResolved = path.resolve(env.paths.uploadsDir).toLowerCase();
    const uploadsPrefix = uploadsResolved.endsWith(path.sep) ? uploadsResolved : uploadsResolved + path.sep;
    if (resolved.startsWith(uploadsPrefix))
        return true;
    const rows = await fbQuery('SELECT CAMINHO_ARQUIVO FROM MATERIAS WHERE UPPER(CAMINHO_ARQUIVO) = UPPER(?)', [full]);
    return rows.length > 0;
}
export async function registerImagensRoutes(app) {
    app.get('/api/imagens/galeria', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const items = [];
        const seen = new Set();
        // 1. Uploads feitos pelo celular
        if (fs.existsSync(env.paths.uploadsDir)) {
            const entries = await fsp.readdir(env.paths.uploadsDir, { withFileTypes: true });
            const filesWithStat = [];
            for (const ent of entries) {
                if (!ent.isFile())
                    continue;
                const ext = path.extname(ent.name).toLowerCase();
                if (!IMG_EXTS.has(ext))
                    continue;
                const full = path.join(env.paths.uploadsDir, ent.name);
                try {
                    const st = await fsp.stat(full);
                    filesWithStat.push({ name: ent.name, full, mtime: st.mtimeMs, size: st.size });
                }
                catch {
                    // ignore
                }
            }
            filesWithStat.sort((a, b) => b.mtime - a.mtime);
            for (const f of filesWithStat.slice(0, 60)) {
                seen.add(f.full.toLowerCase());
                items.push({ nome: f.name, caminho: f.full, origem: 'upload', tamanhoBytes: f.size });
            }
        }
        // 2. Imagens cadastradas em MATERIAS no Firebird
        const rows = await fbQuery(`SELECT TITULO, CAMINHO_ARQUIVO FROM MATERIAS WHERE UPPER(TIPO) = 'IMAGEM' ORDER BY ID_MATERIA DESC`);
        for (const r of rows) {
            const full = (r.CAMINHO_ARQUIVO || '').trim();
            const ext = path.extname(full).toLowerCase();
            if (!full || !IMG_EXTS.has(ext) || !fs.existsSync(full))
                continue;
            if (seen.has(full.toLowerCase()))
                continue;
            seen.add(full.toLowerCase());
            const st = await fsp.stat(full).catch(() => null);
            items.push({
                nome: (r.TITULO || path.basename(full)).trim(),
                caminho: full,
                origem: 'materia',
                tamanhoBytes: st?.size || 0,
            });
        }
        return { ok: true, items };
    });
    app.get('/api/imagens/arquivo', async (req, reply) => {
        const qs = req.query;
        const full = (qs.path || '').trim();
        const ext = path.extname(full).toLowerCase();
        if (!full || !IMG_EXTS.has(ext) || !fs.existsSync(full)) {
            return reply.code(404).send({ ok: false, error: 'Imagem nao encontrada.' });
        }
        if (!(await isAllowedImagePath(full))) {
            return reply.code(403).send({ ok: false, error: 'Caminho de imagem nao autorizado.' });
        }
        const st = await fsp.stat(full);
        const etag = `W/"${st.size}-${Math.trunc(st.mtimeMs)}"`;
        if (req.headers['if-none-match'] === etag) {
            return reply.header('ETag', etag).code(304).send();
        }
        const buf = await fsp.readFile(full);
        return reply
            .header('Content-Type', MIME_BY_EXT[ext] || 'image/jpeg')
            .header('Cache-Control', 'public, max-age=300')
            .header('ETag', etag)
            .send(buf);
    });
    app.post('/api/imagens/upload', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const body = (req.body || {});
        if (!body.dataBase64 || !body.filename) {
            return reply.code(400).send({ ok: false, error: 'Informe filename e dataBase64.' });
        }
        const rawExt = path.extname(body.filename).toLowerCase();
        if (!rawExt || !IMG_EXTS.has(rawExt)) {
            return reply.code(400).send({ ok: false, error: 'Extensao de imagem nao suportada.' });
        }
        const base64Clean = body.dataBase64.includes(',')
            ? body.dataBase64.split(',', 2)[1]
            : body.dataBase64;
        const buf = Buffer.from(base64Clean, 'base64');
        if (buf.length === 0) {
            return reply.code(400).send({ ok: false, error: 'Imagem vazia.' });
        }
        if (!hasValidImageMagic(buf, rawExt)) {
            return reply.code(400).send({ ok: false, error: 'Conteudo do arquivo nao corresponde a uma imagem valida.' });
        }
        await fsp.mkdir(env.paths.uploadsDir, { recursive: true });
        const safeName = `${Date.now()}_${sanitizeImageName(body.filename)}`;
        const fullPath = path.join(env.paths.uploadsDir, safeName);
        await fsp.writeFile(fullPath, buf);
        broadcastRealtimeEvent('imagens_changed', { caminho: fullPath, nome: safeName });
        let projResult;
        if (body.projetarAgora) {
            projResult = await dispatchDesktopAction('img_projetar', fullPath);
        }
        else {
            projResult = await dispatchDesktopAction('img_selecionar', fullPath);
        }
        return { ok: true, nome: safeName, caminho: fullPath, projecao: projResult };
    });
    app.post('/api/imagens/selecionar', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const body = (req.body || {});
        const caminho = (body.caminho || '').trim();
        if (!caminho || !fs.existsSync(caminho)) {
            return reply.code(400).send({ ok: false, error: 'Imagem nao encontrada no disco do PC.' });
        }
        if (!(await isAllowedImagePath(caminho))) {
            return reply.code(403).send({ ok: false, error: 'Caminho de imagem nao autorizado.' });
        }
        const res = await dispatchDesktopAction('img_selecionar', caminho);
        return res.ok ? res : reply.code(502).send(res);
    });
    app.post('/api/imagens/projetar', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const body = (req.body || {});
        const caminho = (body.caminho || '').trim();
        if (caminho && !fs.existsSync(caminho)) {
            return reply.code(400).send({ ok: false, error: 'Imagem nao encontrada no disco do PC.' });
        }
        if (caminho && !(await isAllowedImagePath(caminho))) {
            return reply.code(403).send({ ok: false, error: 'Caminho de imagem nao autorizado.' });
        }
        const res = await dispatchDesktopAction('img_projetar', caminho);
        return res.ok ? res : reply.code(502).send(res);
    });
    app.post('/api/imagens/controle', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const body = (req.body || {});
        const cmd = (body.cmd || '').toLowerCase().trim();
        let res;
        switch (cmd) {
            case 'laser': {
                const flag = body.ativo ? '1' : '0';
                const x = Number(body.x ?? 0.5).toFixed(4);
                const y = Number(body.y ?? 0.5).toFixed(4);
                res = await dispatchDesktopAction('img_laser', `${flag}|${x}|${y}`);
                break;
            }
            case 'zoom_pan': {
                const z = Number(body.zoom ?? 1).toFixed(3);
                const x = Number(body.x ?? 0.5).toFixed(4);
                const y = Number(body.y ?? 0.5).toFixed(4);
                res = await dispatchDesktopAction('img_zoom_pan', `${z}|${x}|${y}`);
                break;
            }
            case 'legenda':
                res = await dispatchDesktopAction('img_legenda', (body.texto || '').trim());
                break;
            case 'blur':
                res = await dispatchDesktopAction('img_blur', '');
                break;
            case 'girar':
                res = await dispatchDesktopAction('img_girar', '');
                break;
            case 'reset_zoom':
                res = await dispatchDesktopAction('img_reset_zoom', '');
                break;
            case 'parar':
                res = await dispatchDesktopAction('img_parar', '');
                break;
            default:
                return reply.code(400).send({ ok: false, error: `Comando de imagem invalido: ${cmd}` });
        }
        return res.ok ? res : reply.code(502).send(res);
    });
}
