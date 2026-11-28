import fs from 'node:fs';
import { fbCheckHealth, fbQuery, fbQueryOne } from '../db/firebird.js';
import { requireAuth } from '../services/auth-middleware.js';
import { fetchDesktopState } from '../services/desktop-bridge.js';
import { getRealtimeClientCount } from '../services/realtime-hub.js';
import { parseIntClamped } from '../utils/parse.js';
import { env } from '../config/env.js';
export async function registerCockpitRoutes(app) {
    app.get('/api/cockpit', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const [fbHealth, desktop, counts, ultimoDestaque, ultimosLogs] = await Promise.all([
            fbCheckHealth(),
            fetchDesktopState(),
            fbQueryOne(`SELECT
           (SELECT COUNT(*) FROM HINOS) AS TOTAL_HINOS,
           (SELECT COUNT(DISTINCT PASTA) FROM HINOS) AS TOTAL_HINARIOS,
           (SELECT COUNT(*) FROM BIBLIA_VERSICULOS) AS TOTAL_BIBLIA,
           (SELECT COUNT(*) FROM WMB_MENSAGENS) AS TOTAL_WMB_MSG,
           (SELECT COUNT(*) FROM WMB_PARAGRAFOS) AS TOTAL_WMB_PAR,
           (SELECT COUNT(*) FROM ESTUDOS) AS TOTAL_ESTUDOS,
           (SELECT COUNT(*) FROM DESTAQUES) AS TOTAL_DESTAQUES,
           (SELECT COUNT(*) FROM SNIPPETS_CULTOS) AS TOTAL_SNIPPETS,
           (SELECT COUNT(*) FROM MATERIAS) AS TOTAL_MATERIAS,
           (SELECT COUNT(*) FROM AGENDA_CULTO WHERE COALESCE(CONCLUIDO, 'N') <> 'S') AS AGENDA_PENDENTE,
           (SELECT COUNT(*) FROM OPERADORES WHERE ATIVO = 'S') AS OPERADORES_ATIVOS
         FROM RDB$DATABASE`),
            fbQueryOne('SELECT FIRST 1 ID_DESTAQUE, TITULO, PREGADOR, DATA_CULTO FROM DESTAQUES ORDER BY ID_DESTAQUE DESC'),
            fbQuery('SELECT FIRST 5 ID_LOG, DATA_HORA, USUARIO, MODULO, ACAO FROM LOG_SISTEMA ORDER BY ID_LOG DESC'),
        ]);
        return {
            ok: true,
            timestamp: new Date().toISOString(),
            saude: {
                firebirdOnline: fbHealth.online,
                firebirdLatenciaMs: fbHealth.latencyMs,
                desktopBridgeOnline: desktop.online,
                indiceWmbFtsOk: fs.existsSync(env.paths.wmbSqlite),
                pastaHinosOk: fs.existsSync(env.paths.hinosDir),
                pastaDestaquesOk: fs.existsSync(env.paths.destaquesDir),
                clientesWsConectados: getRealtimeClientCount(),
            },
            kpis: {
                totalHinos: Number(counts?.TOTAL_HINOS || 0),
                totalHinarios: Number(counts?.TOTAL_HINARIOS || 0),
                totalVersiculosBiblia: Number(counts?.TOTAL_BIBLIA || 0),
                totalMensagensWmb: Number(counts?.TOTAL_WMB_MSG || 0),
                totalParagrafosWmb: Number(counts?.TOTAL_WMB_PAR || 0),
                totalEstudos: Number(counts?.TOTAL_ESTUDOS || 0),
                totalDestaques: Number(counts?.TOTAL_DESTAQUES || 0),
                totalSnippets: Number(counts?.TOTAL_SNIPPETS || 0),
                totalMaterias: Number(counts?.TOTAL_MATERIAS || 0),
                agendaPendente: Number(counts?.AGENDA_PENDENTE || 0),
                operadoresAtivos: Number(counts?.OPERADORES_ATIVOS || 0),
            },
            ultimoDestaque: ultimoDestaque
                ? {
                    id: Number(ultimoDestaque.ID_DESTAQUE),
                    titulo: (ultimoDestaque.TITULO || '').trim(),
                    pregador: (ultimoDestaque.PREGADOR || '').trim(),
                    dataCulto: ultimoDestaque.DATA_CULTO,
                }
                : null,
            ultimosLogs: ultimosLogs.map((l) => ({
                id: Number(l.ID_LOG),
                dataHora: l.DATA_HORA,
                usuario: (l.USUARIO || '').trim(),
                modulo: (l.MODULO || '').trim(),
                acao: (l.ACAO || '').trim(),
            })),
        };
    });
    app.get('/api/cockpit/dedicatoria', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const qs = req.query;
        const excludeId = parseIntClamped(qs.excludeId, 0, 0, 2_000_000_000);
        const rows = await fbQuery('SELECT ID_DEDICATORIA FROM DEDICATORIAS ORDER BY ID_DEDICATORIA');
        if (rows.length === 0) {
            return { ok: true, dedicatoria: null };
        }
        const candidates = rows.length > 1 && excludeId > 0
            ? rows.filter((r) => Number(r.ID_DEDICATORIA) !== excludeId)
            : rows;
        const picked = candidates[Math.floor(Math.random() * candidates.length)];
        const item = await fbQueryOne(`SELECT ID_DEDICATORIA, TIPO, TITULO, REFERENCIA,
              CAST(SUBSTRING(TEXTO FROM 1 FOR 4000) AS VARCHAR(4000)) AS TEXTO
       FROM DEDICATORIAS
       WHERE ID_DEDICATORIA = ?`, [picked.ID_DEDICATORIA]);
        return {
            ok: true,
            dedicatoria: item
                ? {
                    id: Number(item.ID_DEDICATORIA),
                    tipo: (item.TIPO || '').trim(),
                    titulo: (item.TITULO || '').trim(),
                    referencia: (item.REFERENCIA || '').trim(),
                    texto: (item.TEXTO || '').trim(),
                }
                : null,
        };
    });
}
