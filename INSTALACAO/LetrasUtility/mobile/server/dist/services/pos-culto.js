/**
 * Pos-Culto (mesma saida do desktop, uFormHistoricoCulto.pas): a partir do historico de um culto,
 * gera os capitulos do YouTube, o boletim do WhatsApp e o .bat que corta o video com o ffmpeg.
 */
const dois = (n) => String(n).padStart(2, '0');
function chave(e) {
    const t = e.titulo.trim().toUpperCase();
    if (e.modulo === 'HINO')
        return `HINO|${e.refId}|${t}`;
    if (e.modulo === 'MENSAGEM')
        return `MSG|${e.refId}|${t.split('(§')[0].trim() || t}`;
    if (e.modulo === 'BIBLIA')
        return `BIB|${t.split(':')[0].trim() || t}`;
    return `${e.modulo}|${t}`;
}
/** Slides seguidos do mesmo hino, capitulo ou mensagem contam uma vez so. */
export function semRepeticaoSeguida(eventos) {
    const ordem = [...eventos].sort((a, b) => a.dataHora.getTime() - b.dataHora.getTime());
    return ordem.filter((e, i) => i === 0 || chave(e) !== chave(ordem[i - 1]));
}
/** 'HH:mm' ou 'HH:mm:ss' no dia de `base`; texto invalido devolve a propria base. */
export function lerHoraInicio(base, texto) {
    const m = /^\s*(\d{1,2}):(\d{1,2})(?::(\d{1,2}))?\s*$/.exec(texto);
    if (!m)
        return base;
    const [h, min, s] = [Number(m[1]), Number(m[2]), Number(m[3] || 0)];
    if (h > 23 || min > 59 || s > 59)
        return base;
    return new Date(base.getFullYear(), base.getMonth(), base.getDate(), h, min, s);
}
function tempo(seg, sempreHora) {
    const h = Math.floor(seg / 3600);
    const resto = `${dois(Math.floor((seg % 3600) / 60))}:${dois(seg % 60)}`;
    if (sempreHora)
        return `${dois(h)}:${resto}`;
    return h > 0 ? `${h}:${resto}` : resto;
}
function nomeDoCorte(titulo) {
    return titulo.replace(/ /g, '_').replace(/[^A-Za-z0-9_-]/g, '').replace(/_{2,}/g, '_').slice(0, 42) || 'Corte';
}
const PREFIXO = {
    HINO: 'Louvor: ',
    BIBLIA: 'Leitura Bíblica: ',
    MENSAGEM: 'Mensagem: ',
    DESTAQUE: 'Destaque: ',
};
const SECOES = [
    ['HINO', '*Louvores Entoados:*'],
    ['BIBLIA', '*Escrituras Lidas:*'],
    ['MENSAGEM', '*Citações / Mensagem:*'],
    ['DESTAQUE', '*Destaques da Palavra:*'],
];
export function gerarPosCulto(todos, opts = {}) {
    const eventos = semRepeticaoSeguida(todos);
    if (eventos.length === 0)
        return null;
    const base = eventos[0].dataHora;
    const inicio = lerHoraInicio(base, opts.horaInicio || '');
    const partes = [String(base.getFullYear()), dois(base.getMonth() + 1), dois(base.getDate())];
    const data = [...partes].reverse().join('/');
    const nomeCulto = eventos.find((e) => e.nomeCulto.trim())?.nomeCulto.trim() || 'Culto';
    const seg = eventos.map((e) => Math.round((e.dataHora.getTime() - inicio.getTime()) / 1000));
    const youtube = [`00:00 Abertura - ${nomeCulto} (${data})`];
    eventos.forEach((e, i) => {
        if (seg[i] >= 5)
            youtube.push(`${tempo(seg[i], false)} ${PREFIXO[e.modulo] || ''}${e.titulo}`);
    });
    const whatsapp = [`*RESUMO DO CULTO - ${data}*`, `_${nomeCulto}_`, ''];
    for (const [modulo, cabecalho] of SECOES) {
        const titulos = new Set(eventos.filter((e) => e.modulo === modulo).map((e) => e.titulo));
        if (titulos.size > 0)
            whatsapp.push(cabecalho, ...[...titulos].map((t) => `- ${t}`), '');
    }
    whatsapp.push('_Gerado automaticamente pelo Letras Utility_');
    // vai para dentro de um .bat: aspas, % e quebras de linha mudariam o comando
    const limpo = (s) => s.replace(/["%\r\n]/g, '').trim();
    const cortes = [
        '@echo off',
        'chcp 65001 >nul',
        'REM Script de Cortes Sem Re-encode (-c copy) - Letras Utility',
        `set "FFMPEG=${limpo(opts.ffmpeg || '') || 'ffmpeg'}"`,
        `set "SRC=${limpo(opts.video || '') || `Culto_${partes.join('')}.mp4`}"`,
        'if not exist "CORTES" mkdir "CORTES"',
        '',
        ...eventos.map((e, i) => {
            const ini = Math.max(0, seg[i]);
            const fim = i + 1 < eventos.length ? Math.max(ini + 30, seg[i + 1]) : ini + 240;
            const dur = Math.min(1800, Math.max(30, fim - ini));
            return `"%FFMPEG%" -y -ss ${tempo(ini, true)} -i "%SRC%" -t ${dur} -c copy "CORTES\\${dois(i + 1)}_${nomeDoCorte(e.titulo)}.mp4"`;
        }),
        '',
        'echo Cortes finalizados na pasta CORTES\\',
        'pause',
    ];
    const sufixo = partes.join('_');
    return {
        nomeCulto,
        data: partes.join('-'),
        horaInicio: `${dois(inicio.getHours())}:${dois(inicio.getMinutes())}:${dois(inicio.getSeconds())}`,
        totalEventos: eventos.length,
        youtube: youtube.join('\r\n'),
        whatsapp: whatsapp.join('\r\n'),
        cortes: cortes.join('\r\n') + '\r\n',
        arquivos: {
            youtube: `Capitulos_YouTube_${sufixo}.txt`,
            whatsapp: `Boletim_WhatsApp_${sufixo}.txt`,
            cortes: `Cortes_Culto_${sufixo}.bat`,
        },
    };
}
