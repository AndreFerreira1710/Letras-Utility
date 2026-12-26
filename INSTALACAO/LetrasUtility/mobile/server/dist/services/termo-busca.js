/**
 * Regra da busca por palavras da Biblia e das Mensagens. E a mesma do desktop (TTermoBusca, em
 * uEscriturasComum.pas) e do motor Python (_termo_digitado, em gemini_wmb_search.py): se mudar em
 * um lugar, mudar nos tres.
 *
 * - a palavra vale pelo comeco (cura: curado, mas nao procura);
 * - com ate 3 letras, so inteira ou no plural; numeros, so inteiros;
 * - frase: palavras inteiras, na mesma ordem, com qualquer pontuacao entre elas;
 * - letra digitada com acento exige a mesma letra (ou a crase, que os textos trazem por engano).
 */
const PALAVRAS_COMUNS = new Set(('DA|DE|DO|DAS|DOS|EM|NA|NO|NAS|NOS|UM|UMA|UNS|UMAS|AO|AOS|AS|OS|OU|SE|' +
    'QUE|POR|PARA|PRA|COM|SEM|LHE|ME|TE|SEU|SUA|SEUS|SUAS|MAS|COMO|MAIS|JA|NAO|' +
    'ESTE|ESTA|ISSO|ISTO|ESSE|ESSA|ERA|FOI|SER|TEM|HA').split('|'));
