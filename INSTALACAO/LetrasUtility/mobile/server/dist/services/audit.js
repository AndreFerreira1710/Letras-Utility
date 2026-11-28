import { fbExecute, fbNextId, fbQuery } from '../db/firebird.js';
function parseHHMMToMinutes(hhmm, fallback) {
    const m = /^(\d{1,2}):(\d{2})/.exec((hhmm || '').trim());
    if (!m)
        return fallback;
    return Number(m[1]) * 60 + Number(m[2]);
}
async function classificarHorarioCulto(agora) {
    try {
        // Delphi DayOfWeek: 1 = Domingo .. 7 = Sabado (JS getDay(): 0 = Domingo .. 6 = Sabado)
        const diaDelphi = agora.getDay() + 1;
        const minAtual = agora.getHours() * 60 + agora.getMinutes();
        const slots = await fbQuery(`SELECT ID_CULTO, DIA_SEMANA, TURNO, NOME_CULTO, ATIVO, HORA_INICIO, HORA_FIM, TOLERANCIA_MIN
       FROM CULTOS_SEMANA
       WHERE DIA_SEMANA = ? AND ATIVO = 'S'`, [diaDelphi]);
        for (const s of slots) {
            const tol = Math.max(0, Math.min(120, Number(s.TOLERANCIA_MIN || 30)));
            const ini = parseHHMMToMinutes(s.HORA_INICIO, 19 * 60) - tol;
            const fim = parseHHMMToMinutes(s.HORA_FIM, 21 * 60 + 30) + tol;
            if (minAtual >= ini && minAtual <= fim) {
                return {
                    dentroCulto: 'S',
                    idCultoSemana: Number(s.ID_CULTO),
                    nomeCultoRef: (s.NOME_CULTO || '').trim(),
                };
            }
        }
    }
    catch {
        // ignore classification failures
    }
    return { dentroCulto: 'N', idCultoSemana: null, nomeCultoRef: '' };
}
export async function gravarLogSistema(usuario, modulo, acao, detalhes) {
    try {
        const id = await fbNextId('GEN_LOG_SISTEMA_ID');
        await fbExecute(`INSERT INTO LOG_SISTEMA (ID_LOG, DATA_HORA, USUARIO, MODULO, ACAO, DETALHES)
       VALUES (?, CURRENT_TIMESTAMP, ?, ?, ?, ?)`, [
            id,
            (usuario || 'MOBILE').slice(0, 50),
            (modulo || 'MOBILE').slice(0, 50),
            (acao || '').slice(0, 100),
            detalhes || '',
        ]);
    }
    catch {
        // non-fatal audit failure
    }
}
export async function registrarHistoricoCulto(user, params) {
    try {
        const cls = await classificarHorarioCulto(new Date());
        await fbExecute(`INSERT INTO HISTORICO_CULTO (
         DATA_HORA, USUARIO, OPERADOR_NOME, MODULO, TIPO_ACAO,
         TITULO_RESUMO, DETALHES, CONTEUDO_COMPLETO, REF_ID, REF_CHAVE,
         DENTRO_CULTO, ID_CULTO_SEMANA, NOME_CULTO_REF
       ) VALUES (
         CURRENT_TIMESTAMP, ?, ?, ?, ?,
         ?, ?, ?, ?, ?,
         ?, ?, ?
       )`, [
            (user?.usuario || 'MOBILE').slice(0, 50),
            (user?.nome || 'Operador Mobile').slice(0, 100),
            params.modulo.toUpperCase().slice(0, 20),
            params.tipoAcao.toUpperCase().slice(0, 40),
            (params.tituloResumo || '').slice(0, 200),
            (params.detalhes || '').slice(0, 250),
            params.conteudoCompleto || '',
            params.refId ?? 0,
            (params.refChave || '').slice(0, 250),
            cls.dentroCulto,
            cls.idCultoSemana,
            cls.nomeCultoRef.slice(0, 100),
        ]);
    }
    catch {
        // non-fatal history failure
    }
}
