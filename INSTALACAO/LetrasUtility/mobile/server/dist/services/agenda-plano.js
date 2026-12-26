import fs from 'node:fs';
import path from 'node:path';
import { env } from '../config/env.js';
import { fbCheckHealth, fbQuery, fbQueryOne } from '../db/firebird.js';
import { colunaExiste } from '../db/schema.js';
import { fetchDesktopState } from './desktop-bridge.js';
/** Tempo previsto e conferencia da agenda, com as regras do desktop (uFormAgendaCulto.pas). */
export const DURACAO_MIN = 10;
export const DURACAO_MAX = 14_400;
const DURACAO_PADRAO = { HINO: 270, BIBLIA: 300, MENSAGEM: 2100, DESTAQUE: 90, MATERIA: 180 };
export async function agendaTemDuracao() {
    return colunaExiste('AGENDA_CULTO', 'DURACAO_SEG');
}
export async function duracaoPadrao(tipo, refId) {
    if (tipo === 'MATERIA' && refId > 0 && (await colunaExiste('MATERIAS', 'DURACAO_SEGUNDOS'))) {
        const m = await fbQueryOne('SELECT COALESCE(DURACAO_SEGUNDOS, 0) AS D FROM MATERIAS WHERE ID_MATERIA = ?', [refId]);
        if (Number(m?.D || 0) > 0)
            return Number(m?.D);
    }
    return DURACAO_PADRAO[tipo] ?? 240;
}
function arquivoExiste(caminho, baseHinos) {
    const limpo = caminho.trim();
    if (!limpo)
        return false;
    const opcoes = path.isAbsolute(limpo)
        ? [limpo]
        : [baseHinos && path.join(baseHinos, limpo), path.join(env.paths.desktopDir, limpo)];
    return opcoes.some((c) => c !== '' && fs.statSync(c, { throwIfNoEntry: false })?.isFile());
}
async function caminhoNoCadastro(tipo, refId) {
    const origem = { HINO: ['HINOS', 'ID_HINO'], MATERIA: ['MATERIAS', 'ID_MATERIA'] }[tipo];
    if (!origem || refId <= 0)
        return '';
    const r = await fbQueryOne(`SELECT FIRST 1 CAMINHO_ARQUIVO FROM ${origem[0]} WHERE ${origem[1]} = ?`, [refId]);
    return (r?.CAMINHO_ARQUIVO || '').trim();
}
async function arquivoIntegro(tipo, refId, refChave) {
    if (['BIBLIA', 'MENSAGEM', 'DESTAQUE'].includes(tipo))
        return true;
    const caminho = refChave || (await caminhoNoCadastro(tipo, refId));
    return arquivoExiste(caminho, tipo === 'HINO' ? env.paths.hinosDir : '');
}
export async function lerAgenda() {
    const temDuracao = await agendaTemDuracao();
    const rows = await fbQuery(`SELECT ID_AGENDA, ORDEM, TIPO_MODULO, TITULO, SUBTITULO, REF_ID, REF_CHAVE, OBSERVACAO, CONCLUIDO, DATA_CRIACAO
            ${temDuracao ? ', DURACAO_SEG' : ''}
     FROM AGENDA_CULTO
     ORDER BY ORDEM, ID_AGENDA`);
    return Promise.all(rows.map(async (a) => {
        const tipo = (a.TIPO_MODULO || 'HINO').trim().toUpperCase();
        const refId = Number(a.REF_ID || 0);
        const refChave = (a.REF_CHAVE || '').trim();
        const definida = Number(a.DURACAO_SEG || 0);
        return {
            id: Number(a.ID_AGENDA),
            ordem: Number(a.ORDEM || 0),
            tipoModulo: tipo,
            titulo: (a.TITULO || '').trim(),
            subtitulo: (a.SUBTITULO || '').trim(),
            refId,
            refChave,
            observacao: (a.OBSERVACAO || '').trim(),
            concluido: (a.CONCLUIDO || '').trim().toUpperCase() === 'S',
            dataCriacao: a.DATA_CRIACAO,
            duracaoSeg: definida > 0 ? definida : await duracaoPadrao(tipo, refId),
            duracaoEstimada: definida <= 0,
            arquivoOk: await arquivoIntegro(tipo, refId, refChave),
        };
    }));
}
/** Conferencia antes do culto. O que depende da tela do computador so da para saber com o desktop aberto. */
export async function verificarCulto() {
    const itens = [];
    const add = (chave, situacao, texto, detalhes) => itens.push({ chave, situacao, texto, detalhes });
    const [banco, desktop] = await Promise.all([fbCheckHealth(), fetchDesktopState()]);
    if (banco.online) {
        const v = await fbQueryOne('SELECT ULTIMA_RELEASE FROM CONTROLE_VERSAO WHERE ID_CONTROLE = 1');
        add('banco', 'ok', `Banco de dados no ar (release ${Number(v?.ULTIMA_RELEASE || 0)})`);
        const agenda = await lerAgenda();
        const ausentes = agenda.filter((a) => !a.arquivoOk);
        if (ausentes.length > 0) {
            add('arquivos', 'falha', `${ausentes.length} item(ns) da agenda sem o arquivo no computador`, ausentes.map((a) => `${agenda.indexOf(a) + 1}. ${a.titulo}`));
        }
        else {
            add('arquivos', 'ok', agenda.length > 0 ? `Arquivos dos ${agenda.length} item(ns) da agenda conferidos` : 'Agenda vazia');
        }
    }
    else {
        add('banco', 'falha', 'Banco de dados fora do ar');
    }
    if (!desktop.online) {
        add('telao', 'aviso', 'Letras Utility fechado no computador: abra o programa para projetar');
        add('audio', 'aviso', 'Áudio não verificado (programa fechado no computador)');
    }
    else {
        add('telao', 'ok', desktop.telaoVisivel ? 'Computador conectado, telão aberto' : 'Computador conectado, telão ainda fechado');
        if (desktop.audioMuted ?? desktop.masterAudioMuted)
            add('audio', 'falha', 'O áudio master está mudo no mixer do estúdio');
        else
            add('audio', 'ok', 'Áudio master liberado');
    }
    if (fs.existsSync(env.paths.wmbSqlite))
        add('indice', 'ok', 'Índice de pesquisa das Mensagens pronto');
    else
        add('indice', 'aviso', 'Índice das Mensagens não encontrado: a pesquisa inteligente não vai funcionar');
    const h = new Date();
    const hoje = `${h.getFullYear()}${String(h.getMonth() + 1).padStart(2, '0')}${String(h.getDate()).padStart(2, '0')}`;
    const backup = path.join(env.paths.desktopDir, 'DATA', 'BACKUPS', `LETRAS_${hoje}.fbk`);
    if (fs.existsSync(`${backup}.zip`) || fs.existsSync(backup))
        add('backup', 'ok', 'Backup de hoje feito');
    else
        add('backup', 'aviso', 'Backup de hoje ainda não foi feito (o programa do computador faz ao abrir)');
    return { pronto: !itens.some((i) => i.situacao === 'falha'), itens };
}
