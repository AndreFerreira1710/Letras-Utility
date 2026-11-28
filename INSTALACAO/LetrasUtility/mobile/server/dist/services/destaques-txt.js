import fsSync from 'node:fs';
import fs from 'node:fs/promises';
import path from 'node:path';
import { env } from '../config/env.js';
function pad2(n) {
    return String(n).padStart(2, '0');
}
function formatDateTimeBR(d) {
    return `${pad2(d.getDate())}/${pad2(d.getMonth() + 1)}/${d.getFullYear()} ${pad2(d.getHours())}:${pad2(d.getMinutes())}:${pad2(d.getSeconds())}`;
}
function sanitizeFileName(titulo) {
    const cleaned = (titulo || 'destaque')
        .trim()
        .replace(/[\\/:*?"<>|]/g, '_')
        .replace(/\s+/g, ' ');
    return cleaned || `destaque_${Date.now()}`;
}
/**
 * Replica dmDados.ExportarDestaqueTXT do Letras Utility Desktop,
 * gerando ou atualizando o arquivo .txt na pasta DESTAQUES.
 */
export async function exportarDestaqueTxt(params) {
    const pasta = env.paths.destaquesDir;
    await fs.mkdir(pasta, { recursive: true });
    let nomeArquivo = (params.arquivoAtual || '').trim();
    if (nomeArquivo) {
        nomeArquivo = path.basename(nomeArquivo);
        if (!path.extname(nomeArquivo)) {
            nomeArquivo += '.txt';
        }
    }
    else {
        const baseName = sanitizeFileName(params.titulo);
        nomeArquivo = `${baseName}.txt`;
        let seq = 2;
        while (fsSync.existsSync(path.join(pasta, nomeArquivo))) {
            nomeArquivo = `${baseName} (${seq}).txt`;
            seq += 1;
        }
    }
    const caminhoCompleto = path.join(pasta, nomeArquivo);
    const linhas = [
        '================================================================================',
        '  IGREJA EVANGÉLICA TABERNÁCULO CRISTÃO - UBERLÂNDIA/MG',
        '  LETRAS UTILITY - DESTAQUES DO CULTO',
        '================================================================================',
        `Título: ${params.titulo}`,
        `Data de Registro: ${formatDateTimeBR(new Date())}`,
        `Pregador / Obreiro: ${params.pregador || ''}`,
        `Operador de Letras: ${params.operadorNome} (${params.operadorUsuario}) [Mobile]`,
        '--------------------------------------------------------------------------------',
        'DESTAQUES E RESUMO DO CULTO:',
        '--------------------------------------------------------------------------------',
        (params.descricao || '').replace(/\r?\n/g, '\r\n'),
        '',
        '================================================================================',
    ];
    await fs.writeFile(caminhoCompleto, linhas.join('\r\n') + '\r\n', 'latin1');
    return nomeArquivo;
}
