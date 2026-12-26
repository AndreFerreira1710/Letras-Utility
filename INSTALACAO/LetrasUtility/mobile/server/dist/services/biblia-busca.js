import { fbQuery } from '../db/firebird.js';
import { buscarNosTextos, semAcento, soPalavras } from './termo-busca.js';
/** O texto so muda quando uma atualizacao do desktop corrige a Biblia com este servidor aberto. */
const VALIDADE_MS = 60 * 60 * 1000;
let versiculos = [];
let lidosEm = 0;
let lendo = null;
export async function lerLivros() {
    const rows = await fbQuery('SELECT ID_LIVRO, TESTAMENTO, NOME, ABREVIACAO, QTD_CAPITULOS FROM BIBLIA_LIVROS ORDER BY ID_LIVRO');
    return rows.map((r) => ({
        id: Number(r.ID_LIVRO),
        testamento: (r.TESTAMENTO || '').trim(),
        nome: (r.NOME || '').trim(),
        abreviacao: (r.ABREVIACAO || '').trim(),
        qtdCapitulos: Number(r.QTD_CAPITULOS || 1),
    }));
}
async function lerVersiculos() {
    const rows = await fbQuery(`SELECT ID_VERSICULO, ID_LIVRO, NOME_LIVRO, ABREVIACAO, TESTAMENTO, CAPITULO, VERSICULO, REFERENCIA, TEXTO
     FROM BIBLIA_VERSICULOS
     ORDER BY ID_LIVRO, CAPITULO, VERSICULO`);
    return rows.map((v) => {
        const texto = (v.TEXTO || '').trim();
        return {
            id: Number(v.ID_VERSICULO),
            livroId: Number(v.ID_LIVRO),
            nomeLivro: (v.NOME_LIVRO || '').trim(),
            abreviacao: (v.ABREVIACAO || '').trim(),
            testamento: (v.TESTAMENTO || '').trim(),
            capitulo: Number(v.CAPITULO),
            versiculo: Number(v.VERSICULO),
            referencia: (v.REFERENCIA || '').trim(),
            texto,
            palavras: soPalavras(texto),
        };
    });
}
async function obterVersiculos() {
    if (versiculos.length > 0 && Date.now() - lidosEm < VALIDADE_MS)
        return versiculos;
    lendo ??= lerVersiculos().finally(() => {
        lendo = null;
    });
    versiculos = await lendo;
    lidosEm = Date.now();
    return versiculos;
}
export async function buscarNaBiblia(opts) {
    let base = await obterVersiculos();
    if (opts.testamento)
        base = base.filter((v) => v.testamento === opts.testamento);
    if (opts.livroId > 0)
        base = base.filter((v) => v.livroId === opts.livroId);
    const res = buscarNosTextos(base, opts.consulta, opts.modo);
    return {
        total: res.itens.length,
        soPedacos: res.soPedacos,
        contagens: res.contagens,
        itens: res.itens.slice(0, opts.limite),
    };
}
/**
 * Le 'Jo 3:16', 'Joao 3', '1 Co 13.4-7', 'Atos dos Apostolos 2'. Ordem do desktop
 * (TentarInterpretarReferencia): sigla exata com acento ('Jo' = Joao, 'Jó' = Jo), nome exato,
 * sigla ou nome sem acento, comeco do nome.
 */
export function interpretarReferencia(texto, livros) {
    const m = /^(\d?.*?\D)\s+(\d{1,3})(?:\s*[:.,\sv]\s*(\d{1,3})(?:\s*[-–a]\s*(\d{1,3}))?)?$/iu.exec(texto.normalize('NFC').trim());
    if (!m)
        return null;
    const juntar = (s) => s.toUpperCase().replace(/[\s.]/g, '');
    const comAcento = juntar(m[1]);
    const digitado = semAcento(comAcento);
    if (!/^\d?\p{L}+$/u.test(comAcento))
        return null;
    const livro = livros.find((l) => juntar(l.abreviacao) === comAcento) ||
        livros.find((l) => juntar(l.nome) === comAcento) ||
        livros.find((l) => semAcento(juntar(l.abreviacao)) === digitado || semAcento(juntar(l.nome)) === digitado) ||
        livros.find((l) => semAcento(juntar(l.nome)).startsWith(digitado));
    const capitulo = Number(m[2]);
    if (!livro || capitulo < 1)
        return null;
    const ini = m[3] ? Number(m[3]) : null;
    const fim = m[4] ? Number(m[4]) : ini;
    return {
        livro,
        capitulo: Math.min(capitulo, livro.qtdCapitulos),
        versiculoIni: ini && fim ? Math.min(ini, fim) : ini,
        versiculoFim: ini && fim ? Math.max(ini, fim) : fim,
    };
}
