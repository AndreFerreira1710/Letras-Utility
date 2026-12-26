import { fbQuery } from '../db/firebird.js';
import { IndiceDestaques } from './destaques-busca.js';
/** O desktop tambem grava destaques: o que foi lido vale por poucos segundos. */
const VALIDADE_MS = 10_000;
let atual = null;
let lidoEm = 0;
const diaDe = (d) => {
    const data = d ? new Date(d) : null;
    if (!data || Number.isNaN(data.getTime()))
        return '';
    return `${data.getFullYear()}-${String(data.getMonth() + 1).padStart(2, '0')}-${String(data.getDate()).padStart(2, '0')}`;
};
export function esquecerDestaques() {
    atual = null;
}
export async function lerDestaques() {
    if (atual && Date.now() - lidoEm < VALIDADE_MS)
        return atual;
    const rows = await fbQuery('SELECT ID_DESTAQUE, TITULO, PREGADOR, DESCRICAO, DATA_CULTO, DATA_CADASTRO, ARQUIVO_TXT FROM DESTAQUES');
    atual = {
        indice: new IndiceDestaques(rows.map((r) => ({
            id: Number(r.ID_DESTAQUE),
            titulo: (r.TITULO || '').trim(),
            pregador: (r.PREGADOR || '').trim(),
            descricao: r.DESCRICAO || '',
            dataCulto: diaDe(r.DATA_CULTO),
            dataCadastro: diaDe(r.DATA_CADASTRO),
        }))),
        linhas: new Map(rows.map((r) => [Number(r.ID_DESTAQUE), r])),
    };
    lidoEm = Date.now();
    return atual;
}
