import { fbExecute, fbQuery, fbTransaction } from '../db/firebird.js';
import { colunaExiste } from '../db/schema.js';
import { loadHinoDeck } from './hino-pptx.js';
const ORDEM = 'CAST(SUBSTRING(SELECIONADO FROM 2) AS INTEGER)';
const MARCADOS = "COALESCE(SELECIONADO, '') <> ''";
export async function medleyDisponivel() {
    return colunaExiste('HINOS', 'SELECIONADO');
}
/** Do primeiro hino entra tudo; dos outros, so a letra; um unico slide vazio fecha a sequencia. */
export function montarMedley(hinos) {
    const comSlides = hinos.filter((h) => h.slides.length > 0);
    const lista = comSlides.flatMap((h, hinoIdx) => h.slides
        .filter((s) => s.kind !== 'blank' && (s.kind !== 'capa' || hinoIdx === 0))
        .map((s) => ({ ...s, hinoId: h.id, hinoIdx, slideIdx: s.idx })));
    const ultimo = comSlides.at(-1);
    const vazio = ultimo?.slides.filter((s) => s.kind === 'blank').at(-1);
    if (ultimo && vazio)
        lista.push({ ...vazio, hinoId: ultimo.id, hinoIdx: comSlides.length - 1, slideIdx: vazio.idx });
    return lista.map((s, idx) => ({ ...s, idx }));
}
export async function lerMedley() {
    if (!(await medleyDisponivel()))
        return { hinos: [], slides: [] };
    const rows = await fbQuery(`SELECT ID_HINO, NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO
     FROM HINOS WHERE ${MARCADOS} ORDER BY ${ORDEM}, ID_HINO`);
    const hinos = rows.map((r) => ({
        id: Number(r.ID_HINO),
        numero: (r.NUMERO || '').trim(),
        titulo: (r.TITULO || '').trim(),
        autor: (r.AUTOR || '').trim(),
        pasta: (r.PASTA || '').trim(),
    }));
    const decks = await Promise.all(hinos.map((h, i) => loadHinoDeck({
        ...h,
        caminhoArquivo: (rows[i].CAMINHO_ARQUIVO || '').trim(),
        letra: (rows[i].LETRA_TEXTO || '').trim(),
    })));
    return { hinos, slides: montarMedley(hinos.map((h, i) => ({ id: h.id, slides: decks[i].slides }))) };
}
export async function marcarNoMedley(id) {
    await fbTransaction(async (tx) => {
        const ultimo = await tx.queryOne(`SELECT MAX(${ORDEM}) AS N FROM HINOS WHERE ${MARCADOS}`);
        await tx.execute("UPDATE HINOS SET SELECIONADO = ? WHERE ID_HINO = ? AND COALESCE(SELECIONADO, '') = ''", [
            `S${Number(ultimo?.N || 0) + 1}`,
            id,
        ]);
    });
}
/** Sem id, desmarca todos. */
export async function desmarcarDoMedley(id) {
    if (id)
        await fbExecute('UPDATE HINOS SET SELECIONADO = NULL WHERE ID_HINO = ?', [id]);
    else
        await fbExecute('UPDATE HINOS SET SELECIONADO = NULL WHERE SELECIONADO IS NOT NULL');
}
