import fs from 'node:fs';
import fsp from 'node:fs/promises';
import path from 'node:path';
import zlib from 'node:zlib';
import { env } from '../config/env.js';
const MAX_DECK_CACHE = 120;
const deckCache = new Map();
let configCache = null;
async function readAutoSlideFinalEmBranco() {
    const candidates = [
        path.resolve(env.paths.hinosDir, '..', 'LetrasConfig.ini'),
        path.resolve(env.paths.destaquesDir, '..', 'LetrasConfig.ini'),
    ];
    for (const cfgPath of candidates) {
        try {
            const st = await fsp.stat(cfgPath);
            if (!st.isFile())
                continue;
            if (configCache && configCache.path === cfgPath && configCache.mtimeMs === st.mtimeMs) {
                return configCache.autoSlideFinalEmBranco;
            }
            const raw = await fsp.readFile(cfgPath, 'latin1');
            let inSection = false;
            let val = true;
            for (const rawLine of raw.split(/\r?\n/)) {
                const line = rawLine.trim();
                if (!line || line.startsWith(';') || line.startsWith('#'))
                    continue;
                if (line.startsWith('[') && line.endsWith(']')) {
                    inSection = line.slice(1, -1).trim().toUpperCase() === 'HINOS_APRESENTACAO';
                    continue;
                }
                if (inSection) {
                    const eq = line.indexOf('=');
                    if (eq > 0) {
                        const k = line.slice(0, eq).trim().toUpperCase();
                        if (k === 'AUTOSLIDEFINALEMBRANCO') {
                            const v = line.slice(eq + 1).trim().toLowerCase();
                            val = v !== '0' && v !== 'false' && v !== 'nao' && v !== 'no';
                            break;
                        }
                    }
                }
            }
            configCache = { path: cfgPath, mtimeMs: st.mtimeMs, autoSlideFinalEmBranco: val };
            return val;
        }
        catch {
            // try next candidate
        }
    }
    return true;
}
export function resolvePptxPath(caminhoArquivo) {
    const raw = (caminhoArquivo || '').trim();
    if (!raw)
        return null;
    const norm = raw.replace(/[\\/]+/g, path.sep);
    const candidates = [];
    if (path.isAbsolute(raw))
        candidates.push(raw);
    if (path.isAbsolute(norm) && norm !== raw)
        candidates.push(norm);
    candidates.push(path.join(env.paths.hinosDir, norm));
    candidates.push(path.resolve(env.paths.hinosDir, '..', norm));
    if (!path.isAbsolute(norm)) {
        candidates.push(path.resolve(norm));
    }
    for (const c of candidates) {
        try {
            if (fs.existsSync(c) && fs.statSync(c).isFile()) {
                return c;
            }
        }
        catch {
            // ignore invalid path candidate
        }
    }
    return null;
}
function parseZipSlideEntries(buf) {
    const fileSize = buf.length;
    if (fileSize < 22)
        return [];
    const minPos = Math.max(0, fileSize - 65557);
    let eocdOffset = -1;
    for (let i = fileSize - 22; i >= minPos; i--) {
        if (buf[i] === 0x50 &&
            buf[i + 1] === 0x4b &&
            buf[i + 2] === 0x05 &&
            buf[i + 3] === 0x06) {
            eocdOffset = i;
            break;
        }
    }
    if (eocdOffset < 0)
        return [];
    const cdCount = buf.readUInt16LE(eocdOffset + 10);
    const cdSize = buf.readUInt32LE(eocdOffset + 12);
    const cdOffset = buf.readUInt32LE(eocdOffset + 16);
    if (cdCount === 0 || cdSize === 0 || cdOffset + cdSize > fileSize)
        return [];
    const entries = [];
    let pos = cdOffset;
    const endCd = cdOffset + cdSize;
    for (let i = 0; i < cdCount && pos + 46 <= endCd; i++) {
        const sig = buf.readUInt32LE(pos);
        if (sig !== 0x02014b50)
            break;
        const compMethod = buf.readUInt16LE(pos + 10);
        const compSize = buf.readUInt32LE(pos + 20);
        const uncompSize = buf.readUInt32LE(pos + 24);
        const nameLen = buf.readUInt16LE(pos + 28);
        const extraLen = buf.readUInt16LE(pos + 30);
        const commentLen = buf.readUInt16LE(pos + 32);
        const localHeaderOffset = buf.readUInt32LE(pos + 42);
        if (pos + 46 + nameLen > endCd)
            break;
        const entryName = buf.toString('utf8', pos + 46, pos + 46 + nameLen).replace(/\\/g, '/');
        const m = /^ppt\/slides\/slide(\d+)\.xml$/i.exec(entryName);
        if (m) {
            const slideNum = Number.parseInt(m[1], 10);
            if (slideNum > 0) {
                entries.push({
                    slideNum,
                    compMethod,
                    compSize,
                    uncompSize,
                    localHeaderOffset,
                });
            }
        }
        pos += 46 + nameLen + extraLen + commentLen;
    }
    entries.sort((a, b) => a.slideNum - b.slideNum);
    return entries;
}
function extractZipEntryXml(buf, entry) {
    const fileSize = buf.length;
    if (entry.localHeaderOffset + 30 > fileSize)
        return null;
    if (buf.readUInt32LE(entry.localHeaderOffset) !== 0x04034b50)
        return null;
    const localNameLen = buf.readUInt16LE(entry.localHeaderOffset + 26);
    const localExtraLen = buf.readUInt16LE(entry.localHeaderOffset + 28);
    const dataOffset = entry.localHeaderOffset + 30 + localNameLen + localExtraLen;
    if (dataOffset + entry.compSize > fileSize)
        return null;
    if (entry.uncompSize === 0 || entry.compSize === 0) {
        return '';
    }
    const slice = buf.subarray(dataOffset, dataOffset + entry.compSize);
    if (entry.compMethod === 0) {
        return slice.toString('utf8');
    }
    if (entry.compMethod === 8) {
        try {
            return zlib.inflateRawSync(slice).toString('utf8');
        }
        catch {
            return null;
        }
    }
    return null;
}
function decodeXmlEntities(text) {
    if (!text || !text.includes('&'))
        return text;
    return text
        .replace(/&amp;/g, '&')
        .replace(/&lt;/g, '<')
        .replace(/&gt;/g, '>')
        .replace(/&quot;/g, '"')
        .replace(/&apos;/g, "'")
        .replace(/&#39;/g, "'")
        .replace(/&#x([0-9a-fA-F]+);/g, (_m, hex) => {
        const cp = Number.parseInt(hex, 16);
        return Number.isFinite(cp) && cp > 0 ? String.fromCodePoint(cp) : '';
    })
        .replace(/&#(\d+);/g, (_m, dec) => {
        const cp = Number.parseInt(dec, 10);
        return Number.isFinite(cp) && cp > 0 ? String.fromCodePoint(cp) : '';
    });
}
function extractParagraphBlocks(xml) {
    const blocks = [];
    const re = /<a:p(?:\s[^>]*)?>[\s\S]*?<\/a:p>/gi;
    let match;
    while ((match = re.exec(xml)) !== null) {
        blocks.push(match[0]);
    }
    return blocks;
}
function extractParagraphLines(pXml) {
    const out = [];
    const brParts = pXml.split(/<a:br(?:\s[^>]*)?\/>|<a:br(?:\s[^>]*)?>[\s\S]*?<\/a:br>/gi);
    const textRunRe = /<a:t(?:\s[^>]*)?>([\s\S]*?)<\/a:t>/gi;
    for (const seg of brParts) {
        let line = '';
        textRunRe.lastIndex = 0;
        let m;
        while ((m = textRunRe.exec(seg)) !== null) {
            line += m[1];
        }
        const clean = decodeXmlEntities(line).replace(/<[^>]+>/g, '').trim();
        if (clean) {
            out.push(clean);
        }
    }
    return out;
}
function ehSlide1RealCapaXml(xml) {
    let temTexto = false;
    let allCentered = true;
    let hasMeta = false;
    let startsNum = false;
    for (const pXml of extractParagraphBlocks(xml)) {
        const lines = extractParagraphLines(pXml);
        if (lines.length === 0)
            continue;
        if (!temTexto) {
            const l0 = lines[0].trim();
            if (/^\d+\s*[-\u2013\u2014]/.test(l0)) {
                startsNum = true;
            }
            temTexto = true;
        }
        if (!/algn="ctr"/i.test(pXml)) {
            allCentered = false;
        }
        for (const ln of lines) {
            const lu = ln.trim().toUpperCase();
            if (lu.includes('(AUTOR') ||
                lu.includes('AUTOR:') ||
                lu.includes('CANTOR CRIST') ||
                lu.includes('HARPA CRIST') ||
                lu.includes('SALMOS E HINOS')) {
                hasMeta = true;
            }
        }
    }
    if (!temTexto)
        return true;
    if (hasMeta || startsNum)
        return true;
    if (!allCentered)
        return true;
    return false;
}
function parseSlideCapaXml(xml, fallbackTitulo, fallbackAutor) {
    const linesAll = [];
    for (const pXml of extractParagraphBlocks(xml)) {
        linesAll.push(...extractParagraphLines(pXml));
    }
    let title = '';
    let author = '';
    if (linesAll.length > 0) {
        title = linesAll[0];
        for (let i = 1; i < linesAll.length; i++) {
            const ln = linesAll[i].trim();
            if (!ln)
                continue;
            if (ln.toUpperCase().includes('AUTOR') || i === linesAll.length - 1) {
                author = author ? `${author} ${ln}` : ln;
            }
            else {
                title = title ? `${title}\n${ln}` : ln;
            }
        }
    }
    if (!title.trim()) {
        title = fallbackTitulo.trim().toUpperCase();
        author = fallbackAutor.trim() ? `(Autor: ${fallbackAutor.trim()})` : '(Autor: Desconhecido)';
    }
    const lines = [];
    if (title.trim())
        lines.push(...title.split('\n').map((l) => l.trim()).filter(Boolean));
    if (author.trim())
        lines.push(author.trim());
    return {
        slideNumber: 1,
        kind: 'capa',
        blocoNumero: 0,
        text: title.trim(),
        lines,
        title: title.trim(),
        author: author.trim(),
    };
}
const CORO_HEX_RE = /val="(FFFF00|FEE12B|FFE500|FFD700|FFC000|FFCC00)"/i;
function parseSlideLetraXml(xml, slideNumber) {
    const lines = [];
    let isCoro = false;
    for (const pXml of extractParagraphBlocks(xml)) {
        if (CORO_HEX_RE.test(pXml)) {
            isCoro = true;
        }
        lines.push(...extractParagraphLines(pXml));
    }
    if (lines.length === 0) {
        return {
            slideNumber,
            kind: 'blank',
            blocoNumero: 0,
            text: '',
            lines: [],
        };
    }
    const joined = lines.join(' ').trim();
    if (joined.length >= 2 && joined.startsWith('*') && joined.endsWith('*')) {
        isCoro = true;
    }
    return {
        slideNumber,
        kind: isCoro ? 'coro' : 'estrofe',
        blocoNumero: 0,
        text: lines.join('\n'),
        lines,
    };
}
function numerarEstrofesSequenciais(slides) {
    let estrofeAtual = 0;
    let emCoro = true;
    for (const s of slides) {
        if (s.kind === 'estrofe') {
            if (emCoro || estrofeAtual === 0) {
                estrofeAtual += 1;
                emCoro = false;
            }
            s.blocoNumero = estrofeAtual;
        }
        else if (s.kind === 'coro') {
            s.blocoNumero = 0;
            emCoro = true;
        }
        else {
            s.blocoNumero = 0;
        }
    }
}
function formatSlideLabel(kind, blocoNumero) {
    switch (kind) {
        case 'capa':
            return 'CAPA';
        case 'coro':
            return 'CORO';
        case 'blank':
            return 'FINAL VAZIO';
        case 'estrofe':
            return blocoNumero > 0 ? `${blocoNumero}ª ESTROFE` : 'ESTROFE';
    }
}
function finalizeSlides(rawSlides, autoSlideFinalEmBranco) {
    numerarEstrofesSequenciais(rawSlides);
    if (autoSlideFinalEmBranco &&
        rawSlides.length > 0 &&
        rawSlides[rawSlides.length - 1].kind !== 'blank') {
        rawSlides.push({
            slideNumber: rawSlides.length + 1,
            kind: 'blank',
            blocoNumero: 0,
            text: '',
            lines: [],
        });
    }
    const slides = rawSlides.map((s, idx) => ({
        ...s,
        idx,
        label: formatSlideLabel(s.kind, s.blocoNumero),
    }));
    return {
        source: 'pptx',
        hasCapa: slides.length > 0 && slides[0].kind === 'capa',
        slides,
    };
}
export function buildFallbackDeck(titulo, autor, letraTexto, autoSlideFinalEmBranco = true) {
    const rawSlides = [];
    const titCapa = (titulo || '').trim().toUpperCase();
    const autCapa = (autor || '').trim() ? `(Autor: ${(autor || '').trim()})` : '(Autor: Desconhecido)';
    rawSlides.push({
        slideNumber: 1,
        kind: 'capa',
        blocoNumero: 0,
        text: titCapa,
        lines: autCapa ? [titCapa, autCapa].filter(Boolean) : [titCapa].filter(Boolean),
        title: titCapa,
        author: autCapa,
    });
    const cleanLetra = (letraTexto || '').replace(/\r\n/g, '\n').trim();
    const pushBlock = (rawLines, forceCoro = null) => {
        const outLines = [];
        let isCoro = forceCoro ?? true;
        for (const raw of rawLines) {
            const t = raw.trim();
            if (!t)
                continue;
            const wrapped = t.startsWith('*') && t.endsWith('*') && t.length >= 2;
            if (forceCoro === null && !wrapped) {
                isCoro = false;
            }
            const clean = wrapped ? t.slice(1, -1).trim() : t;
            if (clean)
                outLines.push(clean);
        }
        if (outLines.length === 0)
            return;
        rawSlides.push({
            slideNumber: rawSlides.length + 1,
            kind: isCoro ? 'coro' : 'estrofe',
            blocoNumero: 0,
            text: outLines.join('\n'),
            lines: outLines,
        });
    };
    if (cleanLetra.includes('\x01')) {
        for (const part of cleanLetra.split('\x01')) {
            const t = part.trim();
            if (!t)
                continue;
            const wrapped = t.startsWith('*') && t.endsWith('*') && t.length >= 2;
            pushBlock([t], wrapped);
        }
    }
    else if (/\n\s*\n/.test(cleanLetra)) {
        for (const block of cleanLetra.split(/\n\s*\n+/)) {
            const blockLines = block.split('\n').map((l) => l.trim()).filter(Boolean);
            if (blockLines.length > 0) {
                pushBlock(blockLines, null);
            }
        }
    }
    else if (cleanLetra) {
        // Formato index_hinos.py sem linhas em branco: cada linha equivale a 1 slide individual
        for (const rawLine of cleanLetra.split('\n')) {
            const t = rawLine.trim();
            if (!t)
                continue;
            const wrapped = t.startsWith('*') && t.endsWith('*') && t.length >= 2;
            pushBlock([t], wrapped);
        }
    }
    const res = finalizeSlides(rawSlides, autoSlideFinalEmBranco);
    return {
        ...res,
        source: 'fallback',
    };
}
export async function loadHinoDeck(opts) {
    const autoBlank = await readAutoSlideFinalEmBranco();
    const resolvedPath = resolvePptxPath(opts.caminhoArquivo);
    if (resolvedPath) {
        try {
            const st = await fsp.stat(resolvedPath);
            const cacheKey = resolvedPath;
            const sig = `${st.mtimeMs}:${st.size}:${autoBlank ? 1 : 0}`;
            const cached = deckCache.get(cacheKey);
            if (cached && cached.sig === sig) {
                return cached.result;
            }
            const buf = await fsp.readFile(resolvedPath);
            const slideEntries = parseZipSlideEntries(buf);
            if (slideEntries.length > 0) {
                const rawSlides = [];
                for (let i = 0; i < slideEntries.length; i++) {
                    const entry = slideEntries[i];
                    if (entry.compSize <= 0 && entry.uncompSize > 0)
                        continue;
                    const xml = extractZipEntryXml(buf, entry);
                    if (xml === null)
                        continue;
                    if (i === 0 && slideEntries.length > 1 && ehSlide1RealCapaXml(xml)) {
                        rawSlides.push(parseSlideCapaXml(xml, opts.titulo, opts.autor || ''));
                    }
                    else {
                        rawSlides.push(parseSlideLetraXml(xml, entry.slideNum));
                    }
                }
                if (rawSlides.length > 0) {
                    const result = finalizeSlides(rawSlides, autoBlank);
                    if (deckCache.size >= MAX_DECK_CACHE) {
                        const firstKey = deckCache.keys().next().value;
                        if (firstKey)
                            deckCache.delete(firstKey);
                    }
                    deckCache.set(cacheKey, { sig, result });
                    return result;
                }
            }
        }
        catch {
            // fallback to LETRA_TEXTO below
        }
    }
    return buildFallbackDeck(opts.titulo, opts.autor || '', opts.letra, autoBlank);
}