const CRASES = 'ÀÈÌÒÙ';
const AGUDO_DA_CRASE = { À: 'Á', È: 'É', Ì: 'Í', Ò: 'Ó', Ù: 'Ú' };
const cacheLetras = new Map();
/** Tira os acentos trocando 1 caractere por 1: as posicoes continuam batendo com o original. */
export function semAcento(texto) {
    let out = '';
    for (let i = 0; i < texto.length; i++) {
        const c = texto[i];
        if (c.charCodeAt(0) < 128) {
            out += c;
            continue;
        }
        let base = cacheLetras.get(c);
        if (base === undefined) {
            base = c.normalize('NFD')[0];
            cacheLetras.set(c, base);
        }
        out += base;
    }
    return out;
}
/** Maiuscula sem mudar o tamanho do texto ('ß'.toUpperCase() vira duas letras). */
function maiuscula(texto) {
    const alto = texto.toUpperCase();
    if (alto.length === texto.length)
        return alto;
    let out = '';
    for (const c of texto)
        out += c.toUpperCase().length === c.length ? c.toUpperCase() : c;
    return out;
}
/** So as palavras, em maiusculas e com um espaco de cada lado: ' HAJA LUZ '. */
export function soPalavras(texto, comAcento = false) {
    const alto = maiuscula((texto || '').normalize('NFC'));
    const limpo = semAcento(alto);
    const letras = comAcento ? alto : limpo;
    let out = ' ';
    for (let i = 0; i < limpo.length; i++) {
        const c = limpo.charCodeAt(i);
        if ((c >= 65 && c <= 90) || (c >= 48 && c <= 57))
            out += letras[i];
        else if (out[out.length - 1] !== ' ')
            out += ' ';
    }
    return out[out.length - 1] === ' ' ? out : out + ' ';
}
/** Palavras digitadas; 'da', 'que', 'para'... saem se sobrar ao menos uma de conteudo. */
export function extrairPalavrasBusca(termo) {
    const vistas = new Set();
    const lista = [];
    for (const pal of termo.normalize('NFC').split(/[ ,;.:!?"'()[\]\-]+/)) {
        const chave = pal.toLowerCase();
        if (pal.length < 2 || vistas.has(chave))
            continue;
        vistas.add(chave);
        lista.push(pal);
    }
    const conteudo = lista.filter((p) => !PALAVRAS_COMUNS.has(semAcento(p).toUpperCase()));
    return conteudo.length > 0 ? conteudo : lista;
}
export class TermoBusca {
    palavras;
    acentos;
    sequencia;
    plural;
    comeco;
    constructor(digitado, frase) {
        this.palavras = soPalavras(digitado).trim();
        this.sequencia = frase || this.palavras.includes(' ');
        const comAcento = soPalavras(digitado, true).trim();
        let marcas = '';
        for (let i = 0; i < this.palavras.length; i++) {
            marcas += comAcento[i] === this.palavras[i] ? '?' : comAcento[i];
        }
        this.acentos = marcas;
        const numero = /^\d+$/.test(this.palavras);
        this.plural = !this.sequencia && !numero && this.palavras.length <= 3;
        this.comeco = !this.sequencia && !numero && this.palavras.length > 3;
    }
    /** Posicao da primeira letra do termo em `texto` (saida de soPalavras), ou -1. */
    posicao(texto, inicio, pedaco) {
        if (!this.palavras)
            return -1;
        if (pedaco && !this.sequencia)
            return texto.indexOf(this.palavras, inicio);
        const procurado = ' ' + this.palavras;
        let p = texto.indexOf(procurado, inicio);
        while (p >= 0) {
            const fim = p + procurado.length;
            if (pedaco ||
                this.comeco ||
                texto[fim] === ' ' ||
                (this.plural && (texto.startsWith('S ', fim) || texto.startsWith('ES ', fim)))) {
                return p + 1;
            }
            p = texto.indexOf(procurado, p + 1);
        }
        return -1;
    }
    estaEm(texto, pedaco) {
        return this.posicao(texto, 0, pedaco) >= 0;
    }
    /** Na frase pela metade o acento nao conta. */
    temAcento(pedaco) {
        return /[^?]/.test(this.acentos) && !(pedaco && this.sequencia);
    }
    comMesmoAcento(textoOriginal, pedaco) {
        const texto = soPalavras(textoOriginal);
        const escrito = soPalavras(textoOriginal, true);
        let p = this.posicao(texto, 0, pedaco);
        while (p >= 0) {
            let igual = true;
            for (let i = 0; i < this.acentos.length && igual; i++) {
                const digitada = this.acentos[i];
                const escrita = escrito[p + i];
                igual =
                    digitada === '?' ||
                        escrita === digitada ||
                        CRASES.includes(escrita) ||
                        AGUDO_DA_CRASE[digitada] === escrita;
            }
            if (igual)
                return true;
            p = this.posicao(texto, p + 1, pedaco);
        }
        return false;
    }
}
/** Procura em memoria, pelas regras acima, com a segunda volta (pedacos de palavras) se preciso. */
export function buscarNosTextos(itens, consulta, modo) {
    const palavras = extrairPalavrasBusca(consulta);
    const termos = modo === 1 || palavras.length === 0
        ? [new TermoBusca(consulta, true)]
        : palavras.map((p) => new TermoBusca(p, false));
    const respeitarAcento = (termo, lista, pedaco) => {
        if (!termo.temAcento(pedaco))
            return lista;
        const iguais = lista.filter((it) => termo.comMesmoAcento(it.texto, pedaco));
        return iguais.length > 0 ? iguais : lista; // ninguem escreveu assim: o acento e ignorado
    };
    for (const pedaco of [false, true]) {
        let achados;
        let contagens;
        if (modo === 2) {
            const grupos = termos.map((t) => respeitarAcento(t, itens.filter((it) => t.estaEm(it.palavras, pedaco)), pedaco));
            const juntos = new Set(grupos.flat());
            achados = itens.filter((it) => juntos.has(it));
            contagens = grupos.map((g) => g.length);
        }
        else {
            achados = itens.filter((it) => termos.every((t) => t.estaEm(it.palavras, pedaco)));
            for (const t of termos)
                achados = respeitarAcento(t, achados, pedaco);
            contagens = termos.map(() => achados.length);
        }
        if (achados.length > 0)
            return { itens: achados, contagens, soPedacos: pedaco };
    }
    return { itens: [], contagens: termos.map(() => 0), soPedacos: false };
}
