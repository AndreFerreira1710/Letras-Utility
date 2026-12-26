import { fbQuery, fbQueryOne } from '../db/firebird.js';
import { colunaExiste } from '../db/schema.js';
import { requireAuth } from '../services/auth-middleware.js';
import { parsePositiveInt } from '../utils/parse.js';
function lerJson(texto) {
    try {
        const v = JSON.parse(texto || '[]');
        return Array.isArray(v) ? v : [];
    }
    catch {
        return [];
    }
}
export async function registerDocumentosRoutes(app) {
    app.get('/api/documentos/diaconos', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        if (!(await colunaExiste('DOC_DIACONOS_ESCALA', 'LINHAS_JSON')))
            return { ok: true, items: [] };
        const rows = await fbQuery('SELECT ID_ESCALA, TITULO, MES_REF, ANO_REF FROM DOC_DIACONOS_ESCALA');
        const MESES = ['JAN', 'FEV', 'MAR', 'ABR', 'MAI', 'JUN', 'JUL', 'AGO', 'SET', 'OUT', 'NOV', 'DEZ'];
        const items = rows
            .map((r) => ({
            id: Number(r.ID_ESCALA),
            titulo: (r.TITULO || '').trim(),
            mes: (r.MES_REF || '').trim(),
            ano: Number(r.ANO_REF || 0),
        }))
            .map((r) => ({ ...r, posicao: r.ano * 12 + MESES.indexOf(r.mes.toUpperCase().slice(0, 3)) }))
            .sort((a, b) => b.posicao - a.posicao || b.id - a.id)
            .map(({ posicao: _posicao, ...r }) => r);
        return { ok: true, items };
    });
    app.get('/api/documentos/diaconos/:id', async (req, reply) => {
        const user = await requireAuth(req, reply);
        if (!user)
            return;
        const id = parsePositiveInt(req.params.id);
        if (!id) {
            return reply.code(400).send({ ok: false, error: 'ID invalido.' });
        }
        const r = await fbQueryOne('SELECT TITULO, MES_REF, ANO_REF, DIACONOS_JSON, LINHAS_JSON FROM DOC_DIACONOS_ESCALA WHERE ID_ESCALA = ?', [id]);
        if (!r) {
            return reply.code(404).send({ ok: false, error: 'Escala nao encontrada.' });
        }
        const linhas = lerJson(r.LINHAS_JSON);
        return {
            ok: true,
            escala: {
                id,
                titulo: (r.TITULO || '').trim(),
                mes: (r.MES_REF || '').trim(),
                ano: Number(r.ANO_REF || 0),
                diaconos: lerJson(r.DIACONOS_JSON).map(String),
                linhas: linhas.map((l) => ({
                    separador: Boolean(l.sep),
                    data: String(l.data || ''),
                    culto: String(l.culto || ''),
                    valores: (l.vals || []).map((v) => String(v ?? '')),
                })),
            },
        };
    });
}
