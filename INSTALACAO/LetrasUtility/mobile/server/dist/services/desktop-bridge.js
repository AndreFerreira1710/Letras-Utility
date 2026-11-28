import { env } from '../config/env.js';
import { INTERNAL_SECRET } from './crypto.js';
import { broadcastRealtimeEvent, getRealtimeClientCount } from './realtime-hub.js';
const OFFLINE_STATE = {
    online: false,
    programId: 0,
    programTitle: '',
    previewId: 0,
    previewTitle: '',
    transitionStyle: 'Fade',
    ftb: false,
    ftbGlobal: false,
    recording: false,
    streaming: false,
    ov1: false,
    ov2: false,
    ov3: false,
    ov4: false,
    pinConfigured: false,
    telaoVisivel: false,
    programOwner: 'none',
    hino: {
        ativo: false,
        id: 0,
        titulo: '',
        slideIdx: 0,
        slideTotal: 0,
        blackout: false,
        soFundo: false,
        slideKind: '',
        slideLabel: '',
        slideText: '',
        nextKind: '',
        nextLabel: '',
        nextText: '',
    },
    inputs: [],
};
const recentLogs = [];
let totalDispatched = 0;
let totalFailed = 0;
function pushLog(entry) {
    totalDispatched += 1;
    if (!entry.ok)
        totalFailed += 1;
    recentLogs.unshift(entry);
    if (recentLogs.length > 60) {
        recentLogs.length = 60;
    }
}
export function getBridgeTelemetry() {
    return {
        totalDispatched,
        totalFailed,
        recentLogs: [...recentLogs],
    };
}
export async function fetchDesktopState() {
    try {
        const res = await fetch(`${env.desktopBridge.baseUrl}/api/state`, {
            headers: {
                'X-Letras-Local-Bridge': '1',
                'X-Internal-Secret': INTERNAL_SECRET,
            },
            signal: AbortSignal.timeout(1500),
        });
        if (!res.ok) {
            return { ...OFFLINE_STATE, error: `HTTP ${res.status}` };
        }
        const raw = (await res.json());
        return {
            ...OFFLINE_STATE,
            ...raw,
            online: true,
            hino: {
                ...OFFLINE_STATE.hino,
                ...(raw.hino || {}),
            },
            inputs: Array.isArray(raw.inputs) ? raw.inputs : [],
        };
    }
    catch (err) {
        return {
            ...OFFLINE_STATE,
            error: err instanceof Error ? err.message : 'Desktop offline',
        };
    }
}
/**
 * Envia comando ao LetrasUtility.exe (Indy 9 TIdHTTPServer na porta 8088).
 * IMPORTANTE: envia body='1' com Content-Length='1' e Content-Type='text/plain'
 * para evitar o bloqueio do Indy 9 (ReadStream(-1, True)) em POST sem Content-Length,
 * e usa encodeURIComponent (%20 em vez de '+') para preservar acentos e espacos.
 */
export async function dispatchDesktopAction(act, param = '', pinOverride) {
    const t0 = Date.now();
    const pin = pinOverride ?? env.desktopBridge.pin;
    const query = `act=${encodeURIComponent(act)}&param=${encodeURIComponent(param)}&bridge=1`;
    const url = `${env.desktopBridge.baseUrl}/api/action?${query}`;
    try {
        const res = await fetch(url, {
            method: 'POST',
            headers: {
                'Content-Type': 'text/plain',
                'Content-Length': '1',
                'X-Letras-Local-Bridge': '1',
                'X-Internal-Secret': INTERNAL_SECRET,
                ...(pin ? { 'X-Vmix-Pin': pin } : {}),
            },
            body: '1',
            signal: AbortSignal.timeout(4000),
        });
        const text = await res.text();
        let data = {};
        try {
            data = JSON.parse(text);
        }
        catch {
            data = { ok: false, error: text || `Desktop HTTP ${res.status}` };
        }
        const latencyMs = Date.now() - t0;
        if (!res.ok || !data.ok) {
            const errMsg = data.error || `Desktop HTTP ${res.status}`;
            pushLog({ timestamp: new Date().toISOString(), act, param, ok: false, latencyMs, error: errMsg });
            return { ok: false, error: errMsg };
        }
        pushLog({ timestamp: new Date().toISOString(), act, param, ok: true, latencyMs });
        setTimeout(async () => {
            const state = await fetchDesktopState();
            lastBroadcastSig = stateSignature(state);
            broadcastRealtimeEvent('desktop_state', state);
        }, 180);
        return { ok: true };
    }
    catch (err) {
        const latencyMs = Date.now() - t0;
        const errMsg = err instanceof Error
            ? `LetrasUtility.exe offline ou inacessivel na porta 8088 (${err.message})`
            : 'LetrasUtility.exe offline';
        pushLog({ timestamp: new Date().toISOString(), act, param, ok: false, latencyMs, error: errMsg });
        return { ok: false, error: errMsg };
    }
}
export function notifyDesktopRefresh(target = '') {
    dispatchDesktopAction('db_refresh', target).catch(() => { });
}
let pollerTimer = null;
let pollerActive = false;
let lastBroadcastSig = '';
function stateSignature(state) {
    const { masterPeakL: _pL, masterPeakR: _pR, streamFps: _fps, streamKbps: _kbps, ...structural } = state;
    return JSON.stringify(structural);
}
async function runPollTick() {
    if (!pollerActive)
        return;
    try {
        if (getRealtimeClientCount() > 0) {
            const state = await fetchDesktopState();
            const sig = stateSignature(state);
            if (sig !== lastBroadcastSig) {
                lastBroadcastSig = sig;
                broadcastRealtimeEvent('desktop_state', state);
            }
        }
    }
    finally {
        if (pollerActive) {
            pollerTimer = setTimeout(() => {
                void runPollTick();
            }, 750);
        }
    }
}
export function startDesktopStatePoller() {
    if (pollerActive)
        return;
    pollerActive = true;
    pollerTimer = setTimeout(() => {
        void runPollTick();
    }, 750);
}
export function stopDesktopStatePoller() {
    pollerActive = false;
    if (pollerTimer) {
        clearTimeout(pollerTimer);
        pollerTimer = null;
    }
}
