/**
 * Pesquisa inteligente dos Destaques do Culto: mesma logica do desktop (uDestaquesSearchEngine.pas).
 * Indexa em memoria e entende a consulta "como se fala": pregador, leitura biblica, hino, tipo de
 * culto, dia, mes e ano, alem de campo:valor, "frase exata" e -excluir. Nao depende do banco.
 */
import { semAcento } from './termo-busca.js';
const TIPOS = {
    ceia: 'Santa Ceia', batismo: 'Batismo', oracao: 'Oração', jovens: 'Jovens', criancas: 'Crianças', especial: 'Especial',
};
const TIPO_POR_PALAVRA = {
    ceia: 'ceia', ceias: 'ceia', comunhao: 'ceia', 'santa ceia': 'ceia', batismo: 'batismo', batismos: 'batismo',
    oracao: 'oracao', oracoes: 'oracao', jovens: 'jovens', mocidade: 'jovens', criancas: 'criancas',
    infantil: 'criancas', especial: 'especial', especiais: 'especial',
};
const MESES = ['Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho', 'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'];
const DIAS = ['Domingo', 'Segunda', 'Terça', 'Quarta', 'Quinta', 'Sexta', 'Sábado'];
const LIVROS = [
    'Gênesis', 'Êxodo', 'Levítico', 'Números', 'Deuteronômio', 'Josué', 'Juízes', 'Rute', 'Samuel', 'Reis', 'Crônicas',
    'Esdras', 'Neemias', 'Ester', 'Salmos', 'Provérbios', 'Eclesiastes', 'Cantares', 'Isaías', 'Jeremias', 'Lamentações',
    'Ezequiel', 'Daniel', 'Oséias', 'Joel', 'Amós', 'Obadias', 'Jonas', 'Miquéias', 'Naum', 'Habacuque', 'Sofonias',
    'Ageu', 'Zacarias', 'Malaquias', 'Mateus', 'Marcos', 'Lucas', 'João', 'Atos', 'Romanos', 'Coríntios', 'Gálatas',
    'Efésios', 'Filipenses', 'Colossenses', 'Tessalonicenses', 'Timóteo', 'Tito', 'Filemom', 'Hebreus', 'Tiago', 'Pedro',
    'Judas', 'Apocalipse', 'Jó',
];
const SIGLAS = ('gn ex lv nm dt - jz rt sm rs cr ed - - sl pv ec ct is jr lm ez dn - jl - ob jn mq - hc sf - zc ml mt mc lc jo at ' +
    'rm co gl ef fp cl ts tm tt fm hb tg pe jd ap -').split(' ');
const ORDINAIS = ['', 'I ', 'II ', 'III '];
const dobrar = (s) => semAcento((s || '').normalize('NFC')).toLowerCase();
const MESES_D = MESES.map(dobrar);
const DIAS_D = DIAS.map(dobrar);
const nomesLivros = new Map();
const siglasLivros = new Map();
LIVROS.forEach((nome, i) => {
    // 'Jo' sem acento e Joao: o livro de Jo so entra pelo rotulo
    if (nome !== 'Jó')
        nomesLivros.set(dobrar(nome), i);
    if (SIGLAS[i] !== '-')
        siglasLivros.set(SIGLAS[i], i);
});
for (const [k, i] of [['salmo', 14], ['canticos', 17], ['cantico', 17]])
    nomesLivros.set(k, i);
for (const [k, i] of [['sal', 14], ['cor', 41], ['heb', 50], ['apoc', 54], ['rom', 40], ['mat', 35], ['luc', 37], ['isa', 18]]) {
    siglasLivros.set(k, i);
}
const conjunto = (s) => new Set(s.split(' '));
const TITULOS_PESSOA = conjunto('pr pra pastor pastora ir irmao irma ev evangelista missionario missionaria dc diacono pb presbitero bispo apostolo mestre');
const IGNORADAS = conjunto('a o e de da do das dos em no na nos nas com por para pra que um uma os as sobre quando quem foi foram teve tem ou ' +
    'culto cultos reuniao reunioes onde quais qual quantos quantas quantidade leu lido lida lidos lidas leitura cantamos ' +
    'cantou cantado cantaram falou pregou ministrou mostre mostrar listar liste me ver todos todas ja houve dia vez vezes');
