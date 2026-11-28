import { fbQuery, fbQueryOne } from '../db/firebird.js';
export function dtDefaultOptions() {
    return {
        mode: 0,
        fieldScope: 'any',
        semAcentos: true,
        usarSinonimos: false,
        usarStemming: false,
        fuzziness: 0,
        sortMode: 0,
    };
}
export function dtModeToName(mode) {
    switch (mode) {
        case 0:
            return 'Booleana dtSearch';
        case 1:
            return 'Todas as Palavras';
        case 2:
            return 'Qualquer Palavra';
        case 3:
            return 'Frase Exata';
        default:
            return 'dtSearch';
    }
}
export function dtLowerKeepAccents(s) {
    return s ? s.toLowerCase() : '';
}
export function dtFoldWord(s) {
    if (!s)
        return '';
    return s
        .normalize('NFD')
        .replace(/[\u0300-\u036f]/g, '')
        .toLowerCase();
}
const RE_WORD_CHAR = /^[\p{L}\p{N}]$/u;
const RE_QUERY_WORD_CHAR = /^[\p{L}\p{N}*?]$/u;
export function isTokenWordChar(c) {
    return c.length > 0 && RE_WORD_CHAR.test(c);
}
function isQueryWordChar(c) {
    return c.length > 0 && RE_QUERY_WORD_CHAR.test(c);
}
const FIELD_POS_GAP = 2;
const RAW_SINONIMOS = [
    ['deus', 'senhor', 'jeova', 'pai', 'altissimo', 'onipotente', 'criador', 'eterno'],
    ['jesus', 'cristo', 'salvador', 'redentor', 'mestre', 'cordeiro', 'messias', 'emanuel', 'nazareno'],
    ['espirito', 'consolador', 'paracleto', 'pneuma'],
    ['ceu', 'ceus', 'paraiso', 'gloria', 'siao', 'jerusalem', 'mansao', 'lar'],
    ['cruz', 'calvario', 'madeiro', 'golgota'],
    ['sangue', 'redencao', 'remissao', 'expiacao'],
    ['pecado', 'pecados', 'iniquidade', 'transgressao', 'culpa', 'mal', 'trevas'],
    ['amor', 'caridade', 'graca', 'misericordia', 'compaixao', 'bondade'],
    ['fe', 'crenca', 'confianca', 'esperanca', 'crer'],
    ['alegria', 'gozo', 'jubilo', 'regozijo', 'felicidade', 'contentamento'],
    ['louvor', 'louvar', 'adoracao', 'adorar', 'cantico', 'hosana', 'aleluia', 'cantar'],
    ['igreja', 'noiva', 'esposa', 'rebanho', 'santos', 'crentes', 'fieis'],
    ['oracao', 'orar', 'prece', 'suplica', 'clamor', 'rogar'],
    ['vencer', 'vitoria', 'triunfo', 'triunfar', 'conquistar'],
    ['paz', 'descanso', 'repouso', 'calma', 'quietude'],
    ['luz', 'brilho', 'resplendor', 'estrela', 'sol'],
    ['morte', 'sepulcro', 'tumulo', 'luto', 'morrer'],
    ['vida', 'viver', 'eterno', 'eterna', 'eternidade', 'sempre'],
    ['entra', 'entrar', 'entrai', 'ingressar', 'entrou'],
];
const G_SINONIMOS = RAW_SINONIMOS.map((group) => group.map((w) => dtFoldWord(w)));
export function dtExpandSynonyms(word) {
    const target = dtFoldWord(word);
    if (!target)
        return [];
    const out = [target];
    for (const group of G_SINONIMOS) {
        if (group.includes(target)) {
            for (const item of group) {
                if (!out.includes(item))
                    out.push(item);
            }
            break;
        }
    }
    return out;
}
export function dtStemPortuguese(foldedWord) {
    let w = foldedWord;
    let l = w.length;
    if (l <= 3)
        return w;
    // Protege palavras curtas / nomes biblicos em -us (deus, jesus, lucas, etc.)
    if (w.endsWith('us') && l <= 6) {
        return w;
    }
    const tryStrip = (suf, minStem, repl = '') => {
        if (w.length - suf.length >= minStem && w.endsWith(suf)) {
            w = w.slice(0, w.length - suf.length) + repl;
            return true;
        }
        return false;
    };
    // Etapa 1: Plural e flexoes nominais
    if (!tryStrip('oes', 3, 'ao') &&
        !tryStrip('aes', 3, 'ao') &&
        !tryStrip('aos', 3, 'ao') &&
        !tryStrip('ns', 3, 'm') &&
        !tryStrip('ais', 3, 'al') &&
        !tryStrip('eis', 3, 'el') &&
        !tryStrip('ois', 3, 'ol') &&
        !tryStrip('uis', 3, 'ul')) {
        if (l >= 4 && w[l - 1] === 's' && w[l - 2] !== 's' && w[l - 2] !== 'u') {
            w = w.slice(0, l - 1);
        }
    }
    // Etapa 2: Adverbio e sufixos nominais/verbais longos
    tryStrip('mente', 4);
    if (!tryStrip('dora', 3)) {
        tryStrip('dor', 3);
    }
    const step2Applied = tryStrip('ando', 2) ||
        tryStrip('endo', 2) ||
        tryStrip('indo', 2) ||
        tryStrip('avam', 2) ||
        tryStrip('aram', 2) ||
        tryStrip('eram', 2) ||
        tryStrip('iram', 2) ||
        tryStrip('aria', 2) ||
        tryStrip('eria', 2) ||
        tryStrip('iria', 2) ||
        tryStrip('arao', 2) ||
        tryStrip('erao', 2) ||
        tryStrip('irao', 2) ||
        tryStrip('ava', 2) ||
        tryStrip('iam', 3) ||
        tryStrip('ado', 3) ||
        tryStrip('ido', 3) ||
        tryStrip('ou', 2) ||
        tryStrip('eu', 2) ||
        tryStrip('iu', 2) ||
        tryStrip('ei', 2) ||
        tryStrip('ar', 2) ||
        tryStrip('er', 2) ||
        tryStrip('ir', 2) ||
        tryStrip('am', 2) ||
        tryStrip('em', 3);
    if (!step2Applied) {
        l = w.length;
        if (l >= 5 && (w[l - 1] === 'a' || w[l - 1] === 'e' || w[l - 1] === 'o')) {
            w = w.slice(0, l - 1);
        }
    }
    return w;
}
export function dtGlobMatch(pattern, text) {
    let p = 0;
    let t = 0;
    let starP = -1;
    let matchT = 0;
    const lp = pattern.length;
    const lt = text.length;
    while (t < lt) {
        if (p < lp && (pattern[p] === '?' || pattern[p] === text[t])) {
            p++;
            t++;
        }
        else if (p < lp && pattern[p] === '*') {
            starP = p;
            matchT = t;
            p++;
        }
        else if (starP >= 0) {
            p = starP + 1;
            matchT++;
            t = matchT;
        }
        else {
            return false;
        }
    }
    while (p < lp && pattern[p] === '*') {
        p++;
    }
    return p >= lp;
}
export function dtLevenshteinMax(a, b, maxDist) {
    const la = a.length;
    const lb = b.length;
    if (Math.abs(la - lb) > maxDist)
        return false;
    if (a === b)
        return true;
    if (maxDist <= 0)
        return false;
    let prev2 = new Array(lb + 1);
    let prev = new Array(lb + 1);
    let cur = new Array(lb + 1);
    for (let j = 0; j <= lb; j++) {
        prev2[j] = j;
        prev[j] = j;
    }
    for (let i = 1; i <= la; i++) {
        cur[0] = i;
        let rowMin = cur[0];
        for (let j = 1; j <= lb; j++) {
            const cost = a[i - 1] === b[j - 1] ? 0 : 1;
            cur[j] = Math.min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + cost);
            if (i > 1 && j > 1 && a[i - 1] === b[j - 2] && a[i - 2] === b[j - 1]) {
                const transCost = prev2[j - 2] + cost;
                if (transCost < cur[j])
                    cur[j] = transCost;
            }
            if (cur[j] < rowMin)
                rowMin = cur[j];
        }
        if (rowMin > maxDist)
            return false;
        const tmp = prev2;
        prev2 = prev;
        prev = cur;
        cur = tmp;
    }
    return prev[lb] <= maxDist;
}
function effectiveFuzzyBudget(fuzziness, termLen) {
    if (fuzziness <= 0 || termLen < 3)
        return 0;
    if (termLen < 4)
        return Math.min(1, fuzziness);
    if (termLen < 6)
        return Math.min(fuzziness >= 3 ? 2 : 1, fuzziness);
    return Math.min(3, Math.floor((fuzziness + 1) / 2));
}
function dtHasStrictPrefix(text, prefix) {
    const lp = prefix.length;
    if (lp === 0 || text.length <= lp)
        return false;
    return text.startsWith(prefix);
}
function matchTokenCoreEx(docExact, docFold, queryExact, queryFold, queryStem, opts, synList, hasWildcard, allowPrefix) {
    const docVal = opts.semAcentos ? docFold : docExact;
    const queryVal = opts.semAcentos ? queryFold : queryExact;
    if (!docVal)
        return { matched: false, isExact: false };
    if (hasWildcard) {
        const matched = dtGlobMatch(queryVal, docVal);
        return { matched, isExact: matched };
    }
    if (docVal === queryVal) {
        return { matched: true, isExact: true };
    }
    if (opts.usarSinonimos && synList) {
        for (const s of synList) {
            if (docFold === s) {
                return { matched: true, isExact: true };
            }
        }
    }
    if (opts.usarStemming && queryFold.length >= 4 && docFold.length >= 4) {
        if (dtStemPortuguese(docFold) === queryStem) {
            if (opts.semAcentos) {
                return { matched: true, isExact: true };
            }
            if (docExact.length >= 3 && queryExact.length >= 3 && docExact.slice(0, 3) === queryExact.slice(0, 3)) {
                return { matched: true, isExact: true };
            }
        }
    }
    if (allowPrefix && dtHasStrictPrefix(docVal, queryVal)) {
        return { matched: true, isExact: false };
    }
    const budget = effectiveFuzzyBudget(opts.fuzziness, queryVal.length);
    if (budget > 0 && dtLevenshteinMax(queryVal, docVal, budget)) {
        return { matched: true, isExact: false };
    }
    return { matched: false, isExact: false };
}
export function dtTokenMatchesHighlight(docTokenExact, docTokenFold, queryTerm, opts) {
    const trimmed = queryTerm.trim();
    const qExact = dtLowerKeepAccents(trimmed);
    const qFold = dtFoldWord(trimmed);
    if (!qFold)
        return false;
    const hasWild = qFold.includes('*') || qFold.includes('?');
    const qStem = dtStemPortuguese(qFold);
    const synList = opts.usarSinonimos && !hasWild ? dtExpandSynonyms(qFold) : null;
    return matchTokenCoreEx(docTokenExact, docTokenFold, qExact, qFold, qStem, opts, synList, hasWild, false).matched;
}
export class DtIndexedDoc {
    docIndex = 0;
    idHino = 0;
    numero = '';
    numeroInt = -1;
    titulo = '';
    autor = '';
    pasta = '';
    categoria = '';
    caminhoArquivo = '';
    letraTexto = '';
    tokens = [];
    tokenCount = 0;
    totalWordCount = 1;
    foldedPositions = new Map();
    stemPositions = new Map();
    buildTokens(numero, titulo, autor, pasta, letra) {
        this.numero = (numero || '').trim();
        const parsedNum = Number.parseInt(this.numero, 10);
        this.numeroInt = Number.isNaN(parsedNum) ? -1 : parsedNum;
        this.titulo = (titulo || '').trim();
        this.autor = (autor || '').trim();
        this.pasta = (pasta || '').trim();
        this.letraTexto = letra || '';
        this.foldedPositions.clear();
        this.stemPositions.clear();
        const out = [];
        let ordCounter = 0;
        const scanField = (text, field) => {
            if (!text)
                return;
            let i = 0;
            const len = text.length;
            let fieldOrd = 0;
            const firstIndexInArr = out.length;
            while (i < len) {
                while (i < len && !isTokenWordChar(text[i]))
                    i++;
                if (i >= len)
                    break;
                const start = i;
                while (i < len && isTokenWordChar(text[i]))
                    i++;
                const tokStr = text.slice(start, i);
                if (tokStr) {
                    out.push({
                        exactLower: dtLowerKeepAccents(tokStr),
                        folded: dtFoldWord(tokStr),
                        ordinal: ordCounter,
                        field,
                        fieldOrdinal: fieldOrd,
                        isFieldFirst: fieldOrd === 0,
                        isFieldLast: false,
                    });
                    fieldOrd++;
                    ordCounter++;
                }
            }
            if (out.length > firstIndexInArr) {
                out[out.length - 1].isFieldLast = true;
            }
            if (fieldOrd > 0) {
                ordCounter += FIELD_POS_GAP;
            }
        };
        scanField(this.numero, 'numero');
        scanField(this.titulo, 'titulo');
        scanField(this.autor, 'autor');
        scanField(this.pasta, 'pasta');
        scanField(this.letraTexto, 'letra');
        this.tokens = out;
        this.tokenCount = out.length;
        this.totalWordCount = Math.max(1, out.length);
        for (let idx = 0; idx < out.length; idx++) {
            const f = out[idx].folded;
            if (!f)
                continue;
            let list = this.foldedPositions.get(f);
            if (!list) {
                list = [];
                this.foldedPositions.set(f, list);
            }
            list.push(idx);
            if (f.length >= 4) {
                const st = dtStemPortuguese(f);
                let stList = this.stemPositions.get(st);
                if (!stList) {
                    stList = [];
                    this.stemPositions.set(st, stList);
                }
                stList.push(idx);
            }
        }
    }
}
function createNode(kind) {
    return {
        kind,
        text: '',
        terms: [],
        proxDist: 0,
        termWeight: 1,
        fieldFilter: 'any',
        isQuoted: false,
        allowPrefix: false,
        termAllowPrefix: [],
        left: null,
        right: null,
    };
}
function tryParseWeightSuffix(raw) {
    const p = raw.lastIndexOf(':');
    if (p > 0 && p < raw.length - 1) {
        const rightStr = raw.slice(p + 1);
        if (/^\d+$/.test(rightStr)) {
            const w = Number.parseInt(rightStr, 10);
            if (w >= 1 && w <= 10) {
                return { text: raw.slice(0, p), weight: Math.min(5, w) };
            }
        }
    }
    return { text: raw, weight: 1 };
}
function splitSubTokens(raw) {
    const out = [];
    let i = 0;
    const l = raw.length;
    while (i < l) {
        while (i < l && !isQueryWordChar(raw[i]))
            i++;
        if (i >= l)
            break;
        const start = i;
        while (i < l && isQueryWordChar(raw[i]))
            i++;
        const seg = raw.slice(start, i);
        if (seg)
            out.push(seg);
    }
    return out;
}
function tryFieldPrefix(word) {
    const w = dtFoldWord(word);
    if (w === 'titulo' || w === 'title' || w === 'nome')
        return 'titulo';
    if (w === 'autor' || w === 'author')
        return 'autor';
    if (w === 'numero' || w === 'num' || w === 'number')
        return 'numero';
    if (w === 'hinario' || w === 'pasta' || w === 'folder' || w === 'index')
        return 'pasta';
    if (w === 'letra' || w === 'body' || w === 'texto')
        return 'letra';
    return null;
}
class DtQueryParser {
    tokens = [];
    pos = 0;
    lastError = '';
    tokenizeInput(query, booleanOperators) {
        const toks = [];
        const l = query.length;
        let i = 0;
        const pushTok = (partial) => {
            toks.push({
                kind: partial.kind,
                raw: partial.raw ?? '',
                proxN: partial.proxN ?? 0,
                weight: partial.weight ?? 1,
                unaryPrefix: partial.unaryPrefix ?? '',
                isQuoted: partial.isQuoted ?? false,
            });
        };
        while (i < l) {
            const ch = query[i];
            if (ch <= ' ') {
                i++;
                continue;
            }
            if (booleanOperators && ch === '(') {
                pushTok({ kind: 'lparen', raw: '(' });
                i++;
                continue;
            }
            if (booleanOperators && ch === ')') {
                pushTok({ kind: 'rparen', raw: ')' });
                i++;
                continue;
            }
            if (ch === '"') {
                i++;
                const start = i;
                while (i < l && query[i] !== '"')
                    i++;
                const hasCloseQuote = i < l && query[i] === '"';
                const buf = query.slice(start, i).trim();
                if (hasCloseQuote)
                    i++;
                let weight = 1;
                if (i < l && query[i] === ':') {
                    i++;
                    const numStart = i;
                    while (i < l && query[i] >= '0' && query[i] <= '9')
                        i++;
                    const parsed = Number.parseInt(query.slice(numStart, i), 10);
                    if (!Number.isNaN(parsed)) {
                        weight = Math.min(5, Math.max(1, parsed));
                    }
                }
                if (buf) {
                    pushTok({ kind: 'phrase', raw: buf, weight, isQuoted: hasCloseQuote });
                }
                continue;
            }
            if (booleanOperators && ch === '&' && i + 1 < l && query[i + 1] === '&') {
                pushTok({ kind: 'and', raw: 'AND' });
                i += 2;
                continue;
            }
            if (booleanOperators && ch === '|' && i + 1 < l && query[i + 1] === '|') {
                pushTok({ kind: 'or', raw: 'OR' });
                i += 2;
                continue;
            }
            let prefixCh = '';
            if ((ch === '+' || ch === '-') && i + 1 < l && query[i + 1] > ' ') {
                if (query[i + 1] === '"' && (ch === '-' || !booleanOperators)) {
                    if (booleanOperators && ch === '-') {
                        i++;
                        pushTok({ kind: 'not', raw: 'NOT' });
                        continue;
                    }
                    else {
                        i += 2;
                        const start = i;
                        while (i < l && query[i] !== '"')
                            i++;
                        const hasCloseQuote = i < l && query[i] === '"';
                        const buf = query.slice(start, i).trim();
                        if (hasCloseQuote)
                            i++;
                        if (buf) {
                            pushTok({ kind: 'phrase', raw: buf, unaryPrefix: ch, isQuoted: hasCloseQuote });
                        }
                        continue;
                    }
                }
                else if (booleanOperators && ch === '-' && (i === 0 || query[i - 1] <= ' ')) {
                    prefixCh = '-';
                    i++;
                }
                else if (!booleanOperators) {
                    prefixCh = ch;
                    i++;
                }
            }
            const wordStart = i;
            while (i < l &&
                query[i] > ' ' &&
                (!booleanOperators || (query[i] !== '(' && query[i] !== ')' && query[i] !== '"'))) {
                i++;
            }
            const buf = query.slice(wordStart, i);
            if (!buf)
                continue;
            const upperBuf = buf.toUpperCase();
            if (booleanOperators && prefixCh === '') {
                if (upperBuf === 'AND') {
                    pushTok({ kind: 'and', raw: 'AND' });
                    continue;
                }
                if (upperBuf === 'OR') {
                    pushTok({ kind: 'or', raw: 'OR' });
                    continue;
                }
                if (upperBuf === 'NOT') {
                    pushTok({ kind: 'not', raw: 'NOT' });
                    continue;
                }
                if (upperBuf === 'CONTAINS') {
                    pushTok({ kind: 'contains', raw: 'CONTAINS' });
                    continue;
                }
                if (upperBuf.startsWith('W/')) {
                    const valN = Number.parseInt(upperBuf.slice(2), 10);
                    if (!Number.isNaN(valN) && valN > 0 && /^\d+$/.test(upperBuf.slice(2))) {
                        pushTok({ kind: 'within', raw: buf, proxN: valN });
                        continue;
                    }
                }
                else if (upperBuf.startsWith('PRE/')) {
                    const valN = Number.parseInt(upperBuf.slice(4), 10);
                    if (!Number.isNaN(valN) && valN > 0 && /^\d+$/.test(upperBuf.slice(4))) {
                        pushTok({ kind: 'pre', raw: buf, proxN: valN });
                        continue;
                    }
                }
                else if (upperBuf.startsWith('NOTW/')) {
                    const valN = Number.parseInt(upperBuf.slice(5), 10);
                    if (!Number.isNaN(valN) && valN > 0 && /^\d+$/.test(upperBuf.slice(5))) {
                        pushTok({ kind: 'notWithin', raw: buf, proxN: valN });
                        continue;
                    }
                }
            }
            const weighted = tryParseWeightSuffix(buf);
            pushTok({
                kind: 'word',
                raw: weighted.text,
                weight: weighted.weight,
                unaryPrefix: prefixCh,
            });
        }
        pushTok({ kind: 'eof' });
        this.tokens = toks;
    }
    current() {
        return this.pos < this.tokens.length
            ? this.tokens[this.pos]
            : { kind: 'eof', raw: '', proxN: 0, weight: 1, unaryPrefix: '', isQuoted: false };
    }
    peek(offset) {
        const idx = this.pos + offset;
        return idx >= 0 && idx < this.tokens.length
            ? this.tokens[idx]
            : { kind: 'eof', raw: '', proxN: 0, weight: 1, unaryPrefix: '', isQuoted: false };
    }
    advance() {
        if (this.pos < this.tokens.length - 1) {
            this.pos++;
        }
    }
    buildPhraseFromText(text, weight) {
        const list = splitSubTokens(text);
        if (list.length === 0)
            return createNode('matchAll');
        if (list.length === 1) {
            const low = list[0].toLowerCase();
            if (low === 'xfirstword')
                return createNode('firstWord');
            if (low === 'xlastword')
                return createNode('lastWord');
            const node = createNode('term');
            node.text = list[0];
            node.termWeight = weight;
            return node;
        }
        const node = createNode('phrase');
        node.terms = list;
        node.termWeight = weight;
        return node;
    }
    parse(query, mode) {
        this.lastError = '';
        const cleanQ = (query || '').trim();
        if (!cleanQ) {
            return { root: createNode('matchAll'), error: '' };
        }
        if (mode === 3) {
            let inner = cleanQ;
            let isQuoted = false;
            if (inner.length >= 2 && inner.startsWith('"') && inner.endsWith('"')) {
                inner = inner.slice(1, -1).trim();
                isQuoted = true;
            }
            const root = this.buildPhraseFromText(inner, 1);
            root.isQuoted = isQuoted;
            return { root, error: '' };
        }
        const combineAnd = (a, b) => {
            if (!a)
                return b;
            const n = createNode('and');
            n.left = a;
            n.right = b;
            return n;
        };
        const combineOr = (a, b) => {
            if (!a)
                return b;
            const n = createNode('or');
            n.left = a;
            n.right = b;
            return n;
        };
        if (mode === 1 || mode === 2) {
            this.tokenizeInput(cleanQ, false);
            let reqNode = null;
            let optNode = null;
            let excNode = null;
            for (const tok of this.tokens) {
                if (tok.kind === 'eof')
                    break;
                if (tok.kind === 'not')
                    continue;
                const termNode = this.buildPhraseFromText(tok.raw, tok.weight);
                termNode.isQuoted = tok.isQuoted;
                if (termNode.kind === 'matchAll')
                    continue;
                if (tok.unaryPrefix === '-') {
                    excNode = combineOr(excNode, termNode);
                }
                else if (mode === 1 || tok.unaryPrefix === '+') {
                    reqNode = combineAnd(reqNode, termNode);
                }
                else {
                    optNode = combineOr(optNode, termNode);
                }
            }
            let curAnd = reqNode;
            if (optNode)
                curAnd = combineAnd(curAnd, optNode);
            if (!curAnd)
                curAnd = createNode('matchAll');
            if (excNode) {
                const root = createNode('andNot');
                root.left = curAnd;
                root.right = excNode;
                return { root, error: '' };
            }
            return { root: curAnd, error: '' };
        }
        // Modo Booleano dtSearch completo
        this.tokenizeInput(cleanQ, true);
        this.pos = 0;
        const root = this.parseOr() ?? createNode('matchAll');
        return { root, error: this.lastError };
    }
    parseOr() {
        let result = this.parseAnd();
        while (this.current().kind === 'or') {
            this.advance();
            const node = createNode('or');
            node.left = result;
            node.right = this.current().kind === 'not' ? this.parseNot() : this.parseAnd();
            result = node;
        }
        return result;
    }
    parseAnd() {
        let result = this.parseNot();
        while (this.current().kind === 'and' ||
            (this.current().kind === 'word' && this.current().unaryPrefix === '-') ||
            (this.current().kind === 'not' && this.peek(1).kind !== 'within')) {
            if (this.current().kind === 'and') {
                this.advance();
                if (this.current().kind === 'not') {
                    this.advance();
                    const node = createNode('andNot');
                    node.left = result;
                    node.right = this.parseProximity();
                    result = node;
                }
                else {
                    const node = createNode('and');
                    node.left = result;
                    node.right = this.parseNot();
                    result = node;
                }
            }
            else if (this.current().kind === 'not') {
                this.advance();
                const node = createNode('andNot');
                node.left = result;
                node.right = this.parseProximity();
                result = node;
            }
            else {
                const node = createNode('andNot');
                node.left = result;
                node.right = this.parseProximity();
                result = node;
            }
        }
        return result;
    }
    parseNot() {
        if (this.current().kind === 'not') {
            this.advance();
            const node = createNode('not');
            node.left = this.parseNot();
            return node;
        }
        return this.parseProximity();
    }
    parseProximity() {
        let result = this.parsePrimary();
        while (this.current().kind === 'within' ||
            this.current().kind === 'pre' ||
            this.current().kind === 'notWithin' ||
            (this.current().kind === 'not' && this.peek(1).kind === 'within')) {
            if (this.current().kind === 'not' && this.peek(1).kind === 'within') {
                this.advance();
                const distN = this.current().proxN;
                this.advance();
                const node = createNode('notWithin');
                node.left = result;
                node.right = this.parsePrimary();
                node.proxDist = Math.max(1, distN);
                result = node;
            }
            else if (this.current().kind === 'within') {
                const distN = this.current().proxN;
                this.advance();
                const node = createNode('within');
                node.left = result;
                node.right = this.parsePrimary();
                node.proxDist = Math.max(1, distN);
                result = node;
            }
            else if (this.current().kind === 'pre') {
                const distN = this.current().proxN;
                this.advance();
                const node = createNode('pre');
                node.left = result;
                node.right = this.parsePrimary();
                node.proxDist = Math.max(1, distN);
                result = node;
            }
            else if (this.current().kind === 'notWithin') {
                const distN = this.current().proxN;
                this.advance();
                const node = createNode('notWithin');
                node.left = result;
                node.right = this.parsePrimary();
                node.proxDist = Math.max(1, distN);
                result = node;
            }
        }
        return result;
    }
    parsePrimary() {
        const tok = this.current();
        if (tok.kind === 'lparen') {
            this.advance();
            const inner = this.parseOr();
            if (this.current().kind === 'rparen') {
                this.advance();
            }
            else {
                this.lastError = 'Parentese de fechamento ausente';
            }
            return inner;
        }
        if (tok.kind === 'word' && this.peek(1).kind === 'contains') {
            const fieldK = tryFieldPrefix(tok.raw);
            if (fieldK) {
                this.advance();
                this.advance();
                const node = createNode('fieldFilter');
                node.fieldFilter = fieldK;
                node.left = this.parsePrimary();
                return node;
            }
        }
        if (tok.kind === 'phrase') {
            this.advance();
            const parts = splitSubTokens(tok.raw);
            if (parts.length === 0)
                return createNode('matchAll');
            if (parts.length === 1) {
                const low = parts[0].toLowerCase();
                if (low === 'xfirstword')
                    return createNode('firstWord');
                if (low === 'xlastword')
                    return createNode('lastWord');
                const node = createNode('term');
                node.text = parts[0];
                node.termWeight = tok.weight;
                node.isQuoted = tok.isQuoted;
                return node;
            }
            const phraseNode = createNode('phrase');
            phraseNode.terms = parts;
            phraseNode.termWeight = tok.weight;
            phraseNode.isQuoted = tok.isQuoted;
            return phraseNode;
        }
        // Regra nucleo do dtSearch Booleano: palavras nuas adjacentes formam frase contigua!
        if (tok.kind === 'word') {
            const parts = [];
            let maxW = tok.weight;
            parts.push(...splitSubTokens(tok.raw));
            this.advance();
            while (this.current().kind === 'word' &&
                this.current().unaryPrefix !== '-' &&
                this.peek(1).kind !== 'contains') {
                if (this.current().weight > maxW)
                    maxW = this.current().weight;
                parts.push(...splitSubTokens(this.current().raw));
                this.advance();
            }
            if (parts.length === 0)
                return createNode('matchAll');
            if (parts.length === 1) {
                const low = parts[0].toLowerCase();
                if (low === 'xfirstword')
                    return createNode('firstWord');
                if (low === 'xlastword')
                    return createNode('lastWord');
                const node = createNode('term');
                node.text = parts[0];
                node.termWeight = maxW;
                return node;
            }
            const phraseNode = createNode('phrase');
            phraseNode.terms = parts;
            phraseNode.termWeight = maxW;
            return phraseNode;
        }
        if (tok.kind !== 'eof') {
            this.advance();
        }
        return createNode('matchAll');
    }
}
function fieldScoreWeight(field) {
    switch (field) {
        case 'titulo':
            return 4.0;
        case 'numero':
            return 3.0;
        case 'autor':
            return 2.0;
        case 'pasta':
            return 1.5;
        default:
            return 1.0;
    }
}
function sortAndDeduplicateHits(hits) {
    if (hits.length <= 1)
        return hits;
    hits.sort((a, b) => a.ordinal - b.ordinal);
    const out = [hits[0]];
    for (let i = 1; i < hits.length; i++) {
        const prev = out[out.length - 1];
        if (hits[i].ordinal !== prev.ordinal) {
            out.push(hits[i]);
        }
        else if (hits[i].termWeight > prev.termWeight) {
            prev.termWeight = hits[i].termWeight;
        }
    }
    return out;
}
function compareResults(a, b, sort) {
    if (sort === 1) {
        const cmpNum = a.numero.localeCompare(b.numero, undefined, { numeric: true, sensitivity: 'base' });
        return cmpNum !== 0 ? cmpNum : a.titulo.localeCompare(b.titulo, undefined, { sensitivity: 'base' });
    }
    if (sort === 2) {
        if (a.hitsCount !== b.hitsCount)
            return b.hitsCount - a.hitsCount;
        if (a.rawScore !== b.rawScore)
            return b.rawScore - a.rawScore;
        const cmpNum = a.numero.localeCompare(b.numero, undefined, { numeric: true, sensitivity: 'base' });
        return cmpNum !== 0 ? cmpNum : a.titulo.localeCompare(b.titulo, undefined, { sensitivity: 'base' });
    }
    // sort === 0 (Relevancia)
    if (a.rawScore !== b.rawScore)
        return b.rawScore - a.rawScore;
    if (a.hitsCount !== b.hitsCount)
        return b.hitsCount - a.hitsCount;
    const cmpNum = a.numero.localeCompare(b.numero, undefined, { numeric: true, sensitivity: 'base' });
    return cmpNum !== 0 ? cmpNum : a.titulo.localeCompare(b.titulo, undefined, { sensitivity: 'base' });
}
function buildSnippetAroundOrdinal(doc, bestOrd) {
    if (doc.tokenCount === 0)
        return '';
    let bestIdx = 0;
    for (let i = 0; i < doc.tokenCount; i++) {
        if (doc.tokens[i].ordinal >= bestOrd) {
            bestIdx = i;
            break;
        }
    }
    const startI = Math.max(0, bestIdx - 3);
    const endI = Math.min(doc.tokenCount - 1, bestIdx + 8);
    const words = [];
    for (let i = startI; i <= endI; i++) {
        words.push(doc.tokens[i].exactLower);
    }
    return words.join(' ');
}
const PT_STOP_WORDS = new Set([
    'a', 'o', 'e', 'as', 'os',
    'de', 'do', 'da', 'dos', 'das',
    'em', 'no', 'na', 'nos', 'nas',
    'um', 'uma', 'por', 'para', 'pra',
    'com', 'que', 'se', 'ao', 'aos',
    'ou', 'te', 'me', 'eu', 'tu',
]);
export class DtSearchIndex {
    docs = [];
    words = new Map();
    get docCount() {
        return this.docs.length;
    }
    get wordCount() {
        return this.words.size;
    }
    clear() {
        this.docs = [];
        this.words.clear();
    }
    addDocument(idHino, numero, titulo, autor, pasta, categoria, caminhoArquivo, letraTexto) {
        const doc = new DtIndexedDoc();
        doc.idHino = idHino;
        doc.categoria = (categoria || '').trim();
        doc.caminhoArquivo = (caminhoArquivo || '').trim();
        doc.buildTokens(numero, titulo, autor, pasta, letraTexto);
        doc.docIndex = this.docs.length;
        this.docs.push(doc);
        for (const tok of doc.tokens) {
            const w = tok.folded;
            if (!w)
                continue;
            let entry = this.words.get(w);
            if (!entry) {
                entry = { foldedWord: w, totalCount: 0, postings: [] };
                this.words.set(w, entry);
            }
            entry.totalCount++;
            const last = entry.postings[entry.postings.length - 1];
            if (last && last.docIndex === doc.docIndex) {
                last.freq++;
            }
            else {
                entry.postings.push({ docIndex: doc.docIndex, freq: 1 });
            }
        }
        return doc;
    }
    annotateQueryPrefixes(root, rawQuery) {
        if (!root)
            return;
        const leaves = [];
        const walk = (node) => {
            if (!node)
                return;
            if (node.kind === 'term') {
                node.allowPrefix = false;
                const low = node.text.trim().toLowerCase();
                if (low && low !== 'xfirstword' && low !== 'xlastword') {
                    leaves.push({ node, termIdx: -1, rawTerm: node.text });
                }
            }
            else if (node.kind === 'phrase') {
                node.termAllowPrefix = new Array(node.terms.length).fill(false);
                for (let j = 0; j < node.terms.length; j++) {
                    const low = node.terms[j].trim().toLowerCase();
                    if (low && low !== 'xfirstword' && low !== 'xlastword') {
                        leaves.push({ node, termIdx: j, rawTerm: node.terms[j] });
                    }
                }
            }
            else if (node.kind === 'and' ||
                node.kind === 'or' ||
                node.kind === 'andNot' ||
                node.kind === 'within' ||
                node.kind === 'pre' ||
                node.kind === 'notWithin') {
                walk(node.left);
                walk(node.right);
            }
            else if (node.kind === 'not' || node.kind === 'fieldFilter') {
                walk(node.left);
            }
        };
        walk(root);
        if (leaves.length === 0)
            return;
        const endsWithSpace = rawQuery.length > 0 && rawQuery[rawQuery.length - 1] <= ' ';
        for (let k = 0; k < leaves.length; k++) {
            const leaf = leaves[k];
            if (leaf.node.isQuoted)
                continue;
            const qFold = dtFoldWord(leaf.rawTerm.trim());
            if (!qFold)
                continue;
            if (qFold.includes('*') || qFold.includes('?'))
                continue;
            if (/^\d+$/.test(qFold))
                continue;
            const wordExistsExact = this.words.has(qFold);
            const isLastLeaf = k === leaves.length - 1 && !endsWithSpace;
            let canPref = false;
            if (qFold.length >= 3 && !wordExistsExact) {
                canPref = true;
            }
            else if (isLastLeaf) {
                if (leaves.length >= 2) {
                    canPref = true;
                }
                else if (qFold.length >= 3 || (qFold.length === 2 && !wordExistsExact)) {
                    canPref = true;
                }
            }
            if (canPref) {
                if (leaf.termIdx < 0) {
                    leaf.node.allowPrefix = true;
                }
                else {
                    leaf.node.termAllowPrefix[leaf.termIdx] = true;
                }
            }
        }
    }
    matchSingleTermInDoc(doc, rawTerm, opts, scopeField, termWeight, allowPrefix) {
        const trimmed = rawTerm.trim();
        const qExact = dtLowerKeepAccents(trimmed);
        const qFold = dtFoldWord(trimmed);
        if (!qFold)
            return { matched: false, spans: [], hits: [], matchIsExact: false };
        const hasWild = qFold.includes('*') || qFold.includes('?');
        const qStem = dtStemPortuguese(qFold);
        const numSearch = /^\d+$/.test(qFold) ? Number.parseInt(qFold, 10) : -1;
        const synList = opts.usarSinonimos && !hasWild ? dtExpandSynonyms(qFold) : null;
        const spans = [];
        const hits = [];
        let docHasExact = false;
        const canUseInvertedPositions = !hasWild &&
            !allowPrefix &&
            opts.fuzziness <= 0 &&
            !(scopeField === 'numero' && numSearch >= 0);
        if (canUseInvertedPositions) {
            let candidateIndices = [];
            if (opts.usarStemming && qFold.length >= 4) {
                candidateIndices = doc.stemPositions.get(qStem) || [];
            }
            else if (opts.usarSinonimos && synList && synList.length > 1) {
                const seenIdx = new Set();
                for (const syn of synList) {
                    const arr = doc.foldedPositions.get(syn);
                    if (arr) {
                        for (const idx of arr)
                            seenIdx.add(idx);
                    }
                }
                candidateIndices = Array.from(seenIdx).sort((a, b) => a - b);
            }
            else {
                candidateIndices = doc.foldedPositions.get(qFold) || [];
            }
            for (const idx of candidateIndices) {
                const tok = doc.tokens[idx];
                if (scopeField !== 'any' && tok.field !== scopeField)
                    continue;
                if (!opts.semAcentos) {
                    const res = matchTokenCoreEx(tok.exactLower, tok.folded, qExact, qFold, qStem, opts, synList, false, false);
                    if (!res.matched)
                        continue;
                    if (res.isExact)
                        docHasExact = true;
                }
                else {
                    docHasExact = true;
                }
                spans.push({ startOrd: tok.ordinal, endOrd: tok.ordinal, field: tok.field });
                hits.push({ ordinal: tok.ordinal, field: tok.field, termWeight });
            }
            return { matched: hits.length > 0, spans, hits, matchIsExact: docHasExact };
        }
        for (const tok of doc.tokens) {
            if (scopeField !== 'any' && tok.field !== scopeField)
                continue;
            let termIsExact = false;
            const okNumZeroTrim = scopeField === 'numero' &&
                numSearch >= 0 &&
                tok.field === 'numero' &&
                /^\d+$/.test(tok.folded) &&
                Number.parseInt(tok.folded, 10) === numSearch;
            if (okNumZeroTrim) {
                termIsExact = true;
            }
            else {
                const res = matchTokenCoreEx(tok.exactLower, tok.folded, qExact, qFold, qStem, opts, synList, hasWild, allowPrefix);
                if (!res.matched)
                    continue;
                termIsExact = res.isExact;
            }
            if (termIsExact)
                docHasExact = true;
            spans.push({ startOrd: tok.ordinal, endOrd: tok.ordinal, field: tok.field });
            hits.push({ ordinal: tok.ordinal, field: tok.field, termWeight });
        }
        return { matched: hits.length > 0, spans, hits, matchIsExact: docHasExact };
    }
    matchPhraseInDoc(doc, node, opts, scopeField, termWeight) {
        const phraseTerms = node.terms;
        if (!phraseTerms || phraseTerms.length === 0) {
            return { matched: false, spans: [], hits: [], matchIsExact: false };
        }
        let startIdx = 0;
        let endIdx = phraseTerms.length - 1;
        let needFirst = false;
        let needLast = false;
        if (phraseTerms[startIdx].trim().toLowerCase() === 'xfirstword') {
            needFirst = true;
            startIdx++;
        }
        if (endIdx >= startIdx && phraseTerms[endIdx].trim().toLowerCase() === 'xlastword') {
            needLast = true;
            endIdx--;
        }
        const pCount = endIdx - startIdx + 1;
        if (pCount <= 0 || doc.tokenCount < pCount) {
            return { matched: false, spans: [], hits: [], matchIsExact: false };
        }
        const qExacts = [];
        const qFolded = [];
        const qStems = [];
        const hasWilds = [];
        const allowPrefs = [];
        const synLists = [];
        for (let j = 0; j < pCount; j++) {
            const tRaw = phraseTerms[startIdx + j].trim();
            const qf = dtFoldWord(tRaw);
            const hw = qf.includes('*') || qf.includes('?');
            qExacts.push(dtLowerKeepAccents(tRaw));
            qFolded.push(qf);
            hasWilds.push(hw);
            allowPrefs.push(node.termAllowPrefix.length === phraseTerms.length && node.termAllowPrefix[startIdx + j]);
            qStems.push(dtStemPortuguese(qf));
            synLists.push(opts.usarSinonimos && !hw ? dtExpandSynonyms(qf) : null);
        }
        const spans = [];
        const hits = [];
        let docHasExact = false;
        for (let i = 0; i <= doc.tokenCount - pCount; i++) {
            const firstTok = doc.tokens[i];
            if (scopeField !== 'any' && firstTok.field !== scopeField)
                continue;
            if (needFirst && !firstTok.isFieldFirst)
                continue;
            if (needLast && !doc.tokens[i + pCount - 1].isFieldLast)
                continue;
            let allMatch = true;
            let occurExact = true;
            for (let j = 0; j < pCount; j++) {
                const curTok = doc.tokens[i + j];
                if (!curTok) {
                    allMatch = false;
                    break;
                }
                const expectedOrd = firstTok.ordinal + j;
                if (curTok.ordinal !== expectedOrd || (scopeField !== 'any' && curTok.field !== scopeField)) {
                    allMatch = false;
                    break;
                }
                const m = matchTokenCoreEx(curTok.exactLower, curTok.folded, qExacts[j], qFolded[j], qStems[j], opts, synLists[j], hasWilds[j], allowPrefs[j]);
                if (!m.matched) {
                    allMatch = false;
                    break;
                }
                if (!m.isExact)
                    occurExact = false;
            }
            if (allMatch) {
                if (occurExact)
                    docHasExact = true;
                spans.push({
                    startOrd: firstTok.ordinal,
                    endOrd: doc.tokens[i + pCount - 1].ordinal,
                    field: firstTok.field,
                });
                for (let k = 0; k < pCount; k++) {
                    hits.push({
                        ordinal: doc.tokens[i + k].ordinal,
                        field: doc.tokens[i + k].field,
                        termWeight,
                    });
                }
            }
        }
        return { matched: spans.length > 0, spans, hits, matchIsExact: docHasExact };
    }
    evalNode(doc, node, opts, scopeField) {
        if (!node) {
            return { matched: true, spans: [], hits: [], treeScore: 1.0 };
        }
        switch (node.kind) {
            case 'matchAll':
                return { matched: true, spans: [], hits: [], treeScore: 1.0 };
            case 'term': {
                const res = this.matchSingleTermInDoc(doc, node.text, opts, scopeField, node.termWeight, node.allowPrefix);
                if (!res.matched)
                    return { matched: false, spans: [], hits: [], treeScore: 0 };
                const termBoost = node.termWeight > 1 ? Math.min(25, node.termWeight * node.termWeight) : 1.0;
                const treeScore = res.matchIsExact ? termBoost : termBoost * 0.25;
                return { matched: true, spans: res.spans, hits: res.hits, treeScore };
            }
            case 'phrase': {
                const res = this.matchPhraseInDoc(doc, node, opts, scopeField, node.termWeight);
                if (!res.matched)
                    return { matched: false, spans: [], hits: [], treeScore: 0 };
                const termBoost = node.termWeight > 1 ? Math.min(25, node.termWeight * node.termWeight) : 1.0;
                let treeScore = termBoost * (1.0 + 0.35 * Math.max(0, node.terms.length - 1));
                if (!res.matchIsExact)
                    treeScore *= 0.25;
                return { matched: true, spans: res.spans, hits: res.hits, treeScore };
            }
            case 'firstWord':
            case 'lastWord': {
                const wantFirst = node.kind === 'firstWord';
                const spans = [];
                const hits = [];
                for (const tok of doc.tokens) {
                    if (scopeField !== 'any' && tok.field !== scopeField)
                        continue;
                    if ((wantFirst && tok.isFieldFirst) || (!wantFirst && tok.isFieldLast)) {
                        const adjOrd = wantFirst ? tok.ordinal - 1 : tok.ordinal + 1;
                        spans.push({ startOrd: adjOrd, endOrd: adjOrd, field: tok.field });
                        hits.push({ ordinal: tok.ordinal, field: tok.field, termWeight: 1 });
                    }
                }
                return {
                    matched: spans.length > 0,
                    spans,
                    hits,
                    treeScore: spans.length > 0 ? 1.0 : 0,
                };
            }
            case 'fieldFilter': {
                if (scopeField !== 'any' && scopeField !== node.fieldFilter) {
                    return { matched: false, spans: [], hits: [], treeScore: 0 };
                }
                return this.evalNode(doc, node.left, opts, node.fieldFilter);
            }
            case 'not': {
                const l = this.evalNode(doc, node.left, opts, scopeField);
                return {
                    matched: !l.matched,
                    spans: [],
                    hits: [],
                    treeScore: !l.matched ? 1.0 : 0,
                };
            }
            case 'and': {
                const l = this.evalNode(doc, node.left, opts, scopeField);
                if (!l.matched)
                    return { matched: false, spans: [], hits: [], treeScore: 0 };
                const r = this.evalNode(doc, node.right, opts, scopeField);
                if (!r.matched)
                    return { matched: false, spans: [], hits: [], treeScore: 0 };
                return {
                    matched: true,
                    spans: [...l.spans, ...r.spans],
                    hits: [...l.hits, ...r.hits],
                    treeScore: l.treeScore + r.treeScore,
                };
            }
            case 'andNot': {
                const l = this.evalNode(doc, node.left, opts, scopeField);
                if (!l.matched)
                    return { matched: false, spans: [], hits: [], treeScore: 0 };
                const r = this.evalNode(doc, node.right, opts, scopeField);
                if (r.matched)
                    return { matched: false, spans: [], hits: [], treeScore: 0 };
                return l;
            }
            case 'or': {
                const l = this.evalNode(doc, node.left, opts, scopeField);
                const r = this.evalNode(doc, node.right, opts, scopeField);
                if (!l.matched && !r.matched)
                    return { matched: false, spans: [], hits: [], treeScore: 0 };
                const spans = [];
                const hits = [];
                let treeScore = 0;
                if (l.matched) {
                    spans.push(...l.spans);
                    hits.push(...l.hits);
                    treeScore += l.treeScore;
                }
                if (r.matched) {
                    spans.push(...r.spans);
                    hits.push(...r.hits);
                    treeScore += r.treeScore;
                }
                return { matched: true, spans, hits, treeScore };
            }
            case 'within':
            case 'pre': {
                const l = this.evalNode(doc, node.left, opts, scopeField);
                if (!l.matched)
                    return { matched: false, spans: [], hits: [], treeScore: 0 };
                const r = this.evalNode(doc, node.right, opts, scopeField);
                if (!r.matched)
                    return { matched: false, spans: [], hits: [], treeScore: 0 };
                const spans = [];
                const hits = [];
                const isPre = node.kind === 'pre';
                for (const ls of l.spans) {
                    for (const rs of r.spans) {
                        let dist = 0;
                        if (isPre) {
                            dist = rs.startOrd - ls.endOrd;
                        }
                        else if (rs.startOrd > ls.endOrd) {
                            dist = rs.startOrd - ls.endOrd;
                        }
                        else if (ls.startOrd > rs.endOrd) {
                            dist = ls.startOrd - rs.endOrd;
                        }
                        if (dist > 0 && dist <= node.proxDist) {
                            spans.push({
                                startOrd: isPre ? ls.startOrd : Math.min(ls.startOrd, rs.startOrd),
                                endOrd: isPre ? rs.endOrd : Math.max(ls.endOrd, rs.endOrd),
                                field: ls.field,
                            });
                            for (const lh of l.hits) {
                                if (lh.ordinal >= ls.startOrd && lh.ordinal <= ls.endOrd)
                                    hits.push(lh);
                            }
                            for (const rh of r.hits) {
                                if (rh.ordinal >= rs.startOrd && rh.ordinal <= rs.endOrd)
                                    hits.push(rh);
                            }
                        }
                    }
                }
                return {
                    matched: spans.length > 0,
                    spans,
                    hits,
                    treeScore: spans.length > 0 ? l.treeScore + r.treeScore : 0,
                };
            }
            case 'notWithin': {
                const l = this.evalNode(doc, node.left, opts, scopeField);
                if (!l.matched)
                    return { matched: false, spans: [], hits: [], treeScore: 0 };
                const r = this.evalNode(doc, node.right, opts, scopeField);
                if (!r.matched)
                    return l;
                const spans = [];
                const hits = [];
                for (const ls of l.spans) {
                    let hasNearby = false;
                    for (const rs of r.spans) {
                        let dist = 0;
                        if (rs.startOrd > ls.endOrd)
                            dist = rs.startOrd - ls.endOrd;
                        else if (ls.startOrd > rs.endOrd)
                            dist = ls.startOrd - rs.endOrd;
                        if (dist <= node.proxDist) {
                            hasNearby = true;
                            break;
                        }
                    }
                    if (!hasNearby) {
                        spans.push(ls);
                        for (const lh of l.hits) {
                            if (lh.ordinal >= ls.startOrd && lh.ordinal <= ls.endOrd)
                                hits.push(lh);
                        }
                    }
                }
                return {
                    matched: spans.length > 0,
                    spans,
                    hits,
                    treeScore: spans.length > 0 ? l.treeScore : 0,
                };
            }
        }
    }
    computeRawScore(doc, hits, baseTreeScore, useCluster) {
        const dedup = sortAndDeduplicateHits(hits);
        if (dedup.length === 0) {
            return {
                rawScore: baseTreeScore / Math.sqrt(Math.max(1.0, doc.totalWordCount)),
                dedupHits: dedup,
            };
        }
        let clusterSum = 0.0;
        let streak = 0;
        let prevPos = -1000;
        let prevDist = 0;
        for (let i = 0; i < dedup.length; i++) {
            const h = dedup[i];
            const pos = h.ordinal;
            let posWeight;
            if (pos < 64)
                posWeight = 81 - pos;
            else if (pos < 256)
                posWeight = 15 - Math.floor((pos - 64) / 19);
            else if (pos < 1024)
                posWeight = 4;
            else if (pos < 10000)
                posWeight = 2;
            else
                posWeight = 1;
            if (posWeight < 1)
                posWeight = 1;
            let bonus = 1;
            if (i > 0 && useCluster) {
                const dist = Math.abs(pos - prevPos);
                if (dist <= 5) {
                    streak++;
                    if (dist === 1)
                        bonus = prevDist === 1 ? 12 : 6;
                    else if (dist === 2)
                        bonus = 2;
                    else if (dist <= 4)
                        bonus = 1;
                    else
                        bonus = 0;
                    prevDist = dist;
                }
                else {
                    streak = 0;
                    prevDist = 0;
                    bonus = 1;
                }
            }
            else {
                streak = 0;
                prevDist = 0;
                bonus = 1;
            }
            const fieldMult = fieldScoreWeight(h.field);
            const termBoost = h.termWeight > 1 ? Math.min(25, h.termWeight * h.termWeight) : 1.0;
            const clusterWeight = (bonus + 2 * streak) * fieldMult * Math.sqrt(termBoost);
            clusterSum += clusterWeight * posWeight;
            prevPos = pos;
        }
        const rawScore = (baseTreeScore / Math.sqrt(Math.max(1.0, doc.totalWordCount))) *
            Math.sqrt(Math.max(1.0, clusterSum));
        return { rawScore, dedupHits: dedup };
    }
    search(queryText, opts, pastasPermitidas) {
        const parser = new DtQueryParser();
        const { root, error: parseError } = parser.parse(queryText, opts.mode);
        this.annotateQueryPrefixes(root, queryText);
        const pastaSet = pastasPermitidas && pastasPermitidas.length > 0 ? new Set(pastasPermitidas) : null;
        const results = [];
        let totalHitsAll = 0;
        let minRaw = 0;
        let maxRaw = 0;
        for (const doc of this.docs) {
            if (pastaSet && !pastaSet.has(doc.pasta))
                continue;
            const ev = this.evalNode(doc, root, opts, opts.fieldScope);
            if (ev.matched) {
                const { rawScore, dedupHits } = this.computeRawScore(doc, ev.hits, ev.treeScore, true);
                const hitsCount = dedupHits.length;
                const bestOrdinal = hitsCount > 0 ? dedupHits[0].ordinal : 0;
                const snippet = hitsCount > 0 ? buildSnippetAroundOrdinal(doc, bestOrdinal) : '';
                results.push({
                    id: doc.idHino,
                    numero: doc.numero,
                    titulo: doc.titulo,
                    autor: doc.autor,
                    pasta: doc.pasta,
                    categoria: doc.categoria,
                    scorePercent: 100,
                    hitsCount,
                    rawScore,
                    bestOrdinal,
                    snippet,
                });
                if (results.length === 1) {
                    minRaw = rawScore;
                    maxRaw = rawScore;
                }
                else {
                    if (rawScore < minRaw)
                        minRaw = rawScore;
                    if (rawScore > maxRaw)
                        maxRaw = rawScore;
                }
                totalHitsAll += hitsCount;
            }
        }
        if (results.length > 0) {
            const minBase = Math.min(0.0, minRaw);
            const denom = maxRaw - minBase + 1.0;
            for (const item of results) {
                let pct = denom <= 0.0 ? 100 : Math.trunc(((item.rawScore - minBase + 1.0) * 100.0) / denom);
                if (pct < 1)
                    pct = 1;
                if (pct > 100)
                    pct = 100;
                item.scorePercent = pct;
            }
            if (results.length > 1) {
                results.sort((a, b) => compareResults(a, b, opts.sortMode));
            }
        }
        return { results, totalHitsAll, parseError };
    }
    getWordFrequencies(pastasPermitidas, filtroPrefixo, maxItens, ignorarStopWordsCurtas) {
        if (this.docs.length === 0)
            return [];
        const pastaSet = pastasPermitidas && pastasPermitidas.length > 0 ? new Set(pastasPermitidas) : null;
        const docMask = pastaSet ? this.docs.map((d) => pastaSet.has(d.pasta)) : null;
        const foldPrefix = dtFoldWord((filtroPrefixo || '').trim());
        const freqs = [];
        for (const entry of this.words.values()) {
            const w = entry.foldedWord;
            if (!w)
                continue;
            if (foldPrefix && !w.startsWith(foldPrefix))
                continue;
            if (ignorarStopWordsCurtas && (w.length < 2 || PT_STOP_WORDS.has(w)))
                continue;
            let sumFreq = 0;
            let sumDocs = 0;
            if (!docMask) {
                sumFreq = entry.totalCount;
                sumDocs = entry.postings.length;
            }
            else {
                for (const post of entry.postings) {
                    if (docMask[post.docIndex]) {
                        sumFreq += post.freq;
                        sumDocs++;
                    }
                }
            }
            if (sumFreq > 0) {
                freqs.push({ word: w, totalCount: sumFreq, docCount: sumDocs });
            }
        }
        freqs.sort((a, b) => b.totalCount !== a.totalCount ? b.totalCount - a.totalCount : a.word.localeCompare(b.word));
        if (maxItens > 0 && freqs.length > maxItens) {
            return freqs.slice(0, maxItens);
        }
        return freqs;
    }
    hasWordWithPrefix(foldedPrefix) {
        if (!foldedPrefix)
            return false;
        for (const w of this.words.keys()) {
            if (w.length > foldedPrefix.length && w.startsWith(foldedPrefix)) {
                return true;
            }
        }
        return false;
    }
    extractHighlightTokens(queryText, opts) {
        const clean = (queryText || '').trim();
        if (!clean)
            return [];
        const parser = new DtQueryParser();
        const { root } = parser.parse(clean, opts.mode);
        this.annotateQueryPrefixes(root, clean);
        const out = [];
        const seen = new Set();
        const maybeAddTerm = (raw, canPref) => {
            const rawTerm = raw.trim();
            const lowerT = rawTerm.toLowerCase();
            if (!rawTerm || lowerT === 'xfirstword' || lowerT === 'xlastword')
                return;
            const qFold = dtFoldWord(rawTerm);
            const shouldAppendStar = canPref &&
                qFold.length >= 3 &&
                !qFold.includes('*') &&
                !qFold.includes('?') &&
                !this.words.has(qFold) &&
                (opts.fuzziness <= 0 || this.hasWordWithPrefix(qFold));
            const emitTok = shouldAppendStar ? `${rawTerm}*` : raw;
            if (!seen.has(emitTok)) {
                seen.add(emitTok);
                out.push(emitTok);
            }
        };
        const collect = (node) => {
            if (!node)
                return;
            if (node.kind === 'term') {
                maybeAddTerm(node.text, node.allowPrefix);
            }
            else if (node.kind === 'phrase') {
                for (let i = 0; i < node.terms.length; i++) {
                    const canPref = node.termAllowPrefix.length === node.terms.length && node.termAllowPrefix[i];
                    maybeAddTerm(node.terms[i], canPref);
                }
            }
            else if (node.kind === 'and' ||
                node.kind === 'or' ||
                node.kind === 'within' ||
                node.kind === 'pre' ||
                node.kind === 'notWithin' ||
                node.kind === 'andNot' ||
                node.kind === 'fieldFilter') {
                collect(node.left);
                if (node.kind !== 'andNot' &&
                    node.kind !== 'notWithin' &&
                    node.kind !== 'fieldFilter') {
                    collect(node.right);
                }
            }
        };
        collect(root);
        return out;
    }
}
const sharedIndex = new DtSearchIndex();
let cachedSignature = '';
let cachedPastas = [];
let lastSigCheckAt = 0;
let loadingPromise = null;
export function invalidateHinosIndexCache() {
    cachedSignature = '';
    lastSigCheckAt = 0;
}
export async function ensureHinosIndexLoaded(forceReload = false) {
    if (loadingPromise) {
        const idx = await loadingPromise;
        return { index: idx, totalHinarios: cachedPastas.length, reloaded: false };
    }
    const now = Date.now();
    if (!forceReload && sharedIndex.docCount > 0 && now - lastSigCheckAt < 4000) {
        return { index: sharedIndex, totalHinarios: cachedPastas.length, reloaded: false };
    }
    let currentSig = '';
    try {
        const meta = await fbQueryOne(`SELECT COUNT(*) AS TOTAL, COALESCE(MAX(ID_HINO), 0) AS MAX_ID, MAX(DATA_ATUALIZACAO) AS MAX_UPD FROM HINOS`);
        currentSig = `${meta?.TOTAL ?? 0}:${meta?.MAX_ID ?? 0}:${meta?.MAX_UPD ? String(meta.MAX_UPD) : ''}`;
        lastSigCheckAt = now;
    }
    catch {
        currentSig = '';
    }
    if (!forceReload && sharedIndex.docCount > 0 && currentSig && currentSig === cachedSignature) {
        return { index: sharedIndex, totalHinarios: cachedPastas.length, reloaded: false };
    }
    loadingPromise = (async () => {
        try {
            const rows = await fbQuery(`SELECT ID_HINO, NUMERO, TITULO, AUTOR, PASTA, CATEGORIA, CAMINHO_ARQUIVO,
                CAST(SUBSTRING(LETRA_TEXTO FROM 1 FOR 8000) AS VARCHAR(8000)) AS LETRA_TEXTO
         FROM HINOS
         ORDER BY NUMERO, TITULO`);
            sharedIndex.clear();
            const pastaSet = new Set();
            for (const r of rows) {
                const pasta = (r.PASTA || '').trim();
                sharedIndex.addDocument(Number(r.ID_HINO), r.NUMERO || '', r.TITULO || '', r.AUTOR || '', pasta, r.CATEGORIA || '', r.CAMINHO_ARQUIVO || '', r.LETRA_TEXTO || '');
                if (pasta)
                    pastaSet.add(pasta);
            }
            cachedPastas = Array.from(pastaSet).sort((a, b) => a.localeCompare(b));
            cachedSignature = currentSig || `${rows.length}:loaded`;
            lastSigCheckAt = Date.now();
            return sharedIndex;
        }
        finally {
            loadingPromise = null;
        }
    })();
    const idx = await loadingPromise;
    return { index: idx, totalHinarios: cachedPastas.length, reloaded: true };
}
