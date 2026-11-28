import fs from 'node:fs';
import fsp from 'node:fs/promises';
import path from 'node:path';
import { env } from '../config/env.js';
import { fbExecute, fbNextId, fbQuery, fbQueryOne } from '../db/firebird.js';
import { requireAuth } from '../services/auth-middleware.js';
import { gravarLogSistema } from '../services/audit.js';
import { dispatchDesktopAction, fetchDesktopState, notifyDesktopRefresh, } from '../services/desktop-bridge.js';
import { broadcastRealtimeEvent } from '../services/realtime-hub.js';
import { parseFloatClamped, parseIntClamped, parsePositiveInt } from '../utils/parse.js';
const IMG_EXTS = new Set(['.jpg', '.jpeg', '.png', '.bmp', '.webp', '.gif']);
const AUDIO_EXTS = new Set(['.mp3', '.wav', '.aac', '.ogg', '.flac', '.m4a']);
const MEDIA_EXTS = new Set([
    '.jpg',
    '.jpeg',
    '.png',
    '.bmp',
    '.webp',
    '.gif',
    '.mp4',
    '.mkv',
    '.mov',
    '.avi',
    '.wmv',
    '.webm',
    '.m4v',
    '.mp3',
    '.wav',
    '.aac',
    '.ogg',
    '.flac',
    '.m4a',
]);
const MIME_BY_EXT = {
    '.jpg': 'image/jpeg',
    '.jpeg': 'image/jpeg',
    '.png': 'image/png',
    '.bmp': 'image/bmp',
    '.webp': 'image/webp',
    '.gif': 'image/gif',
};
function sanitizeBaseName(name) {
    const clean = path
        .basename(name)
        .replace(/[^a-zA-Z0-9._\-\s]/g, '_')
        .replace(/\s+/g, '_');
    return clean || `midia_${Date.now()}.jpg`;
}
function escapeXml(s) {
    return (s || '')
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&#39;');
}
async function cleanupOldMobileUploads() {
    try {
        if (!fs.existsSync(env.paths.uploadsDir))
            return;
        const entries = await fsp.readdir(env.paths.uploadsDir, { withFileTypes: true });
        const cutoff = Date.now() - 30 * 24 * 60 * 60 * 1000;
        const rows = await fbQuery('SELECT CAMINHO_ARQUIVO FROM MATERIAS');
        const inUse = new Set(rows.map((r) => path.resolve((r.CAMINHO_ARQUIVO || '').trim()).toLowerCase()));
        for (const ent of entries) {
            if (!ent.isFile())
                continue;
            const fp = path.join(env.paths.uploadsDir, ent.name);
            if (inUse.has(path.resolve(fp).toLowerCase()))
                continue;
            const st = await fsp.stat(fp);
            if (st.mtimeMs < cutoff) {
                await fsp.unlink(fp).catch(() => { });
            }
        }
    }
    catch {
        // non-fatal retention cleanup
    }
}
export async function registerVmixRoutes(app) {
    void cleanupOldMobileUploads();
    app.get('/api/vmix/state', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const state = await fetchDesktopState();
        return { ok: true, state };
    });
    app.get('/api/vmix/monitor.svg', async (_req, reply) => {
        const st = await fetchDesktopState();
        const pgmTitle = escapeXml(st.hino?.ativo ? st.hino.titulo : st.programTitle || 'PROGRAM (STANDBY)');
        const prvTitle = escapeXml(st.previewTitle || 'PREVIEW');
        const slideTxt = escapeXml(st.ftb || st.ftbGlobal
            ? '[FADE TO BLACK ATIVO]'
            : st.hino?.blackout
                ? '[BLACKOUT ATIVO]'
                : st.hino?.slideText || st.programTitle || 'Sem sinal ativo no Telão');
        const lines = slideTxt.split(/\r?\n/).slice(0, 5);
        const vuL = Math.max(4, Math.min(100, Math.round((st.masterPeakL || 0) * 100)));
        const vuR = Math.max(4, Math.min(100, Math.round((st.masterPeakR || 0) * 100)));
        const statusBadge = st.recording || st.streaming ? 'REC / LIVE NO AR' : st.telaoVisivel ? 'TELÃO NO AR' : 'STANDBY';
        const statusColor = st.recording || st.streaming || st.telaoVisivel ? '#ef4444' : '#475569';
        const tspans = lines
            .map((line, i) => `<tspan x="320" dy="${i === 0 ? 0 : 28}">${line}</tspan>`)
            .join('');
        const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 360" width="640" height="360">
      <defs>
        <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
          <stop offset="0%" stop-color="#070d19"/>
          <stop offset="100%" stop-color="#0f172a"/>
        </linearGradient>
      </defs>
      <rect width="640" height="360" fill="url(#bg)" rx="12"/>
      <rect x="12" y="12" width="616" height="36" rx="8" fill="#111c33" stroke="#1e293b"/>
      <circle cx="30" cy="30" r="6" fill="${statusColor}"/>
      <text x="44" y="35" fill="#f8fafc" font-family="Segoe UI, sans-serif" font-size="13" font-weight="700">${statusBadge} · ${pgmTitle}</text>
      <text x="614" y="35" text-anchor="end" fill="#38bdf8" font-family="Consolas, monospace" font-size="12">PRV: ${prvTitle}</text>
      <rect x="12" y="58" width="580" height="246" rx="10" fill="#050914" stroke="${statusColor}" stroke-width="2"/>
      <text x="320" y="145" text-anchor="middle" fill="#ffffff" font-family="Segoe UI, sans-serif" font-size="20" font-weight="700">${tspans}</text>
      <rect x="600" y="58" width="12" height="246" rx="4" fill="#0f172a"/>
      <rect x="600" y="${304 - Math.round(vuL * 2.46)}" width="12" height="${Math.round(vuL * 2.46)}" rx="4" fill="#22c55e"/>
      <rect x="616" y="58" width="12" height="246" rx="4" fill="#0f172a"/>
      <rect x="616" y="${304 - Math.round(vuR * 2.46)}" width="12" height="${Math.round(vuR * 2.46)}" rx="4" fill="#22c55e"/>
      <rect x="12" y="314" width="616" height="34" rx="8" fill="#0b1324"/>
      <text x="24" y="335" fill="#94a3b8" font-family="Consolas, monospace" font-size="12">OVL1:${st.ov1 ? 'ON' : 'OFF'}  OVL2:${st.ov2 ? 'ON' : 'OFF'}  OVL3(GC):${st.ov3 ? 'ON' : 'OFF'}  OVL4:${st.ov4 ? 'ON' : 'OFF'}  TRANS:${escapeXml(st.transitionStyle || 'Fade')}</text>
    </svg>`;
        return reply
            .header('Content-Type', 'image/svg+xml; charset=utf-8')
            .header('Cache-Control', 'no-store')
            .send(svg);
    });
    app.get('/api/vmix/audio', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const st = await fetchDesktopState();
        const defaultBuses = [
            { busIdx: 0, code: 'MASTER', nome: 'Master Out', gainDb: 0, muted: Boolean(st.masterAudioMuted), peakL: st.masterPeakL || 0, peakR: st.masterPeakR || 0 },
            { busIdx: 1, code: 'A', nome: 'Bus A (Stream)', gainDb: 0, muted: false, peakL: (st.masterPeakL || 0) * 0.85, peakR: (st.masterPeakR || 0) * 0.85 },
            { busIdx: 2, code: 'B', nome: 'Bus B (Palco)', gainDb: 0, muted: false, peakL: 0, peakR: 0 },
            { busIdx: 3, code: 'C', nome: 'Bus C (Gravação)', gainDb: 0, muted: false, peakL: 0, peakR: 0 },
            { busIdx: 4, code: 'D', nome: 'Bus D (Aux)', gainDb: 0, muted: false, peakL: 0, peakR: 0 },
        ];
        try {
            const rows = await fbQuery('SELECT BUS_ID, NOME, GAIN_DB, MUTED FROM AUDIO_MIXER_BUSES ORDER BY BUS_ID');
            for (const r of rows) {
                const idx = Number(r.BUS_ID);
                const target = defaultBuses.find((b) => b.busIdx === idx);
                if (target) {
                    if (r.NOME)
                        target.nome = r.NOME.trim();
                    target.gainDb = Number(r.GAIN_DB || 0);
                    target.muted = idx === 0 && st.online ? Boolean(st.masterAudioMuted) : (r.MUTED || 'N').trim().toUpperCase() === 'S';
                }
            }
        }
        catch {
            // table may use defaults if empty
        }
        return { ok: true, buses: defaultBuses };
    });
    app.post('/api/vmix/audio/bus', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const body = (req.body || {});
        const busIdx = parseIntClamped(body.busIdx, 0, 0, 4);
        if (body.gainDb !== undefined) {
            const gainDb = parseFloatClamped(body.gainDb, 0, -48, 12);
            try {
                await fbExecute('UPDATE AUDIO_MIXER_BUSES SET GAIN_DB = ? WHERE BUS_ID = ?', [gainDb, busIdx]);
            }
            catch {
                // ignore if row absent
            }
            await dispatchDesktopAction('audio_bus_gain', `${busIdx}|${gainDb.toFixed(1)}`, body.pin);
        }
        if (body.muted !== undefined) {
            const paramMute = body.muted === 'toggle' ? 'TOGGLE' : body.muted ? '1' : '0';
            if (body.muted !== 'toggle') {
                try {
                    await fbExecute('UPDATE AUDIO_MIXER_BUSES SET MUTED = ? WHERE BUS_ID = ?', [body.muted ? 'S' : 'N', busIdx]);
                }
                catch {
                    // ignore
                }
            }
            await dispatchDesktopAction('audio_bus_mute', `${busIdx}|${paramMute}`, body.pin);
        }
        return { ok: true, busIdx };
    });
    app.post('/api/vmix/ptz/preset', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const body = (req.body || {});
        const camId = parseIntClamped(body.cameraId, 1, 1, 999);
        const slot = parseIntClamped(body.slot, 1, 1, 16);
        const isSave = body.mode === 'save';
        if (isSave) {
            const nome = (body.nome || `Preset ${slot}`).trim().slice(0, 80);
            const existing = await fbQueryOne('SELECT FIRST 1 ID_PRESET FROM PTZ_PRESETS WHERE ID_CAMERA = ? AND SLOT_NUMERO = ?', [camId, slot]);
            if (existing?.ID_PRESET) {
                await fbExecute('UPDATE PTZ_PRESETS SET NOME = ? WHERE ID_PRESET = ?', [nome, existing.ID_PRESET]);
            }
            else {
                const nextId = await fbNextId('GEN_PTZ_PRESETS_ID');
                await fbExecute('INSERT INTO PTZ_PRESETS (ID_PRESET, ID_CAMERA, SLOT_NUMERO, NOME) VALUES (?, ?, ?, ?)', [nextId, camId, slot, nome]);
            }
        }
        const cmd = isSave ? 'PRESET_SAVE' : 'PRESET_RECALL';
        const res = await dispatchDesktopAction('ptz_cmd', `${camId}|${cmd}|${slot}`, body.pin);
        return { ok: true, desktopOk: res.ok, cameraId: camId, slot, mode: isSave ? 'save' : 'recall' };
    });
    app.get('/api/vmix/materias', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const rows = await fbQuery(`SELECT ID_MATERIA, TITULO, TIPO, FONTE_SUBTIPO, CAMINHO_ARQUIVO, ORDEM,
              DURACAO_SEG, AUDIO_ATIVO, LOOP_ATIVO, OVERLAY_CANAL
       FROM MATERIAS
       ORDER BY ORDEM, ID_MATERIA`);
        return {
            ok: true,
            items: rows.map((m) => {
                const caminho = (m.CAMINHO_ARQUIVO || '').trim();
                const ext = path.extname(caminho).toLowerCase();
                const arquivoExiste = Boolean(caminho) && fs.existsSync(caminho);
                return {
                    id: Number(m.ID_MATERIA),
                    titulo: (m.TITULO || '').trim(),
                    tipo: (m.TIPO || '').trim().toUpperCase(),
                    subtipo: (m.FONTE_SUBTIPO || m.TIPO || '').trim().toUpperCase(),
                    caminhoArquivo: caminho,
                    ordem: Number(m.ORDEM || 0),
                    duracaoSeg: Number(m.DURACAO_SEG || 0),
                    audioAtivo: (m.AUDIO_ATIVO || 'S').trim().toUpperCase() === 'S',
                    loopAtivo: (m.LOOP_ATIVO || 'N').trim().toUpperCase() === 'S',
                    overlayCanal: Number(m.OVERLAY_CANAL || 0),
                    arquivoExiste,
                    temThumb: arquivoExiste && IMG_EXTS.has(ext),
                };
            }),
        };
    });
    app.get('/api/vmix/materias/:id/thumb', async (req, reply) => {
        const id = parsePositiveInt(req.params.id);
        if (!id) {
            return reply.code(400).send({ ok: false, error: 'ID invalido.' });
        }
        const row = await fbQueryOne('SELECT CAMINHO_ARQUIVO FROM MATERIAS WHERE ID_MATERIA = ?', [id]);
        const caminho = (row?.CAMINHO_ARQUIVO || '').trim();
        const ext = path.extname(caminho).toLowerCase();
        if (!caminho || !IMG_EXTS.has(ext) || !fs.existsSync(caminho)) {
            return reply.code(404).send({ ok: false, error: 'Miniatura indisponivel.' });
        }
        const st = await fsp.stat(caminho);
        const etag = `W/"${st.size}-${Math.trunc(st.mtimeMs)}"`;
        if (req.headers['if-none-match'] === etag) {
            return reply.header('ETag', etag).code(304).send();
        }
        const buf = await fsp.readFile(caminho);
        return reply
            .header('Content-Type', MIME_BY_EXT[ext] || 'application/octet-stream')
            .header('Cache-Control', 'public, max-age=300')
            .header('ETag', etag)
            .send(buf);
    });
    app.get('/api/vmix/templates-gt', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const rows = await fbQuery(`SELECT ID_TEMPLATE, NOME, CATEGORIA, ANIMACAO
       FROM TITULOS_TEMPLATES
       WHERE COALESCE(ATIVO, 'S') = 'S'
       ORDER BY ID_TEMPLATE`);
        return {
            ok: true,
            items: rows.map((t) => ({
                id: Number(t.ID_TEMPLATE),
                nome: (t.NOME || '').trim(),
                categoria: (t.CATEGORIA || '').trim(),
                animacao: (t.ANIMACAO || '').trim(),
            })),
        };
    });
    app.get('/api/vmix/ptz', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const cameras = await fbQuery('SELECT ID_CAMERA, NOME, PROTOCOLO, HOST_IP, PORTA, ATIVO FROM PTZ_CAMERAS ORDER BY ID_CAMERA');
        const presets = await fbQuery('SELECT ID_PRESET, ID_CAMERA, SLOT_NUMERO, NOME FROM PTZ_PRESETS ORDER BY SLOT_NUMERO');
        return {
            ok: true,
            cameras: cameras.map((c) => ({
                id: Number(c.ID_CAMERA),
                nome: (c.NOME || '').trim(),
                protocolo: (c.PROTOCOLO || '').trim(),
                hostIp: (c.HOST_IP || '').trim(),
                porta: Number(c.PORTA || 52381),
                ativo: (c.ATIVO || '').trim().toUpperCase() === 'S',
            })),
            presets: presets.map((p) => ({
                id: Number(p.ID_PRESET),
                cameraId: Number(p.ID_CAMERA),
                slot: Number(p.SLOT_NUMERO),
                nome: (p.NOME || '').trim(),
            })),
        };
    });
    app.post('/api/vmix/action', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const body = (req.body || {});
        const act = (body.act || '').trim().toLowerCase();
        const allowed = new Set([
            'vmix_abrir',
            'select_preview',
            'materia_projetar',
            'materia_cut',
            'cut',
            'take_fade',
            'take_transition',
            'set_transition',
            'trans_slot',
            'fullscreen_toggle',
            'fullscreen',
            'ftb',
            'overlay_toggle',
            'overlay_off_all',
            'rec_toggle',
            'gt_title',
            'ptz_cmd',
            'audio_bus_gain',
            'audio_bus_mute',
            'telao_parar',
        ]);
        if (!allowed.has(act)) {
            return reply.code(400).send({ ok: false, error: `Acao vMix nao suportada: ${act}` });
        }
        const res = await dispatchDesktopAction(act, body.param || '', body.pin);
        return res.ok ? res : reply.code(502).send(res);
    });
    app.post('/api/vmix/materias/:id/projetar', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const id = parsePositiveInt(req.params.id);
        if (!id) {
            return reply.code(400).send({ ok: false, error: 'ID de materia invalido.' });
        }
        const body = (req.body || {});
        const style = (body.style || '').trim();
        const isCut = body.mode === 'cut' || style.toLowerCase() === 'cut' || style.toLowerCase() === 'corte';
        const act = isCut ? 'materia_cut' : 'materia_projetar';
        const dur = parseIntClamped(body.durationMs, 0, 0, 10000);
        const param = isCut ? String(id) : style || dur > 0 ? `${id}|${style}|${dur}` : String(id);
        const res = await dispatchDesktopAction(act, param, body.pin);
        return res.ok ? res : reply.code(502).send(res);
    });
    app.post('/api/vmix/upload', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const body = (req.body || {});
        if (!body.dataBase64 || !body.filename) {
            return reply.code(400).send({ ok: false, error: 'Arquivo (filename e dataBase64) obrigatorio.' });
        }
        const rawExt = path.extname(body.filename).toLowerCase();
        if (!rawExt || !MEDIA_EXTS.has(rawExt)) {
            return reply.code(400).send({ ok: false, error: 'Extensao de arquivo nao permitida para upload de midia.' });
        }
        const base64Clean = body.dataBase64.includes(',')
            ? body.dataBase64.split(',', 2)[1]
            : body.dataBase64;
        const buf = Buffer.from(base64Clean, 'base64');
        if (buf.length === 0) {
            return reply.code(400).send({ ok: false, error: 'Conteudo de arquivo vazio.' });
        }
        await fsp.mkdir(env.paths.uploadsDir, { recursive: true });
        const safeName = `${Date.now()}_${sanitizeBaseName(body.filename)}`;
        const fullPath = path.join(env.paths.uploadsDir, safeName);
        await fsp.writeFile(fullPath, buf);
        const ext = path.extname(safeName).toLowerCase();
        const tipo = IMG_EXTS.has(ext) ? 'IMAGEM' : AUDIO_EXTS.has(ext) ? 'AUDIO' : 'VIDEO';
        const titulo = (body.titulo || path.parse(body.filename).name || safeName).trim().slice(0, 150);
        const maxOrd = await fbQueryOne('SELECT MAX(ORDEM) AS MAX_ORD FROM MATERIAS');
        const ordem = Number(maxOrd?.MAX_ORD || 0) + 1;
        const id = await fbNextId('GEN_MATERIAS_ID');
        await fbExecute(`INSERT INTO MATERIAS (
         ID_MATERIA, TITULO, TIPO, FONTE_SUBTIPO, CAMINHO_ARQUIVO, ORDEM,
         DATA_CADASTRO, VOLUME, AUDIO_ATIVO, LOOP_ATIVO, DURACAO_SEG
       ) VALUES (?, ?, ?, ?, ?, ?, CURRENT_TIMESTAMP, 100, 'S', 'N', 0)`, [id, titulo, tipo, tipo, fullPath.slice(0, 300), ordem]);
        await gravarLogSistema(user.usuario, 'MOBILE_VMIX', 'UPLOAD_MATERIA', `${titulo} -> ${safeName}`);
        notifyDesktopRefresh('materias');
        broadcastRealtimeEvent('materias_changed', { id, titulo, tipo });
        if (body.enviarPreview) {
            await dispatchDesktopAction('vmix_abrir', '');
            setTimeout(() => {
                dispatchDesktopAction('select_preview', String(id)).catch(() => { });
            }, 300);
        }
        return { ok: true, id, titulo, tipo, caminhoArquivo: fullPath };
    });
}