const CAMPOS = conjunto('pregador pr ref leitura livro tipo ano mes dia hino secao titulo texto');
const SINONIMOS = {
    ceia: ['ceia', 'comunhao', 'lava-pes', 'lava pes', 'pao e pelo vinho'],
    oracao: ['oracao', 'orar', 'orou', 'intercessao'],
    louvor: ['louvor', 'hino', 'canta', 'cantando', 'coral'],
    clipe: ['clipe', 'voz do profeta', 'rodado trecho', 'rodado o trecho', 'rodou'],
    enfermos: ['enfermos', 'doentes', 'enfermidade', 'cura'],
    oferta: ['oferta', 'dizimo', 'ofertas'],
    batizados: ['batizados', 'batizado', 'batismo'],
    testemunho: ['testemunho', 'testemunhos'],
    visitantes: ['visitantes', 'visitas', 'visitante'],
    apelo: ['apelo', 'convite', 'altar'],
};
SINONIMOS.orar = SINONIMOS.oracao;
SINONIMOS.clipes = SINONIMOS.clipe;
SINONIMOS.doentes = SINONIMOS.enfermos;
SINONIMOS.ofertas = SINONIMOS.oferta;
SINONIMOS.testemunhos = SINONIMOS.testemunho;
const soDigitos = (s) => /^\d+$/.test(s);
const alfaNum = (c) => c !== undefined && /[a-z0-9]/i.test(c);
function posicoes(texto, termo, passo = termo.length) {
    const out = [];
    if (!termo)
        return out;
    for (let p = texto.indexOf(termo); p >= 0; p = texto.indexOf(termo, p + passo))
        out.push(p);
    return out;
}
const inteira = (texto, p, tam) => !alfaNum(texto[p - 1]) && !alfaNum(texto[p + tam]);
/** Termos curtos (fe, pao, ir) so valem como palavra inteira. */
function contem(texto, termo) {
    if (!termo)
        return false;
    if (termo.length > 3)
        return texto.includes(termo);
    return posicoes(texto, termo, 1).some((p) => inteira(texto, p, termo.length));
}
/** Um erro de digitacao: letra trocada, a mais, a menos ou invertida com a vizinha. */
function quaseIgual(a, b) {
    if (a === b)
        return true;
    if (Math.abs(a.length - b.length) > 1)
        return false;
    let i = 0;
    while (i < a.length && i < b.length && a[i] === b[i])
        i++;
    const restoA = a.slice(i);
    const restoB = b.slice(i);
    if (a.length === b.length) {
        return (restoA.slice(1) === restoB.slice(1) ||
            (restoA[0] === restoB[1] && restoA[1] === restoB[0] && restoA.slice(2) === restoB.slice(2)));
    }
    return a.length > b.length ? restoA.slice(1) === restoB : restoA === restoB.slice(1);
}
function separarTokens(s) {
    const out = [];
    for (const m of s.matchAll(/[^\u0000-\u0020,;()!?"[\]/><*#=|{}–—«»]+/g)) {
        const t = m[0].replace(/[.:\-']+$/, '');
        if (t)
            out.push({ t, ini: m.index, fim: m.index + t.length });
    }
    return out;
}
function ordinalDe(t) {
    const m = /^(?:(i{1,3})|([123])[ao]?)$/.exec(t);
    return m ? (m[1] ? m[1].length : Number(m[2])) : 0;
}
/** Reconhece uma leitura que comece no token `i`; devolve tambem o ultimo token usado. */
function lerReferencia(toks, i, noTexto) {
    if (i > 0 && TITULOS_PESSOA.has(toks[i - 1].t))
        return null; // "Pr. Samuel 2" e gente, nao livro
    for (const ordinal of ordinalDe(toks[i].t) ? [ordinalDe(toks[i].t), 0] : [0]) {
        let j = ordinal ? i + 1 : i;
        if (['aos', 'ao', 'sao', 's', 'carta'].includes(toks[j]?.t))
            j++;
        if (j + 1 >= toks.length)
            continue;
        const m = /^(\d{1,3})(?:[:.](?:(\d+)(?:[-,](\d*))?)?)?$/.exec(toks[j + 1].t);
        const cap = m ? Number(m[1]) : 0;
        if (!m || cap < 1 || cap > 150)
            continue;
        let livro = nomesLivros.get(toks[j].t);
        if (livro === undefined) {
            livro = siglasLivros.get(toks[j].t);
            if (livro === undefined || (noTexto && !m[2]))
                continue; // no texto a sigla so vale com versiculo
        }
        const v1 = m[2] ? Number(m[2]) : 0;
        return {
            ref: { livro, ordinal, cap, v1, v2: Math.max(v1, m[3] ? Number(m[3]) : 0), linha: -1, ini: toks[i].ini, fim: toks[j + 1].fim },
            ultimo: j + 1,
        };
    }
    return null;
}
function lerReferencias(linha, noTexto, numLinha) {
    const toks = separarTokens(linha);
    const out = [];
    for (let i = 0; i < toks.length; i++) {
        const r = lerReferencia(toks, i, noTexto);
        if (!r)
            continue;
        out.push({ ...r.ref, linha: numLinha });
        i = r.ultimo;
    }
    return out;
}
function rotuloRef(r) {
    const versos = r.v1 > 0 ? `:${r.v1}${r.v2 > r.v1 ? `-${r.v2}` : ''}` : '';
    return `${ORDINAIS[r.ordinal]}${LIVROS[r.livro]} ${r.cap}${versos}`;
}
function mesmaRef(q, d) {
    return (q.livro === d.livro &&
        q.cap === d.cap &&
        (!q.ordinal || !d.ordinal || q.ordinal === d.ordinal) &&
        (!q.v1 || !d.v1 || (q.v1 <= d.v2 && d.v1 <= q.v2)));
}
function nomeSecao(linha) {
    if (linha.startsWith('#'))
        return linha.replace(/^#+/, '').trim();
    if (linha.length > 6 && linha.startsWith('---'))
        return linha.replace(/^[- ]+|[- ]+$/g, '');
    if (linha.length <= 40 && linha.endsWith(':') && linha === linha.toUpperCase() && /[A-Z]/.test(linha)) {
        return linha.slice(0, -1).trim();
    }
    return '';
}
function tiposDoCulto(titulo, tudo) {
    const tipos = new Set();
    if (/ceia/.test(titulo) || /santa ceia|lava[- ]pes/.test(tudo))
        tipos.add('ceia');
    if (/batismo/.test(titulo) || /batizad/.test(tudo))
        tipos.add('batismo');
    if (/oracao/.test(titulo))
        tipos.add('oracao');
    if (/jovens|mocidade/.test(titulo))
        tipos.add('jovens');
    if (/crianca|infantil/.test(titulo))
        tipos.add('criancas');
    if (/natal|pascoa|aniversario|especial|casamento|conferencia|convencao|consagracao|vigilia/.test(titulo)) {
        tipos.add('especial');
    }
    return tipos;
}
function indexar(reg) {
    const titulo = dobrar(reg.titulo);
    const pregador = dobrar(reg.pregador);
    const tudo = `${titulo}\n${pregador}\n${dobrar(reg.descricao)}`;
    const linhas = [];
    const refs = [];
    const hinos = new Set();
    const secoes = [];
    let secao = '';
    reg.descricao.split(/\r?\n/).forEach((bruta, i) => {
        const texto = bruta.trimEnd().normalize('NFC');
        const nome = nomeSecao(texto.trim());
        if (nome) {
            secao = nome;
            if (!secoes.some((s) => dobrar(s) === dobrar(nome)))
                secoes.push(nome);
        }
        const dobrado = dobrar(texto);
        linhas.push({ texto, dobrado, secao, ehSecao: nome !== '', ehClipe: texto.trimStart().startsWith('>') });
        if (!nome)
            refs.push(...lerReferencias(dobrado, true, i));
        for (const m of dobrado.matchAll(/\bhinos?\b\W*(?:n\w{0,5}\W+)?(\d{1,4})\b/g))
            hinos.add(String(Number(m[1])));
    });
    const data = reg.dataCulto || reg.dataCadastro;
    const dia = /^\d{4}-\d{2}-\d{2}/.test(data) ? new Date(`${data.slice(0, 10)}T12:00:00Z`).getUTCDay() + 1 : 0;
    return {
        reg, titulo, pregador, tudo, linhas, refs, hinos, secoes,
        tipos: tiposDoCulto(titulo, tudo),
        palavras: new Set(separarTokens(tudo).map((t) => t.t).filter((t) => t.length >= 4 && !/^\d/.test(t))),
        data: dia ? data.slice(0, 10) : '',
        diaSemana: dia,
    };
}
const consultaVazia = () => ({
    pregador: [], ref: [], tipo: [], dia: [], mes: [], ano: [], hino: [], secao: [], frase: [], termo: [], excluir: [],
    termoParcial: '',
});
function acrescentar(lista, v) {
    if (v && !lista.includes(v))
        lista.push(v);
}
function chipsDe(c) {
    return [
        ...c.pregador.map((v) => ({ tipo: 'pregador', rotulo: 'PREGADOR', valor: v })),
        ...c.ref.map((r) => ({ tipo: 'ref', rotulo: 'LEITURA', valor: rotuloRef(r) })),
        ...c.tipo.map((v) => ({ tipo: 'tipo', rotulo: 'TIPO', valor: TIPOS[v] || v })),
        ...c.dia.map((v) => ({ tipo: 'dia', rotulo: 'DIA', valor: DIAS[Number(v) - 1] })),
        ...c.mes.map((v) => ({ tipo: 'mes', rotulo: 'MÊS', valor: MESES[Number(v) - 1] })),
        ...c.ano.map((v) => ({ tipo: 'ano', rotulo: 'ANO', valor: v })),
        ...c.hino.map((v) => ({ tipo: 'hino', rotulo: 'HINO', valor: v })),
        ...c.secao.map((v) => ({ tipo: 'secao', rotulo: 'SEÇÃO', valor: v })),
        ...c.frase.map((v) => ({ tipo: 'frase', rotulo: 'FRASE', valor: `"${v}"` })),
        ...c.termo.map((v) => ({ tipo: 'termo', rotulo: 'TEXTO', valor: SINONIMOS[v] ? `${v} (+sinônimos)` : v })),
        ...c.excluir.map((v) => ({ tipo: 'excluir', rotulo: 'SEM', valor: v })),
    ];
}
/** Texto que, interpretado de novo, da a mesma consulta (na mesma ordem dos chips). */
function pedacosDe(c) {
    return [
        ...c.pregador.map((v) => `pregador:"${v}"`),
        ...c.ref.map((r) => `ref:"${rotuloRef(r)}"`),
        ...c.tipo.map((v) => `tipo:${v}`),
        ...c.dia.map((v) => `dia:${DIAS_D[Number(v) - 1]}`),
        ...c.mes.map((v) => `mes:${MESES_D[Number(v) - 1]}`),
        ...c.ano.map((v) => `ano:${v}`),
        ...c.hino.map((v) => `hino:${v}`),
        ...c.secao.map((v) => `secao:"${v}"`),
        ...c.frase.map((v) => `"${v}"`),
        ...c.termo,
        ...c.excluir.map((v) => (v.includes(' ') ? `-"${v}"` : `-${v}`)),
    ];
}
export class IndiceDestaques {
    docs;
    pregadores = new Map();
    constructor(registros) {
        this.docs = registros.map(indexar);
        for (const d of this.docs) {
            if (!d.pregador.trim())
                continue;
            const p = this.pregadores.get(d.pregador.trim());
            if (p)
                p.total++;
            else
                this.pregadores.set(d.pregador.trim(), { nome: d.reg.pregador.trim(), total: 1 });
        }
    }
    /** Para os atalhos da tela: o que existe nos destaques e em quantos deles. */
    facetas() {
        const anos = new Map();
        const tipos = new Map();
        for (const d of this.docs) {
            if (d.data)
                anos.set(d.data.slice(0, 4), (anos.get(d.data.slice(0, 4)) || 0) + 1);
            for (const t of d.tipos)
                tipos.set(t, (tipos.get(t) || 0) + 1);
        }
        return {
            pregadores: [...this.pregadores.values()]
                .map((p) => ({ valor: p.nome, total: p.total }))
                .sort((a, b) => b.total - a.total || a.valor.localeCompare(b.valor)),
            anos: [...anos].map(([valor, total]) => ({ valor, total })).sort((a, b) => b.valor.localeCompare(a.valor)),
            tipos: Object.keys(TIPOS)
                .filter((t) => tipos.has(t))
                .map((t) => ({ valor: t, rotulo: TIPOS[t], total: tipos.get(t) || 0 })),
        };
    }
    acharPregador(nome, exato) {
        if (nome.length < 3)
            return '';
        const todos = [...this.pregadores].map(([dobrado, p]) => ({ dobrado, nome: p.nome, toks: separarTokens(dobrado).map((t) => t.t) }));
        const achado = (nome.includes(' ') && todos.find((p) => p.dobrado.includes(nome))) ||
            (!TITULOS_PESSOA.has(nome) && todos.find((p) => p.toks.includes(nome))) ||
            (!exato && nome.length >= 4 && todos.find((p) => p.toks.some((t) => t.length >= 4 && quaseIgual(t, nome))));
        return achado ? achado.nome : '';
    }
    aplicarCampo(c, campo, valor) {
        const v = dobrar(valor).trim();
        if (!v)
            return;
        if (campo === 'pregador' || campo === 'pr') {
            acrescentar(c.pregador, this.acharPregador(v, false) || valor.trim());
        }
        else if (campo === 'ref' || campo === 'leitura' || campo === 'livro') {
            // 'jó' perde o acento e viraria Joao; "joao13" vira "joao 13"
            const ehJo = /^jó\s*\d/i.test(valor.normalize('NFC').trim());
            const refs = lerReferencias(v.replace(/^(\d?[^\d]{2,}?)(\d)/, '$1 $2'), false, -1);
            if (refs.length === 0)
                acrescentar(c.termo, v);
            for (const r of refs)
                this.juntarRef(c, ehJo ? { ...r, livro: LIVROS.length - 1 } : r);
        }
        else if (campo === 'tipo') {
            const tipo = TIPO_POR_PALAVRA[v] || '';
            acrescentar(tipo ? c.tipo : c.termo, tipo || v);
        }
        else if (campo === 'ano') {
            if (soDigitos(v))
                acrescentar(c.ano, v);
        }
        else if (campo === 'mes') {
            const n = MESES_D.indexOf(v) + 1 || (soDigitos(v) ? Number(v) : 0);
            if (n >= 1 && n <= 12)
                acrescentar(c.mes, String(n));
        }
        else if (campo === 'dia') {
            const n = this.diaPorPalavra(v);
            if (n)
                acrescentar(c.dia, String(n));
        }
        else if (campo === 'hino') {
            if (soDigitos(v))
                acrescentar(c.hino, String(Number(v)));
        }
        else if (campo === 'secao') {
            acrescentar(c.secao, v);
        }
        else {
            acrescentar(c.termo, v);
        }
    }
    diaPorPalavra(t) {
        return DIAS_D.findIndex((d) => [d, `${d}s`, `${d}-feira`, `${d}s-feiras`].includes(t)) + 1;
    }
    juntarRef(c, r) {
        if (!c.ref.some((x) => rotuloRef(x) === rotuloRef(r)))
            c.ref.push(r);
    }
    interpretar(texto, hoje) {
        const c = consultaVazia();
        // 1) aspas: "frase", -"excluir", campo:"valor"
        let resto = texto.replace(/(\S*)"([^"]*)(?:"|$)/g, (_todo, antes, dentro) => {
            const valor = dentro.trim();
            const prefixo = dobrar(antes);
            if (!valor)
                return `${antes} `;
            if (prefixo === '-')
                acrescentar(c.excluir, dobrar(valor));
            else if (prefixo.endsWith(':') && CAMPOS.has(prefixo.slice(0, -1)))
                this.aplicarCampo(c, prefixo.slice(0, -1), valor);
            else {
                acrescentar(c.frase, dobrar(valor));
                return `${antes} `;
            }
            return ' ';
        });
        // 2) campo:valor sem aspas
        resto = resto.replace(/(\S+?):(\S+)/g, (todo, campo, valor) => {
            if (!CAMPOS.has(dobrar(campo)))
                return todo;
            this.aplicarCampo(c, dobrar(campo), valor);
            return ' ';
        });
        // 3) texto livre
        const toks = separarTokens(dobrar(resto));
        const usado = toks.map(() => false);
        const usar = (de, ate = de) => usado.fill(true, de, ate + 1);
        toks.forEach((tok, i) => {
            const prox = toks[i + 1]?.t;
            if (usado[i] || !prox || !TITULOS_PESSOA.has(tok.t) || soDigitos(prox))
                return;
            acrescentar(c.pregador, this.acharPregador(prox, false) || prox);
            usar(i, i + 1);
        });
        for (let i = 0; i < toks.length; i++) {
            const r = usado[i] ? null : lerReferencia(toks, i, false);
            if (!r)
                continue;
            this.juntarRef(c, r.ref);
            usar(i, r.ultimo);
            i = r.ultimo;
        }
        const ano = hoje.getFullYear();
        const mes = hoje.getMonth() + 1;
        toks.forEach(({ t }, i) => {
            if (usado[i])
                return;
            const prox = toks[i + 1]?.t;
            if ((t === 'hino' || t === 'hinos') && prox && soDigitos(prox)) {
                acrescentar(c.hino, String(Number(prox)));
                usar(i, i + 1);
            }
            else if (/^\d{4}$/.test(t) && Number(t) >= 1950 && Number(t) <= 2100) {
                acrescentar(c.ano, t);
                usar(i);
            }
            else if (MESES_D.includes(t)) {
                acrescentar(c.mes, String(MESES_D.indexOf(t) + 1));
                usar(i);
            }
            else if (this.diaPorPalavra(t)) {
                acrescentar(c.dia, String(this.diaPorPalavra(t)));
                usar(i);
            }
            else if (/^n?es[st]e$/.test(t) && (prox === 'ano' || prox === 'mes')) {
                if (prox === 'mes')
                    acrescentar(c.mes, String(mes));
                acrescentar(c.ano, String(ano));
                usar(i, i + 1);
            }
            else if ((t === 'ano' || t === 'mes') && prox === 'passado') {
                if (t === 'mes')
                    acrescentar(c.mes, String(mes === 1 ? 12 : mes - 1));
                acrescentar(c.ano, String(t === 'ano' || mes === 1 ? ano - 1 : ano));
                usar(i, i + 1);
            }
        });
        toks.forEach(({ t }, i) => {
            if (usado[i])
                return;
            if (t.length > 1 && t.startsWith('-'))
                return acrescentar(c.excluir, t.slice(1));
            if (/^santas?$/.test(t) && TIPO_POR_PALAVRA[toks[i + 1]?.t] === 'ceia')
                return;
            if (TIPO_POR_PALAVRA[t])
                return acrescentar(c.tipo, TIPO_POR_PALAVRA[t]);
            if (IGNORADAS.has(t) || TITULOS_PESSOA.has(t) || t.length < 2)
                return;
            const pessoa = c.pregador.length === 0 && t.length >= 4 ? this.acharPregador(t, true) : '';
            if (pessoa)
                return acrescentar(c.pregador, pessoa);
            acrescentar(c.termo, t);
            if (i === toks.length - 1 && !/\s$/.test(texto))
                c.termoParcial = t;
        });
        return c;
    }
    avaliar(d, c) {
        let pontos = 0;
        const acertos = [];
        const refs = [];
        const marcar = (s, aproximado = false, prefixo = false) => acertos.push({ s, aproximado, prefixo });
        if (c.pregador.length > 0) {
            if (!c.pregador.some((p) => d.pregador.includes(dobrar(p))))
                return null;
            pontos += 4;
        }
        if (!c.tipo.every((t) => d.tipos.has(t)))
            return null;
        if (c.tipo.length > 0)
            pontos += 3;
        if (c.ano.length + c.mes.length + c.dia.length > 0) {
            if (!d.data)
                return null;
            if (c.ano.length > 0 && !c.ano.includes(d.data.slice(0, 4)))
                return null;
            if (c.mes.length > 0 && !c.mes.includes(String(Number(d.data.slice(5, 7)))))
                return null;
            if (c.dia.length > 0 && !c.dia.includes(String(d.diaSemana)))
                return null;
        }
        if (!c.hino.every((h) => d.hinos.has(h)))
            return null;
        c.hino.forEach((h) => marcar(`hino ${h}`));
        if (!c.secao.every((s) => d.secoes.some((x) => dobrar(x).includes(s))))
            return null;
        if (c.excluir.some((x) => contem(d.tudo, x)))
            return null;
        for (const f of c.frase) {
            if (!d.tudo.includes(f))
                return null;
            marcar(f);
            pontos += d.titulo.includes(f) ? 10 : 6;
        }
        for (const q of c.ref) {
            const achadas = d.refs.filter((r) => mesmaRef(q, r));
            if (achadas.length === 0)
                return null;
            refs.push(...achadas);
            pontos += 8 * achadas.length;
        }
        for (const t of c.termo) {
            let achou = false;
            if (t === c.termoParcial && t.length <= 3) {
                // ainda digitando: "sa" vale como comeco de palavra
                if (!posicoes(d.tudo, t, 1).some((p) => !alfaNum(d.tudo[p - 1])))
                    return null;
                marcar(t, false, true);
                pontos += 1;
                continue;
            }
            for (const v of SINONIMOS[t] || [t]) {
                if (!contem(d.tudo, v))
                    continue;
                achou = true;
                marcar(v);
                pontos += Math.min(4, posicoes(d.tudo, v).length) + (d.titulo.includes(v) ? 5 : 0);
            }
            if (!achou && t.length >= 4) {
                for (const p of d.palavras) {
                    if (p[0] !== t[0] || !quaseIgual(p, t))
                        continue;
                    achou = true;
                    marcar(p, true);
                    pontos += 1;
                }
            }
            if (!achou)
                return null;
        }
        // leve preferencia pelos mais recentes
        if (d.data)
            pontos += (Date.parse(d.data) - Date.UTC(2000, 0, 1)) / 86_400_000 / 100_000;
        return { pontos, acertos, refs };
    }
    realcar(l, num, acertos, refs) {
        const marcas = [];
        for (const a of acertos) {
            for (const p of posicoes(l.dobrado, a.s)) {
                const vale = a.prefixo ? !alfaNum(l.dobrado[p - 1]) : a.s.length > 3 || inteira(l.dobrado, p, a.s.length);
                if (vale)
                    marcas.push({ ini: p, fim: p + a.s.length, m: a.aproximado ? 'parecido' : 'texto' });
            }
        }
        for (const r of refs)
            if (r.linha === num)
                marcas.push({ ini: r.ini, fim: r.fim, m: 'leitura' });
        if (marcas.length === 0)
            return null;
        marcas.sort((a, b) => a.ini - b.ini);
        const partes = [];
        let pos = 0;
        for (let i = 0; i < marcas.length; i++) {
            const atual = { ...marcas[i] };
            while (i + 1 < marcas.length && marcas[i + 1].ini <= atual.fim) {
                i++;
                atual.fim = Math.max(atual.fim, marcas[i].fim);
                if (marcas[i].m === 'leitura')
                    atual.m = 'leitura';
            }
            if (atual.ini > pos)
                partes.push({ t: l.texto.slice(pos, atual.ini) });
            partes.push({ t: l.texto.slice(atual.ini, atual.fim), m: atual.m });
            pos = atual.fim;
        }
        if (pos < l.texto.length)
            partes.push({ t: l.texto.slice(pos) });
        return partes;
    }
    trechos(d, acertos, refs, max) {
        const uteis = d.linhas.map((l, i) => ({ l, i })).filter(({ l }) => !l.ehSecao && l.texto.trim() !== '');
        const montar = (l, partes) => ({ secao: l.secao, clipe: l.ehClipe, partes });
        const out = [];
        for (const { l, i } of uteis) {
            const partes = this.realcar(l, i, acertos, refs);
            if (partes)
                out.push(montar(l, partes));
            if (out.length >= max)
                return out;
        }
        return out.length > 0 ? out : uteis.slice(0, max).map(({ l }) => montar(l, [{ t: l.texto }]));
    }
    buscar(texto, opts = {}) {
        const c = this.interpretar(texto, opts.hoje || new Date());
        const pedacos = pedacosDe(c);
        const chips = chipsDe(c).map((chip, i) => ({ ...chip, semEste: pedacos.filter((_, j) => j !== i).join(' ') }));
        const achados = this.docs
            .flatMap((d) => {
            const r = this.avaliar(d, c);
            return r ? [{ d, ...r }] : [];
        })
            .sort((a, b) => b.pontos - a.pontos || b.d.data.localeCompare(a.d.data));
        const maior = achados[0]?.pontos || 0;
        return {
            chips,
            resultados: achados.map(({ d, pontos, acertos, refs }) => ({
                id: d.reg.id,
                pontos,
                pct: chips.length === 0 || maior <= 0 ? 0 : Math.max(5, Math.round((100 * pontos) / maior)),
                trechos: this.trechos(d, acertos, refs, opts.maxTrechos ?? 3),
                leituras: [...new Set(d.refs.map(rotuloRef))],
                tipos: [...d.tipos].map((t) => TIPOS[t]),
            })),
        };
    }
}
