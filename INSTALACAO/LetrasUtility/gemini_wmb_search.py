# -*- coding: utf-8 -*-
"""
gemini_wmb_search.py
Pesquisa com IA nas mensagens de William M. Branham, chamada pelo Letras Utility
(modo CLI ou daemon persistente). So usa a biblioteca padrao do Python (3.9+).

Como uma pergunta e respondida:
  1. Busca local (sem internet, ~0,1 s): le a referencia biblica da pergunta (II Reis 2,
     Ap 10:7, segundo livro de Reis capitulo dois...) e cruza com o indice das citacoes
     feitas nos sermoes; junta as palavras da pergunta num mesmo trecho, contando tambem
     os paragrafos vizinhos, porque uma historia se espalha por varios deles.
  2. Plano da IA: o Gemini diz O QUE PROCURAR (personagens, lugares, sinonimos, grafias).
     Ele nao responde de memoria e nao cita sermoes.
  3. Avaliacao da IA: o Gemini le os paragrafos REAIS mais promissores, da nota e motivo a
     cada um e escreve o resumo citando so esses. Numero que nao foi enviado e descartado.
Se a IA falhar (cota, internet, chave, modelo desativado), volta o resultado da etapa 1 com
um aviso dizendo o porque. A falha nunca e escondida.
"""

import array
import collections
import ctypes
import hashlib
import json
import math
import os
import queue
import re
import sqlite3
import sys
import threading
import time
import unicodedata
import urllib.error
import urllib.request
from ctypes import wintypes

ROOT_DIR = os.path.dirname(os.path.abspath(__file__))
DATA_DIR = os.path.join(ROOT_DIR, "DATA")
DATA_JSON = os.path.join(DATA_DIR, "mensagens_wmb_completo.json")
DB_PATH = os.path.join(DATA_DIR, "wmb_index.db")
CONFIG_INI = os.path.join(ROOT_DIR, "LetrasConfig.ini")
GEMINI_SEC_ENTROPY = b"LETRAS_GEMINI_SEC_2026"

# Mudou o jeito de pesquisar: aumente, para as respostas antigas do cache nao serem usadas.
VERSAO_MOTOR = "3"
# Mudou o leitor de referencias: aumente, para o indice de citacoes ser refeito.
VERSAO_REFS = "2"

# Modelos em ordem de preferencia (teste de 21/12/2026: o 3.1 responde em 2 a 3 s; o 3.5 e tao
# certeiro quanto, mas mais lento e as vezes sobrecarregado). Na chave gratuita, cada um tem cota
# propria de 15 pedidos por minuto e 500 por dia, e cada pesquisa usa 3. O ultimo
# e o apelido que o Google mantem no "flash-lite" mais novo: se os outros forem desativados, a
# pesquisa continua. Para trocar sem atualizar o programa: LetrasConfig.ini, [GEMINI], ModelosIA=a,b,c
MODELOS = ("gemini-3.1-flash-lite", "gemini-3.5-flash-lite", "gemini-flash-lite-latest")
URL_GEMINI = "https://generativelanguage.googleapis.com/v1beta/models/%s:generateContent"

# O Delphi espera 35 s pelo daemon; a soma dos prazos fica abaixo disso.
PRAZO_PLANO, ESPERA_PLANO = 9.0, 4.0
PRAZO_AVALIACAO, ESPERA_AVALIACAO = 18.0, 5.0

TRECHOS_POR_LEITURA = 40     # a IA le os candidatos em partes, ao mesmo tempo
ESPERA_SEGUNDA_PARTE = 6     # segundos a mais, depois de pronta a primeira
MAX_CANDIDATOS = 80        # paragrafos lidos pela IA em cada pesquisa
MAX_POR_SERMAO = 8         # teto por sermao entre os candidatos
CARACTERES_TRECHO = 380    # tamanho de cada trecho enviado
MAX_RESULTADOS = 25
MAX_RESULTADOS_LOCAL = 15
MAX_RESULTADOS_SERMAO = 3
DIAS_CACHE = 45


# ---------------------------------------------------------------------------
# Chave e configuracao
# ---------------------------------------------------------------------------

class _DATA_BLOB(ctypes.Structure):
    _fields_ = [
        ("cbData", wintypes.DWORD),
        ("pbData", ctypes.POINTER(ctypes.c_ubyte)),
    ]


def _make_blob(raw_bytes):
    buf = (ctypes.c_ubyte * len(raw_bytes)).from_buffer_copy(raw_bytes)
    blob = _DATA_BLOB(len(raw_bytes), ctypes.cast(buf, ctypes.POINTER(ctypes.c_ubyte)))
    return blob, buf


def desproteger_dpapi_windows(valor_hex, entropia_bytes=GEMINI_SEC_ENTROPY):
    """Descriptografa string DPAPI:<HEX> identica a uCriptografia.pas (CryptUnprotectData)."""
    if os.name != "nt" or not valor_hex:
        return ""
    try:
        raw_in = bytes.fromhex(valor_hex.strip())
        if not raw_in:
            return ""
        in_blob, _keep_in = _make_blob(raw_in)
        if entropia_bytes:
            ent_blob, _keep_ent = _make_blob(entropia_bytes)
            p_ent = ctypes.byref(ent_blob)
        else:
            p_ent = None

        out_blob = _DATA_BLOB()
        crypt32 = ctypes.windll.crypt32
        kernel32 = ctypes.windll.kernel32
        CRYPTPROTECT_UI_FORBIDDEN = 0x01
        ok = crypt32.CryptUnprotectData(
            ctypes.byref(in_blob),
            None,
            p_ent,
            None,
            None,
            CRYPTPROTECT_UI_FORBIDDEN,
            ctypes.byref(out_blob),
        )
        if not ok or not out_blob.pbData or out_blob.cbData == 0:
            return ""
        try:
            out_bytes = ctypes.string_at(out_blob.pbData, out_blob.cbData)
            return out_bytes.decode("cp1252", errors="ignore").strip()
        finally:
            kernel32.LocalFree(out_blob.pbData)
    except Exception:
        return ""


def _valores_ini(chaves):
    """Valores nao vazios das chaves pedidas em LetrasConfig.ini, na ordem do arquivo."""
    if not os.path.exists(CONFIG_INI):
        return
    try:
        with open(CONFIG_INI, "r", encoding="cp1252", errors="ignore") as f:
            for linha in f:
                nome, sep, valor = linha.strip().partition("=")
                if sep and nome.strip() in chaves and valor.strip():
                    yield valor.strip()
    except OSError:
        return


def ler_api_key_config():
    k = os.environ.get("GEMINI_API_KEY") or os.environ.get("GOOGLE_API_KEY")
    if k and not k.strip().startswith(("DPAPI:", "ENC:")):
        return k.strip()
    for valor in _valores_ini(("GeminiApiKey", "ApiKey")):
        if valor.startswith("DPAPI:"):
            chave = desproteger_dpapi_windows(valor[6:], GEMINI_SEC_ENTROPY)
            if chave:
                return chave
        elif not valor.startswith("ENC:"):
            return valor
    return ""


def modelos_configurados():
    for valor in _valores_ini(("ModelosIA",)):
        escolhidos = tuple(re.findall(r"[A-Za-z0-9._-]+", valor))
        if escolhidos:
            return escolhidos
    return MODELOS


# ---------------------------------------------------------------------------
# Texto
# ---------------------------------------------------------------------------

_SEM_ACENTO = {"\u00ba": "o", "\u00b0": "o", "\u00aa": "a"}


def normalizar(texto):
    """Minusculas sem acento, um caractere por caractere (as posicoes nao mudam).
    Excecao: 'Jó' continua 'jó', para o livro nao se confundir com 'Jo' (Joao)."""
    saida = []
    for c in texto or "":
        r = _SEM_ACENTO.get(c)
        if r is None:
            r = (unicodedata.normalize("NFD", c.lower()) or c)[:1]
            _SEM_ACENTO[c] = r
        saida.append(r)
    s = "".join(saida)
    if "\u00f3" in texto or "\u00d3" in texto:
        for m in re.finditer(r"\b[Jj][\u00f3\u00d3]\b", texto):
            s = s[:m.start()] + "j\u00f3" + s[m.end():]
    return s


def _palavras(texto):
    return re.findall(r"[a-z0-9]+", normalizar(texto).replace("\u00f3", "o"))


# Palavras que nao ajudam a achar nada
VAZIAS = set(
    "a o os as um uma uns umas de do da dos das em no na nos nas por pelo pela pelos pelas para pra "
    "pro com como que qual quais quando onde aonde quem e ou se mas ele ela eles elas eu voce voces me "
    "te lhe lhes seu sua seus suas meu minha este esta estes estas esse essa esses essas isto isso "
    "aquilo aquele aquela aqueles aquelas ao aos ja nao sim foi era eram ser sao estava estavam estao "
    "teve tem ter tinha ha havia sobre apos depois antes ate entre sem so tambem muito muita pouco bem "
    "mais menos algo tudo todo toda todos todas cada mesmo mesma outro outra la ali aqui num numa dele "
    "dela deles delas nesse nessa neste nesta naquele naquela qualquer porque pois entao vez vezes fez "
    "faz fazer deve devemos pode podem podemos vai vao ir quer quero queria sera seria".split()
)
# Palavras da pergunta que falam da propria pesquisa, nao do assunto procurado
DA_PERGUNTA = set(
    "irmao branham william profeta mensagem mensagens sermao sermoes pregacao pregacoes pregou pregar "
    "prega estudo estudos estudar usou usa usar utilizou utiliza fala falou falar falando falado disse "
    "diz dizer dito conta contou contar explica explicou explicar explicacao ensina ensinou ensino "
    "ensinar cita citou citar citado citacao menciona mencionou mencionar leu ler leitura lido historia "
    "testemunho relato trecho trechos parte partes paragrafo paragrafos passagem passagens texto textos "
    "capitulo versiculo versiculos verso livro biblia escritura encontrar encontro acho achar procuro "
    "procurar pesquisa pesquisar buscar busca mostrar mostre lista liste ocasiao assunto tema "
    "referente respeito significado significa".split()
)


def _radical(palavra):
    """(radical, usar_prefixo) para a busca por prefixo do FTS5: esquilos -> esquil*."""
    if len(palavra) <= 4 or palavra.isdigit():
        return palavra, False
    for fim, volta in (("mente", ""), ("acoes", "a"), ("icoes", "i"), ("acao", "a"), ("icao", "i"),
                       ("oes", ""), ("aes", ""), ("ao", "")):
        if palavra.endswith(fim) and len(palavra) - len(fim) >= 4:
            return palavra[:len(palavra) - len(fim)] + volta, True
    p = palavra[:-1] if palavra.endswith("s") else palavra
    if p.endswith(("ar", "er", "ir")) and len(p) >= 6:
        p = p[:-2]
    elif p.endswith(("ando", "endo", "indo")) and len(p) >= 8:
        p = p[:-4]
    elif p[-1] in "aeiou" and len(p) >= 5:
        p = p[:-1]
    return p, True


def _termo_fts(termo):
    """Termo da busca na sintaxe do FTS5. Expressao vira proximidade: 'rei George' tambem
    acha 'o rei da Inglaterra, George'. Nome proprio nao recebe prefixo."""
    ps = _palavras(termo)
    if not ps:
        return None
    if len(ps) == 1:
        if termo.strip()[:1].isupper():
            return '"%s"' % ps[0]
        rad, prefixo = _radical(ps[0])
        return '"%s"%s' % (rad, "*" if prefixo else "")
    conteudo = [p for p in ps if p not in VAZIAS]
    if not conteudo:
        return None
    if len(conteudo) == 1:
        return '"%s"' % " ".join(ps)
    partes = []
    for p in conteudo[:5]:
        rad, prefixo = _radical(p)
        partes.append('"%s"%s' % (rad, "*" if prefixo and len(rad) >= 4 else ""))
    return "NEAR(%s, 5)" % " ".join(partes)


# O que vale no texto para cada letra digitada: sem acento, qualquer forma dela; com acento, so ela ou
# a crase, que os textos trazem por engano no lugar dos outros acentos (sacerdòcio, capitàes, às e ás)
_VARIANTES = {"a": "[aáàâãä]", "c": "[cç]", "e": "[eéèêë]", "i": "[iíìîï]", "n": "[nñ]", "o": "[oóòôõö]",
              "u": "[uúùûü]", "á": "[áà]", "à": "[àá]", "â": "[âà]", "ã": "[ãà]", "é": "[éè]", "è": "[èé]",
              "ê": "[êè]", "í": "[íì]", "ì": "[ìí]", "ó": "[óò]", "ò": "[òó]", "ô": "[ôò]", "õ": "[õò]",
              "ú": "[úù]", "ù": "[ùú]"}
# O Delphi le um paragrafo por linha, com os campos separados por tabulacao
_PARA_O_DELPHI = {**{c: " " for c in range(32)}, ord("‟"): '"'}


def _sem_acento(palavra):
    return "".join(unicodedata.normalize("NFD", c)[0] for c in palavra)


def _regex_acento(ps, fim):
    """Confere o acento digitado, letra por letra (_VARIANTES). Quem digita 'avó' nao acha 'avô', e
    quem digita 'benção' acha 'bênção'."""
    letras = [[_VARIANTES.get(c, re.escape(c)) for c in p] for p in ps]
    if len(ps) > 1:
        return re.compile(r"(?<![^\W_])" + r"[\W_]+".join(map("".join, letras)) + fim)
    # com a letra acentuada na frente, a procura e varias vezes mais rapida
    k = next(i for i, c in enumerate(ps[0]) if c != _sem_acento(c))
    antes, letra, depois = "".join(letras[0][:k]), letras[0][k], "".join(letras[0][k + 1:])
    return re.compile(r"%s(?<=(?<![^\W_])%s%s)%s%s" % (letra, antes, letra, depois, fim))


def _termo_digitado(texto, frase=False):
    """(busca no FTS5, regex que confere o acento) para a busca por palavras da tela.
    A palavra vale pelo comeco (cura: curas, curado, mas nao procura); com ate 3 letras, e os
    numeros, so inteira ou no plural (rei: reis, mas nao direito nem reino). Na frase, todas
    inteiras e na mesma ordem, com qualquer pontuacao entre elas.
    A busca na Biblia segue a mesma regra, no Delphi (TTermoBusca, em uEscriturasComum.pas)."""
    ps = re.findall(r"[^\W_]+", texto.lower())
    if not ps:
        return "", None
    inteira = frase or len(ps) > 1
    plural = not inteira and len(ps[0]) <= 3 and not ps[0].isdigit()
    comeco = not inteira and not plural and not ps[0].isdigit()
    busca = '"%s"' % " ".join(ps)
    if comeco:
        busca += "*"
    elif plural:
        busca = '"%s" OR "%ss" OR "%ses"' % (ps[0], ps[0], ps[0])
    if all(p == _sem_acento(p) for p in ps):
        return busca, None
    return busca, _regex_acento(ps, "" if comeco else r"(?:e?s)?(?![^\W_])" if plural else r"(?![^\W_])")


# ---------------------------------------------------------------------------
# Referencias biblicas
# ---------------------------------------------------------------------------

# (numero(s) do livro, nome, capitulos, grafias nos sermoes, abreviaturas aceitas so na pergunta)
LIVROS = (
    (1, "Gênesis", 50, "genesis", "gn gen"), (2, "Êxodo", 40, "exodo", "ex exo"),
    (3, "Levítico", 27, "levitico", "lv lev"), (4, "Números", 36, "numeros", "nm num"),
    (5, "Deuteronômio", 34, "deuteronomio", "dt deut"), (6, "Josué", 24, "josue", "js jos"),
    (7, "Juízes", 21, "juizes", "jz jui"), (8, "Rute", 4, "rute", "rt"),
    ((9, 10), "Samuel", (31, 24), "samuel", "sm sam"), ((11, 12), "Reis", (22, 25), "reis", "rs"),
    ((13, 14), "Crônicas", (29, 36), "cronicas", "cr cron"), (15, "Esdras", 10, "esdras", "ed esd"),
    (16, "Neemias", 13, "neemias", "ne"), (17, "Ester", 10, "ester", "et est"),
    (18, "Jó", 42, "j\u00f3", ""), (19, "Salmos", 150, "salmos salmo", "sl sal"),
    (20, "Provérbios", 31, "proverbios proverbio", "pv prov"),
    (21, "Eclesiastes", 12, "eclesiastes", "ec ecl"), (22, "Cantares", 8, "cantares", "ct cant"),
    (23, "Isaías", 66, "isaias", "is isa"), (24, "Jeremias", 52, "jeremias", "jr jer"),
    (25, "Lamentações", 5, "lamentacoes", "lm"), (26, "Ezequiel", 48, "ezequiel", "ez"),
    (27, "Daniel", 12, "daniel", "dn dan"), (28, "Oséias", 14, "oseias", "os"),
    (29, "Joel", 3, "joel", "jl"), (30, "Amós", 9, "amos", "am"), (31, "Obadias", 1, "obadias", "ob"),
    (32, "Jonas", 4, "jonas", "jn"), (33, "Miquéias", 7, "miqueias", "mq"), (34, "Naum", 3, "naum", "na"),
    (35, "Habacuque", 3, "habacuque", "hc hab"), (36, "Sofonias", 3, "sofonias", "sf"),
    (37, "Ageu", 2, "ageu", "ag"), (38, "Zacarias", 14, "zacarias", "zc zac"),
    (39, "Malaquias", 4, "malaquias", "ml mal"), (40, "Mateus", 28, "mateus mat.", "mt mat"),
    (41, "Marcos", 16, "marcos", "mc"), (42, "Lucas", 24, "lucas", "lc luc"),
    ((43, 62, 63, 64), "João", (21, 5, 1, 1), "joao", "jo"), (44, "Atos", 28, "atos", "at"),
    (45, "Romanos", 16, "romanos rom.", "rm rom"),
    ((46, 47), "Coríntios", (16, 13), "corintios", "co cor"), (48, "Gálatas", 6, "galatas", "gl gal"),
    (49, "Efésios", 6, "efesios", "ef"), (50, "Filipenses", 4, "filipenses", "fp fil"),
    (51, "Colossenses", 4, "colossenses", "cl"),
    ((52, 53), "Tessalonicenses", (5, 3), "tessalonicenses", "ts tes tess"),
    ((54, 55), "Timóteo", (6, 4), "timoteo", "tm tim"), (56, "Tito", 3, "tito", "tt"),
    (57, "Filemom", 1, "filemom", "fm"), (58, "Hebreus", 13, "hebreus heb.", "hb heb"),
    (59, "Tiago", 5, "tiago", "tg"), ((60, 61), "Pedro", (5, 3), "pedro", "pe ped"),
    (65, "Judas", 1, "judas", "jd"), (66, "Apocalipse", 22, "apocalipse apoc. apoc revelacao", "ap apo"),
)

NOMES_LIVROS = {}
for _cod, _nome, _caps, _graf, _abr in LIVROS:
    if isinstance(_cod, tuple):
        for _k, _c in enumerate(_cod):
            _ordem = _k if _nome == "João" else _k + 1
            NOMES_LIVROS[_c] = ("I" * _ordem + " " + _nome).strip()
    else:
        NOMES_LIVROS[_cod] = _nome

_UNIDADES = ("zero um dois tres quatro cinco seis sete oito nove dez onze doze treze quatorze quinze "
             "dezesseis dezessete dezoito dezenove").split()
_DEZENAS = {"vinte": 20, "trinta": 30, "quarenta": 40, "cinquenta": 50, "sessenta": 60,
            "setenta": 70, "oitenta": 80, "noventa": 90}
_ORDINAIS = "zero primeiro segundo terceiro quarto quinto sexto setimo oitavo nono".split()
_DEZ_ORD = {"decimo": 10, "vigesimo": 20, "trigesimo": 30, "quadragesimo": 40, "quinquagesimo": 50}
CARDINAIS = {p: i for i, p in enumerate(_UNIDADES) if i}
CARDINAIS.update({"catorze": 14, "duas": 2, "uma": 1, "cem": 100})
for _d, _v in _DEZENAS.items():
    CARDINAIS[_d] = _v
    CARDINAIS.update({"%s e %s" % (_d, _UNIDADES[_i]): _v + _i for _i in range(1, 10)})
ORDINAIS = {p: i for i, p in enumerate(_ORDINAIS) if i}
for _d, _v in _DEZ_ORD.items():
    ORDINAIS[_d] = _v
    ORDINAIS.update({"%s %s" % (_d, _ORDINAIS[_i]): _v + _i for _i in range(1, 10)})


def _alternativas(palavras):
    return "|".join(sorted((re.escape(p) for p in palavras), key=len, reverse=True))


def _mapa_livros(pergunta):
    mapa = {}
    for livro in LIVROS:
        for grafia in (livro[3] + (" " + livro[4] if pergunta else "")).split():
            mapa.setdefault(grafia, livro)
    return mapa


_LIVRO_POR_GRAFIA = {modo: _mapa_livros(modo) for modo in (False, True)}
_RX_LIVRO = {
    modo: re.compile(r"(?<![a-z0-9\u00f3])(%s)(?![a-z0-9\u00f3])" % _alternativas(mapa))
    for modo, mapa in _LIVRO_POR_GRAFIA.items()
}
_CARD, _ORDS = _alternativas(CARDINAIS), _alternativas(ORDINAIS)
_CAP = r"(?:capitulos?|caps?\.?)"
_VERS = r"(?:versiculos?|versos?|vers?\.|vv?\.?)"
_LIG = r"(?:(?:no|o|em|do)\s+)?"
# Ordem do livro antes do nome: "II", "2o", "segundo livro de", "primeira aos"
_RX_ORDEM = re.compile(
    r"(?<![a-z0-9])(i{1,3}|[123](?:\.?[oa])?|primeir[oa]|segund[oa]|terceir[oa])[\s,]+"
    r"(?:(?:livro|epistola|carta)s?\s+)?(?:(?:de|dos|das|do|aos|a|em)\s+)?(?:(?:os|sao|santo|s\.)\s+)?$")
# Capitulo depois do nome: "10", "capitulo 10", "capitulo dez", "no decimo capitulo", "quatorze."
_RX_CAPITULO = (
    re.compile(r"[\s,.;:\u2013\u2014-]*(?:(?:no|o|em|do|livro|de|santo)\s+){0,2}(?:" + _CAP +
               r"\s*(?:de\s+)?)?(?P<n>\d{1,3})(?:\.?[oa](?![a-z]))?"),
    re.compile(r"[\s,.;:\u2013\u2014-]*" + _LIG + _CAP + r"\s*(?P<n>" + _CARD + "|" + _ORDS + r")(?![a-z])"),
    re.compile(r"[\s,.;:\u2013\u2014-]*" + _LIG + r"(?P<n>\d{1,2}(?:\.?[oa])?|" + _ORDS + r")\s+capitulo"),
    re.compile(r"[\s,]*(?P<n>" + _CARD + r")(?=\s*(?:[.?!:;,)\u2013\u2014-]|e?\s*(?:no\s+|do\s+)?versiculo|$))"),
)
# Anuncio da leitura, com palavras no meio: "no Livro de II Reis, eu desejo ler o 2o capitulo"
_RX_CAP_LONGE = re.compile(
    r"(?P<meio>.{0,80}?)(?<![a-z0-9])(?:capitulo\s+(?P<a>\d{1,3}|" + _CARD + "|" + _ORDS + r")(?:\.?[oa](?![a-z]))?|"
    r"(?P<b>\d{1,3}|" + _ORDS + r")(?:\.?[oa])?\s+capitulo)(?![a-z0-9])", re.S)
_RX_DE_OUTRO_LIVRO = re.compile(r"[\s,\u2013\u2014-]*(?:de|do|dos|da|em|no)\s")
# Nome de livro que tambem e nome de gente ou palavra comum: "encontramos Pedro... aqui no
# capitulo 4" nao e I Pedro 4
_NOMES_COMUNS = set("josue rute samuel esdras neemias ester j\u00f3 isaias jeremias ezequiel daniel joel amos jonas "
               "mateus marcos lucas joao timoteo tito tiago pedro judas revelacao".split())
_RX_E_O_LIVRO = re.compile(r"(?:livro|evangelho|epistola|carta|em|sao|santo|s\.)\s+(?:(?:de|do|aqui|sao|santo|s\.|"
                           r"i{1,3}|[123]|primeir[oa]|segund[oa])[\s,]+){0,3}$")
# Capitulo antes do nome: "capitulo 17 de Lucas", "decimo capitulo do livro de Apocalipse"
_RX_CAP_ANTES = re.compile(
    r"(?:" + _CAP + r"\s+(?P<a>\d{1,3}|" + _CARD + "|" + _ORDS + r")(?:\.?[oa](?![a-z]))?|"
    r"(?P<b>\d{1,3}(?:\.?[oa])?|" + _ORDS + r")\s+capitulo)[\s,]+"
    r"(?:(?:de|do|dos|da|das|em|no|livro|sao|santo|s\.|evangelho|o|os|i{1,3}|primeir[oa]|segund[oa])\s+){0,6}$")
_RX_VERS_ANTES = re.compile(
    _VERS + r"\s+(?P<v1>\d{1,3})(?:\s*(?:-|a|ao|ate|e)\s*(?P<v2>\d{1,3}))?\s+(?:do\s+|no\s+|de\s+)?$")
_RX_VERSICULO = re.compile(
    r"(?:\s*:\s*|\s*[.,;]?\s*(?:(?:e|comecando|desde|a|partir|com|no|na|o|os|do|dos|pelo|agora|ate|em)\s+){0,4}" +
    _VERS + r"\s*(?:de\s+|do\s+)?|\.(?=\d))(?P<v1>\d{1,3})(?!\d)(?:\.?[oa](?![a-z]))?"
    r"(?:\s*(?:-|\u2013|\u2014|,|e|a|ao|ate)\s*(?:o\s+|ao\s+)?(?:" + _VERS + r"\s*)?(?P<v2>\d{1,3})(?![\d:]))?")
# "Joao, 14 anos de idade" nao e Joao 14
_RX_NAO_E_CAPITULO = re.compile(
    r"\s*(?:anos|dias|mes|meses|mil\b|milhoes|pessoas|homens|mulheres|vezes|horas|milhas|metros|"
    r"quilometros|polegadas|centavos|dolares|por cento|%|libras|semanas|minutos|discipulos|apostolos|tribos)")

Referencia = collections.namedtuple("Referencia", "livro cap v1 v2 ini fim incerta")


def _numero(s):
    m = re.match(r"\d+", s)
    if m:
        return int(m.group())
    return CARDINAIS.get(s) or ORDINAIS.get(s) or 0


def achar_referencias(texto, pergunta=False):
    """Referencias biblicas do texto. v1 = v2 = 0 quando so o capitulo foi citado.
    Com pergunta=True aceita tambem abreviaturas (Ap 10:7, 2 Rs 2)."""
    t = normalizar(texto)
    achadas = []
    for m in _RX_LIVRO[pergunta].finditer(t):
        cod, nome, caps = _LIVRO_POR_GRAFIA[pergunta][m.group(1)][:3]
        antes = t[max(0, m.start() - 90):m.start()]
        cap, fim, cap_antes, longe = 0, m.end(), None, None
        for k, rx in enumerate(_RX_CAPITULO):
            x = rx.match(t, m.end())
            if not x or (k == 0 and _RX_NAO_E_CAPITULO.match(t, x.end())) or \
               (k == 3 and x.group("n") in ("um", "uma", "duas")):
                continue
            cap, fim = _numero(x.group("n")), x.end()
            break
        if not cap:
            cap_antes = _RX_CAP_ANTES.search(antes)
            if cap_antes:
                cap = _numero(cap_antes.group("a") or cap_antes.group("b"))
            else:
                longe = _RX_CAP_LONGE.match(t, m.end())
                if not longe or _RX_LIVRO[pergunta].search(t, m.end(), longe.end()) or \
                   _RX_DE_OUTRO_LIVRO.match(t, longe.end()) and \
                   _RX_LIVRO[pergunta].search(t, longe.end(), longe.end() + 40) or \
                   m.group(1) in _NOMES_COMUNS and not _RX_E_O_LIVRO.search(antes):
                    continue
                cap, fim = _numero(longe.group("a") or longe.group("b")), longe.end()

        ordem = _RX_ORDEM.search(antes)
        num = 0
        if ordem:
            s = ordem.group(1)
            num = len(s) if s.strip("i") == "" else int(s[0]) if s[0].isdigit() else \
                {"p": 1, "s": 2, "t": 3}[s[0]]
        incerta = False
        if not isinstance(cod, tuple):
            opcoes = [(cod, caps)]
        elif nome == "João":
            opcoes = [(cod[num], caps[num])] if num and cap <= caps[num] else [(cod[0], caps[0])]
        elif num in (1, 2):
            opcoes = [(cod[num - 1], caps[num - 1])]
        else:
            opcoes, incerta = list(zip(cod, caps)), True

        v1 = v2 = 0
        v = _RX_VERSICULO.match(t, fim)
        if v:
            fim = v.end()
        elif cap_antes:
            v = _RX_VERS_ANTES.search(antes[:cap_antes.start()])
        elif longe:   # "Isaias, comecando com o versiculo 1 do capitulo 18"
            v = _RX_VERS_ANTES.search(longe.group("meio"))
        if v and int(v.group("v1")) <= 176:
            v1, v2 = int(v.group("v1")), int(v.group("v2") or 0)
            if v2 <= v1 or v2 > 176:
                v2 = v1
        ini = m.start() - (len(antes) - ordem.start()) if ordem else m.start()
        for livro, maximo in opcoes:
            if 0 < cap <= maximo:
                achadas.append(Referencia(livro, cap, v1, v2, ini, fim, incerta))
    return achadas


def rotulo_referencia(livro, cap, v1=0, v2=0):
    s = "%s %d" % (NOMES_LIVROS[livro], cap)
    if v1:
        s += ":%d" % v1 + ("-%d" % v2 if v2 > v1 else "")
    return s


# Sinais de que a passagem esta sendo LIDA, e nao so lembrada
_RX_LEITURA = re.compile(
    r"\b(le(r|ia|iamos|rei|remos|itura)|abr(ir|am|amos|a)|texto|tomar|tema|vir(em|ar)|volt(ar|em|emos)|"
    r"encontr(ar|em|amos)|comecando|versiculo)\b")


def criar_indice_referencias(conn):
    """Tabela wmb_refs: onde cada passagem biblica e citada nos sermoes. Roda uma vez por banco."""
    nomes = sorted({p for livro in LIVROS for g in livro[3].split() for p in _palavras(g)})
    linhas = []
    for idp, texto in conn.execute(
        "SELECT id, texto FROM wmb_paragrafos WHERE id IN (SELECT rowid FROM wmb_fts WHERE wmb_fts MATCH ?)",
        ("texto : (%s)" % " OR ".join('"%s"' % n for n in nomes),),
    ).fetchall():
        for r in achar_referencias(texto):
            perto = normalizar(texto[max(0, r.ini - 80):r.fim + 60])
            linhas.append((r.livro, r.cap, r.v1, r.v2, idp, int(bool(_RX_LEITURA.search(perto))), int(r.incerta)))
    # Banco so para leitura: a tabela fica na memoria e e refeita a cada abertura
    for onde in ("main", "temp"):
        try:
            conn.execute("DROP TABLE IF EXISTS %s.wmb_refs" % onde)
            conn.execute("CREATE TABLE %s.wmb_refs (livro INTEGER, cap INTEGER, v1 INTEGER, v2 INTEGER, "
                         "id INTEGER, leitura INTEGER, incerta INTEGER)" % onde)
            conn.executemany("INSERT INTO %s.wmb_refs VALUES (?, ?, ?, ?, ?, ?, ?)" % onde, linhas)
            conn.execute("CREATE INDEX %s.idx_wmb_refs ON wmb_refs(livro, cap)" % onde)
            if onde == "main":
                conn.execute("CREATE TABLE IF NOT EXISTS wmb_meta (chave TEXT PRIMARY KEY, valor TEXT)")
                conn.execute("INSERT OR REPLACE INTO wmb_meta VALUES ('refs_versao', ?)", (VERSAO_REFS,))
            conn.commit()
            return len(linhas)
        except sqlite3.OperationalError:
            conn.rollback()
    return 0


def _indice_referencias_pronto(conn):
    try:
        linha = conn.execute("SELECT valor FROM wmb_meta WHERE chave = 'refs_versao'").fetchone()
        return bool(linha) and linha[0] == VERSAO_REFS
    except sqlite3.OperationalError:
        return False


# ---------------------------------------------------------------------------
# Banco e cache
# ---------------------------------------------------------------------------

def _indice_vencido():
    """O arquivo do acervo mudou depois de montado o indice, ou o indice esta danificado?
    Indice de versao anterior, sem o tamanho do acervo anotado, passa a ter."""
    try:
        acervo = str(os.path.getsize(DATA_JSON))
    except OSError:
        return False
    conn = sqlite3.connect(DB_PATH, timeout=5)
    try:
        conn.execute("CREATE TABLE IF NOT EXISTS wmb_meta (chave TEXT PRIMARY KEY, valor TEXT)")
        anotado = conn.execute("SELECT valor FROM wmb_meta WHERE chave = 'acervo'").fetchone()
        if anotado is None:
            conn.execute("INSERT INTO wmb_meta VALUES ('acervo', ?)", (acervo,))
            conn.commit()
        return anotado is not None and anotado[0] != acervo
    except sqlite3.OperationalError:   # so leitura ou ocupado: segue como esta
        return False
    except sqlite3.DatabaseError:
        return True
    finally:
        conn.close()


def garantir_indice_fts5():
    """Garante o wmb_index.db, montado a partir do acervo atual."""
    existe = os.path.exists(DB_PATH) and os.path.getsize(DB_PATH) > 1024 * 1024
    if existe and not _indice_vencido():
        return True
    try:
        import build_wmb_index
        return build_wmb_index.build_index(DATA_JSON, DB_PATH) or existe
    except Exception as e:
        print("[AVISO] Falha ao construir indice FTS5 automaticamente: %s" % e, file=sys.stderr)
        return existe


def _chave_cache(consulta):
    norm = " ".join(re.findall(r"[a-z0-9\u00f3]+", normalizar(consulta)))
    return hashlib.sha256((VERSAO_MOTOR + "|" + norm).encode("utf-8")).hexdigest(), norm[:240]


def obter_cache_ia(conn, consulta):
    try:
        linha = conn.execute("SELECT response_json, updated_at FROM wmb_ia_cache WHERE query_hash = ?",
                             (_chave_cache(consulta)[0],)).fetchone()
        if linha and time.time() - (linha[1] or 0) <= DIAS_CACHE * 86400:
            return json.loads(linha[0])
    except (sqlite3.Error, ValueError):
        pass
    return None


def salvar_cache_ia(conn, consulta, resposta):
    chave, norm = _chave_cache(consulta)
    try:
        conn.execute("CREATE TABLE IF NOT EXISTS wmb_ia_cache (query_hash TEXT PRIMARY KEY, query_norm TEXT, "
                     "response_json TEXT, updated_at INTEGER)")
        conn.execute("DELETE FROM wmb_ia_cache WHERE updated_at < ?", (int(time.time()) - DIAS_CACHE * 86400,))
        conn.execute("INSERT OR REPLACE INTO wmb_ia_cache VALUES (?, ?, ?, ?)",
                     (chave, norm, json.dumps(resposta, ensure_ascii=False), int(time.time())))
        conn.commit()
    except sqlite3.Error:
        pass


# ---------------------------------------------------------------------------
# Gemini
# ---------------------------------------------------------------------------

class ErroIA(Exception):
    """Falha da IA, com a explicacao que o usuario ve e o detalhe tecnico."""
    TEXTOS = {
        "sem_chave": "falta a chave do Gemini. Cadastre em Configurações.",
        "chave": "o Google recusou a chave do Gemini. Confira em Configurações.",
        "cota_dia": "a cota do Gemini acabou por hoje. Ela volta de madrugada.",
        "cota": "a cota do Gemini por minuto acabou. Tente de novo em um minuto.",
        "internet": "sem conexão com a internet.",
        "modelo": "o Google desativou os modelos de IA usados. Atualize o programa.",
        "demora": "o Gemini demorou demais para responder.",
        "outro": "o Gemini não respondeu como esperado.",
    }
    # Quando varios modelos falham, a causa mais util para o usuario vem primeiro
    PRIORIDADE = ("chave", "internet", "demora", "cota", "cota_dia", "outro", "modelo")

    def __init__(self, tipo, detalhe=""):
        super().__init__("%s: %s" % (tipo, detalhe))
        self.tipo, self.detalhe = tipo, detalhe

    def para_usuario(self):
        return ("Pesquisa feita sem a IA: %s Abaixo, os trechos achados pelas palavras e pelas "
                "citações bíblicas." % self.TEXTOS[self.tipo])


_bloqueados = {}   # modelo -> instante em que pode ser tentado de novo


def _pedir_json(modelo, chave, sistema, pergunta, esquema, prazo, raciocinio="minimal"):
    """Uma chamada ao Gemini. Devolve o JSON da resposta ou levanta ErroIA."""
    geracao = {
        "temperature": 0.1,
        "maxOutputTokens": 4096,
        "responseMimeType": "application/json",
        "responseSchema": esquema,
    }
    if raciocinio:
        geracao["thinkingConfig"] = {"thinkingLevel": raciocinio}
    corpo = json.dumps({
        "systemInstruction": {"parts": [{"text": sistema}]},
        "contents": [{"role": "user", "parts": [{"text": pergunta}]}],
        "generationConfig": geracao,
    }).encode("utf-8")
    req = urllib.request.Request(URL_GEMINI % modelo, data=corpo, headers={
        "Content-Type": "application/json", "x-goog-api-key": chave})
    try:
        with urllib.request.urlopen(req, timeout=prazo) as resp:
            dados = json.loads(resp.read().decode("utf-8"))
        partes = dados["candidates"][0]["content"]["parts"]
        resposta = json.loads("".join(p.get("text", "") for p in partes if not p.get("thought")))
        if not isinstance(resposta, dict):
            raise ValueError("nao e um objeto")
        return resposta
    except urllib.error.HTTPError as e:
        texto = e.read().decode("utf-8", "replace")
        detalhe = "%s: HTTP %d" % (modelo, e.code)
        if e.code in (401, 403) or "API_KEY_INVALID" in texto:
            raise ErroIA("chave", detalhe)
        if e.code == 400 and raciocinio and "thinking" in texto.lower():
            return _pedir_json(modelo, chave, sistema, pergunta, esquema, prazo, None)
        if e.code == 404:
            _bloqueados[modelo] = time.monotonic() + 86400
            raise ErroIA("modelo", detalhe)
        if e.code == 429:
            por_dia = "PerDay" in texto
            espera = re.search(r"retry in ([\d.]+)s", texto)
            _bloqueados[modelo] = time.monotonic() + (1800 if por_dia else float(espera.group(1)) if espera else 30)
            raise ErroIA("cota_dia" if por_dia else "cota", detalhe)
        raise ErroIA("outro", detalhe)
    except (KeyError, IndexError, ValueError) as e:
        raise ErroIA("outro", "%s: resposta incompleta (%s)" % (modelo, type(e).__name__))
    except urllib.error.URLError as e:
        lento = isinstance(e.reason, OSError) and "timed out" in str(e.reason)
        raise ErroIA("demora" if lento else "internet", "%s: %s" % (modelo, e.reason))
    except OSError as e:
        raise ErroIA("demora" if "timed out" in str(e) else "internet", "%s: %s" % (modelo, e))


def consultar_gemini(modelos, chave, sistema, pergunta, esquema, prazo, espera):
    """Tenta os modelos em ordem. Se um passa da espera, dispara o seguinte em paralelo e fica
    com o primeiro que responder. Devolve (json, modelo)."""
    agora = time.monotonic()
    limite = agora + prazo
    fila = iter([m for m in modelos if _bloqueados.get(m, 0) <= agora] or modelos)
    chegadas = queue.Queue()
    erros = []

    def trabalhar(modelo):
        try:
            chegadas.put((modelo, _pedir_json(modelo, chave, sistema, pergunta, esquema, prazo), None))
        except ErroIA as e:
            chegadas.put((modelo, None, e))
        except Exception as e:
            chegadas.put((modelo, None, ErroIA("outro", "%s: %r" % (modelo, e))))

    def disparar():
        modelo = next(fila, None)
        if modelo is None:
            return 0
        threading.Thread(target=trabalhar, args=(modelo,), daemon=True).start()
        return 1

    em_curso = disparar()
    proximo = agora + espera
    while em_curso:
        agora = time.monotonic()
        if agora >= limite:
            erros.append(ErroIA("demora", "prazo de %.0f s" % prazo))
            break
        if agora >= proximo:
            em_curso += disparar()
            proximo = agora + espera
        try:
            modelo, resposta, erro = chegadas.get(timeout=max(0.05, min(limite, proximo) - agora))
        except queue.Empty:
            continue
        if erro is None:
            return resposta, modelo
        em_curso -= 1
        erros.append(erro)
        if erro.tipo in ("chave", "internet"):
            break
        em_curso += disparar()
    pior = min(erros, key=lambda e: ErroIA.PRIORIDADE.index(e.tipo))
    raise ErroIA(pior.tipo, " | ".join(e.detalhe for e in erros))


SISTEMA_PLANO = """Você prepara buscas num acervo de 415 sermões de William Marrion Branham (1947-1965), traduzidos para o português do Brasil. O acervo é texto puro, dividido em parágrafos numerados, e a busca é por palavras. NÃO responda à pergunta e NÃO cite sermões de memória: apenas diga O QUE PROCURAR no texto.

Devolva JSON com:
- busca: em uma frase, o que a pessoa quer encontrar.
- referencias: passagens bíblicas ligadas à pergunta, no formato "Daniel 5" ou "I Pedro 3:15". Primeiro as que a pessoa citou; depois, se ajudar, a passagem onde está a história ou a doutrina (no máximo 4). Lista vazia se não houver.
- conceitos: de 3 a 7 grupos. Cada grupo é UMA ideia que deve aparecer no trecho procurado (pessoa, lugar, objeto, acontecimento ou termo doutrinário) e traz em "termos" de 2 a 8 palavras ou expressões curtas equivalentes, como apareceriam numa tradução falada: sinônimos, flexões e grafias antigas (ex.: ["barco","navio","embarcação"]). Prefira palavras soltas ou expressões de 2 palavras; frases longas quase nunca aparecem iguais. Nomes estrangeiros: dê as grafias em inglês e em português (ex.: ["Stephen","Estêvão"]). "peso": 3 = indispensável para identificar o assunto, 2 = importante, 1 = ajuda.
  * Se a pergunta cita um capítulo da Bíblia, os conceitos são os personagens, objetos, lugares e fatos DAQUELA passagem, porque o pregador costuma contar a história sem citar o capítulo.
  * Se é um testemunho pessoal, use os nomes, lugares e objetos do relato.
  * Nunca use palavras genéricas que aparecem em todo sermão (Deus, Senhor, igreja, Bíblia, irmão, pregou, mensagem) como conceito.
- frases: até 3 frases curtas (3 a 7 palavras) que provavelmente aparecem escritas assim no texto. Lista vazia se não tiver certeza.
- titulos: títulos de sermões que a PESSOA mencionou na pergunta. Lista vazia se não mencionou."""

SISTEMA_AVALIACAO = """Você localiza trechos nos sermões de William Marrion Branham para quem prepara estudos e projeções na igreja. Recebe uma PERGUNTA e TRECHOS numerados, copiados do acervo. Use SOMENTE esses trechos.

Avalie cada trecho em relação à PERGUNTA:
3 = é exatamente o que a pessoa procura (lê ou cita a passagem, conta a história pedida, ensina o ponto perguntado);
2 = trata claramente do mesmo assunto e ajuda no estudo;
1 = só menciona de passagem;
0 = não tem relação, mesmo que tenha palavras iguais.
A nota vale para a PERGUNTA inteira: trecho que atende só uma parte dela (fala da mesma pessoa ou do mesmo lugar, mas de outro assunto) é nota 1 ou 0.

Devolva JSON com:
- itens: TODOS os trechos de nota 2 ou 3, até 25, do melhor para o pior. A pessoa quer a lista completa para estudar: não pare nos primeiros nem deixe um trecho bom de fora porque outro já conta o mesmo. Primeiro os que respondem de forma mais direta e completa: o sermão que lê a passagem como texto, o trecho que conta a história inteira. Entre parênteses, depois do parágrafo, o programa informa quando o trecho cita a passagem bíblica da PERGUNTA ou outro capítulo do mesmo livro; trecho sobre outro capítulo não responde à PERGUNTA. Em "motivo", diga em até 8 palavras o que o trecho mostra, de forma concreta e sem frase pronta (ex.: "Conta como Daniel leu a escrita na parede"). Só diga que é o texto do sermão se o próprio trecho disser. Do mesmo sermão, no máximo 3 trechos, os melhores.
- resumo: 2 ou 3 frases. A primeira responde direto à PERGUNTA. Cite os trechos usados pelo número entre colchetes, como [12], só dos que estão em "itens". Não invente nada que não esteja nos trechos. Se nenhum trecho responder, diga isso claramente."""


def _lista(itens):
    return {"type": "ARRAY", "items": itens}


def _objeto(**campos):
    return {"type": "OBJECT", "properties": campos, "required": list(campos), "propertyOrdering": list(campos)}


_TEXTO, _INTEIRO = {"type": "STRING"}, {"type": "INTEGER"}
ESQUEMA_PLANO = _objeto(busca=_TEXTO, referencias=_lista(_TEXTO),
                        conceitos=_lista(_objeto(termos=_lista(_TEXTO), peso=_INTEIRO)),
                        frases=_lista(_TEXTO), titulos=_lista(_TEXTO))
# O motivo vem antes da nota: dizendo primeiro o que o trecho mostra, a IA erra menos a nota
_ITENS = _lista(_objeto(n=_INTEIRO, motivo=_TEXTO, nota=_INTEIRO))
ESQUEMA_AVALIACAO, ESQUEMA_ITENS = _objeto(itens=_ITENS, resumo=_TEXTO), _objeto(itens=_ITENS)


# ---------------------------------------------------------------------------
# Motor
# ---------------------------------------------------------------------------

Plano = collections.namedtuple("Plano", "referencias conceitos frases titulos")


def entender_pergunta(pergunta):
    """Plano de busca feito sem IA: referencias, frases entre aspas e palavras de conteudo."""
    refs = achar_referencias(pergunta, pergunta=True)
    resto = pergunta
    for r in sorted(refs, key=lambda r: -r.ini):
        resto = resto[:r.ini] + " " + resto[r.fim:]
    frases = re.findall(r"[\"\u201c\u201d]([^\"\u201c\u201d]{8,})[\"\u201c\u201d]", resto)
    palavras = []
    for p in re.findall(r"[^\W_]+", resto.lower()):
        n = normalizar(p)
        if n not in VAZIAS and n not in DA_PERGUNTA and (len(p) > 2 or p.isdigit()) and p not in palavras:
            palavras.append(p)
    return Plano(refs, [([p], 2) for p in palavras], frases, [])


def plano_da_ia(resposta, local):
    """Plano do Gemini, com as referencias que a pessoa digitou sempre em primeiro lugar."""
    refs = list(local.referencias)
    for texto in resposta.get("referencias") or []:
        for r in achar_referencias(str(texto), pergunta=True):
            if len(refs) < 6 and not any(x.livro == r.livro and x.cap == r.cap for x in refs):
                refs.append(r)
    conceitos = []
    for c in resposta.get("conceitos") or []:
        termos = [str(t) for t in c.get("termos") or [] if str(t).strip()]
        if termos:
            conceitos.append((termos, max(1, min(3, int(c.get("peso") or 1)))))
    return Plano(refs, conceitos or local.conceitos,
                 local.frases + [str(f) for f in (resposta.get("frases") or [])[:3]],
                 [str(t) for t in resposta.get("titulos") or []])


def _limpar_texto_json_delphi(val):
    """O Delphi fecha cada resultado no primeiro '}' que encontra."""
    if val is None:
        return ""
    return (str(val).replace("\r", " ").replace("\n", " ").replace("\t", " ")
            .replace("{", "(").replace("}", ")").strip())


class WmbSearchEngine:
    """Mantem a conexao SQLite e o mapa paragrafo -> sermao aquecidos entre as consultas."""

    def __init__(self):
        self.conn = None
        self.sermao = array.array("H")   # indice: id do paragrafo
        self.titulos = []                # (primeiro id, ultimo id, palavras do titulo)
        self.anos = [0]                  # ano de cada sermao (indice: numero do sermao)
        self.ordens = []                 # posicao de cada sermao por data, data decrescente e titulo
        self.vocabulario = None          # palavras do indice, lidas so quando preciso

    def ensure_open(self):
        if self.conn is not None:
            return True
        if not garantir_indice_fts5():
            return False
        try:
            conn = sqlite3.connect(DB_PATH, timeout=5)
            conn.execute("PRAGMA cache_size = -40000")
            faixas = conn.execute("SELECT codigo, MIN(id), MAX(id) FROM wmb_paragrafos "
                                  "GROUP BY codigo ORDER BY MIN(id)").fetchall()
            self.sermao = array.array("H", bytes(2 * (max(f[2] for f in faixas) + 1)))
            self.titulos, self.anos, datas, nomes = [], [0], [""], [""]
            for k, (_cod, ini, fim) in enumerate(faixas, 1):
                self.sermao[ini:fim + 1] = array.array("H", [k]) * (fim - ini + 1)
                titulo, ano, data = conn.execute("SELECT titulo, ano, data FROM wmb_paragrafos WHERE id = ?",
                                                 (ini,)).fetchone()
                self.titulos.append((ini, fim, set(_palavras(titulo)) - VAZIAS - {"parte"}))
                self.anos.append(ano or 0)
                datas.append(data or "")
                nomes.append(normalizar(titulo))
            numeros = range(len(datas))
            self.ordens = [self._posicoes(sorted(numeros, key=lambda k: datas[k])),
                           self._posicoes(sorted(numeros, key=lambda k: datas[k], reverse=True)),
                           self._posicoes(sorted(numeros, key=lambda k: (nomes[k], datas[k])))]
            if not _indice_referencias_pronto(conn):
                criar_indice_referencias(conn)
            self.conn = conn
            return True
        except (sqlite3.Error, ValueError) as e:
            print("[AVISO] Falha ao abrir o indice: %s" % e, file=sys.stderr)
            return False

    @staticmethod
    def _posicoes(em_ordem):
        """[sermao na 1a posicao, na 2a...] -> posicao de cada sermao."""
        posicoes = [0] * len(em_ordem)
        for p, k in enumerate(em_ordem):
            posicoes[k] = p
        return posicoes

    def close(self):
        if self.conn is not None:
            self.conn.close()
            self.conn = None

    # --- busca local -------------------------------------------------------

    def _fts(self, expressao, limite=-1):
        try:
            return [r[0] for r in self.conn.execute(
                "SELECT rowid FROM wmb_fts WHERE wmb_fts MATCH ? LIMIT ?", ("texto : (%s)" % expressao, limite))]
        except sqlite3.OperationalError:
            return []

    def _pontuar_conceitos(self, conceitos, pontos):
        """Quanto mais ideias da pergunta no mesmo trecho, melhor; palavra rara vale mais.
        Paragrafo vizinho tambem conta, com peso menor."""
        sermao, total = self.sermao, len(self.sermao) - 1
        grupos = []
        for termos, peso in conceitos:
            expr = [e for e in map(_termo_fts, termos) if e]
            ids = self._fts(" OR ".join(dict.fromkeys(expr))) if expr else []
            if ids:
                grupos.append((math.log((total + 1.0) / (len(ids) + 1)) * peso, ids))
        if not grupos:
            return
        soma = sum(p for p, _ in grupos) or 1.0
        grupos.sort(key=lambda g: len(g[1]))
        raros = [g for g in grupos if len(g[1]) <= 9000] or grupos[:1]
        for peso, ids in raros:
            perto = {}
            for i in ids:
                perto[i] = 1.0
                for dist, fator in ((1, 0.55), (2, 0.3)):
                    for j in (i - dist, i + dist):
                        if 0 < j <= total and sermao[j] == sermao[i] and perto.get(j, 0) < fator:
                            perto[j] = fator
            for i, fator in perto.items():
                pontos[i] += peso * fator / soma
        for peso, ids in grupos[len(raros):]:   # palavras comuns so desempatam
            for i in ids:
                if i in pontos:
                    pontos[i] += peso / soma

    def _pontuar_referencias(self, referencias, pontos):
        sermao, citados = self.sermao, {}
        for r in referencias:
            for v1, v2, idp, leitura, incerta in self.conn.execute(
                    "SELECT v1, v2, id, leitura, incerta FROM wmb_refs WHERE livro = ? AND cap = ?",
                    (r.livro, r.cap)):
                if not r.v1 or (v1 and v1 <= r.v2 and v2 >= r.v1):
                    valor = 1.0
                else:
                    valor = 0.6 if not v1 else 0.25   # so o capitulo | outro versiculo
                if leitura and valor >= 0.6:
                    valor += 0.35
                if incerta or r.incerta:
                    valor *= 0.5
                citados[idp] = max(citados.get(idp, 0), valor)
        for idp, valor in citados.items():
            pontos[idp] += 1.2 * valor
            for dist in (1, 2):   # a leitura do texto costuma vir logo depois
                j = idp + dist
                if j < len(sermao) and sermao[j] == sermao[idp] and j not in citados:
                    pontos[j] += 0.3 * valor / dist

    def _citacoes(self, referencias):
        """Paragrafos ligados as passagens digitadas: id -> (forca, rotulo).
        4 = le a passagem pedida, 3 = vem logo depois do anuncio da leitura, 2 = cita a passagem,
        1 = cita outro versiculo do capitulo, 0 = so cita outro capitulo do livro."""
        citam, leituras = {}, []
        for r in referencias:
            for v1, v2, idp, leitura in self.conn.execute(
                    "SELECT v1, v2, id, leitura FROM wmb_refs WHERE livro = ? AND cap = ? AND incerta = 0",
                    (r.livro, r.cap)):
                exata = not r.v1 or (v1 and v1 <= r.v2 and v2 >= r.v1)
                forca = (4 if leitura else 2) if exata else 1
                rotulo = rotulo_referencia(r.livro, r.cap, v1, v2)
                if forca > citam.get(idp, (0, ""))[0]:
                    citam[idp] = (forca, "cita " + rotulo)
                if forca == 4:
                    leituras.append((idp, rotulo))
        for idp, rotulo in leituras:
            if idp + 1 < len(self.sermao) and self.sermao[idp + 1] == self.sermao[idp]:
                citam.setdefault(idp + 1, (3, "vem logo depois de anunciar a leitura de " + rotulo))
        for r in referencias:
            for cap, idp in self.conn.execute(
                    "SELECT cap, id FROM wmb_refs WHERE livro = ? AND incerta = 0", (r.livro,)):
                citam.setdefault(idp, (0, "cita " + rotulo_referencia(r.livro, cap) + ", outro capítulo"))
        return citam

    def _pontuar_frases(self, frases, pontos):
        for frase in frases:
            ps = _palavras(frase)
            if len(ps) < 2:
                continue
            exatos = self._fts('"%s"' % " ".join(ps), 400)
            for i in exatos:
                pontos[i] += 0.8
            conteudo = [p for p in ps if p not in VAZIAS and len(p) > 2]
            if len(conteudo) >= 2 and len(exatos) < 5:
                for i in self._fts("NEAR(%s, 14)" % " ".join('"%s"' % p for p in conteudo[:7]), 400):
                    pontos[i] += 0.5

    def _pontuar_titulos(self, plano, pontos):
        pedidos = [set(_palavras(t)) - VAZIAS for t in plano.titulos]
        assunto = {p for termos, _ in plano.conceitos for t in termos for p in _palavras(t)} - VAZIAS
        for ini, fim, titulo in self.titulos:
            if not titulo:
                continue
            if any(len(titulo & p) >= 0.75 * len(titulo) for p in pedidos) or \
               (len(titulo) > 1 and len(titulo & assunto) >= 0.75 * len(titulo)):
                for i in range(ini, fim + 1):
                    if i in pontos:
                        pontos[i] += 0.15

    def recuperar(self, plano, limite=MAX_CANDIDATOS):
        """Ids dos paragrafos mais promissores para o plano, do melhor para o pior."""
        pontos = collections.defaultdict(float)
        self._pontuar_conceitos(plano.conceitos, pontos)
        self._pontuar_referencias(plano.referencias, pontos)
        self._pontuar_frases(plano.frases, pontos)
        self._pontuar_titulos(plano, pontos)
        return self._com_teto(sorted(pontos, key=lambda i: (-pontos[i], i)), limite)

    def _com_teto(self, ids, limite):
        saida, por_sermao = [], collections.Counter()
        for i in ids:
            if por_sermao[self.sermao[i]] < MAX_POR_SERMAO:
                por_sermao[self.sermao[i]] += 1
                saida.append(i)
                if len(saida) == limite:
                    break
        return saida

    def _fundir(self, da_ia, local):
        """Junta as duas listas pela posicao: o que esta bem colocado em qualquer uma entra."""
        pontos = collections.defaultdict(float)
        for lista, peso in ((da_ia, 1.0), (local, 0.9)):
            for pos, i in enumerate(lista):
                pontos[i] += peso / (20 + pos)
        return self._com_teto(sorted(pontos, key=lambda i: (-pontos[i], i)), MAX_CANDIDATOS)

    def _paragrafos(self, ids):
        if not ids:
            return {}
        sql = ("SELECT id, codigo, titulo, ano, data, local, paragrafo, texto FROM wmb_paragrafos "
               "WHERE id IN (%s)" % ",".join(map(str, ids)))
        return {r[0]: r for r in self.conn.execute(sql)}

    # --- busca por palavras (sem IA) ---------------------------------------

    def _respeitar_acento(self, ids, padrao):
        """Se ninguem escreveu com o acento digitado, ele e ignorado."""
        if padrao is None or not ids:
            return ids
        certos, lista = set(), sorted(ids)
        for k in range(0, len(lista), 5000):
            certos.update(i for i, texto in self.conn.execute(
                "SELECT id, texto FROM wmb_paragrafos WHERE id IN (%s)" % ",".join(map(str, lista[k:k + 5000])))
                if padrao.search(texto.lower()))
        return certos or ids

    def _pedaco_digitado(self, texto, frase=False):
        """Como _termo_digitado, para quando ele nao acha nada: o que foi digitado vale no meio
        das palavras (vangelho: evangelho) e a frase pode parar no meio da ultima."""
        ps = re.findall(r"[^\W_]+", texto.lower())
        if not ps:
            return "", None
        if frase or len(ps) > 1:
            return '"%s"*' % " ".join(ps), None
        if self.vocabulario is None:
            # Montada na memoria: o indice das instalacoes antigas nao tem esta lista
            self.conn.execute("CREATE VIRTUAL TABLE IF NOT EXISTS temp.wmb_vocab USING fts5vocab(main, wmb_fts, row)")
            self.vocabulario = [t for (t,) in self.conn.execute("SELECT term FROM temp.wmb_vocab")]
        pedaco = _sem_acento(ps[0])
        return (" OR ".join('"%s"' % t for t in self.vocabulario if pedaco in t),
                re.compile("".join(_VARIANTES.get(c, re.escape(c)) for c in ps[0])) if pedaco != ps[0] else None)

    def buscar_palavras(self, palavras, frase, modo, ano_ini, ano_fim, ordem=0):
        """(ids na ordem pedida, paragrafos de cada palavra, so achou pedacos de palavras?)
        modo 0: todas no mesmo paragrafo; 1: frase exata; 2: qualquer uma delas."""
        if not palavras:
            modo = 1
        for ler in (_termo_digitado, self._pedaco_digitado):
            termos = [ler(frase, True)] if modo == 1 else [ler(p) for p in palavras]
            ids, contagens = self._juntar(termos, modo, ano_ini, ano_fim)
            if ids:
                break
        posicao = self.ordens[ordem]
        return (sorted(ids, key=lambda i: (posicao[self.sermao[i]], i)), contagens,
                bool(ids) and ler != _termo_digitado)

    def _juntar(self, termos, modo, ano_ini, ano_fim):
        serve = [ano_ini <= ano <= ano_fim for ano in self.anos]
        grupos = [{i for i in (self._fts(busca) if busca else ()) if serve[self.sermao[i]]} for busca, _ in termos]
        if modo == 2:
            grupos = [self._respeitar_acento(g, padrao) for g, (_, padrao) in zip(grupos, termos)]
        else:
            juntos = set.intersection(*grupos)
            for _, padrao in termos:
                juntos = self._respeitar_acento(juntos, padrao)
            grupos = [juntos] * len(termos)
        return set.union(*grupos), [len(g) for g in grupos]

    def palavras_para_delphi(self, pedido):
        """Primeira linha: total, sermoes no indice, 1 se so achou pedacos de palavras e contagem
        por palavra. Depois, um paragrafo por linha: codigo do sermao, numero e texto.
        Os campos sao separados por tabulacao."""
        ids, contagens, pedacos = self.buscar_palavras(
            [p for p in (pedido.get("palavras") or "").split("|") if p], pedido.get("frase") or "",
            int(pedido.get("modo") or 0), int(pedido.get("ano_ini") or 0), int(pedido.get("ano_fim") or 9999),
            int(pedido.get("ordem") or 0))
        mostrar = ids[:int(pedido.get("limite") or 600)]
        dados = self._paragrafos(mostrar)
        linhas = ["%d\t%d\t%d\t%s" % (len(ids), len(self.titulos), pedacos, ",".join(map(str, contagens)))]
        for i in mostrar:
            _id, codigo, _titulo, _ano, _data, _local, paragrafo, texto = dados[i]
            linhas.append("%s\t%d\t%s" % (codigo, paragrafo, texto.translate(_PARA_O_DELPHI).strip()))
        return "\n".join(linhas) + "\n"

    # --- pesquisa ----------------------------------------------------------

    def buscar(self, consulta, api_key="", local_only=False):
        if not self.ensure_open():
            return {"success": False, "final": True, "aviso": "Índice das mensagens não disponível.",
                    "resultados": []}
        local = entender_pergunta(consulta)
        guardada = obter_cache_ia(self.conn, consulta)
        if guardada:
            return self._responder_ia(guardada)
        candidatos = self.recuperar(local)
        chave = (api_key or "").strip() or ler_api_key_config()
        if not chave:
            return self._responder_local(local, candidatos, ErroIA("sem_chave"))
        if local_only:
            return self._responder_local(local, candidatos)
        try:
            resposta = self._pesquisar_com_ia(consulta, local, candidatos, chave)
        except ErroIA as e:
            return self._responder_local(local, candidatos, e)
        if not resposta["itens"]:
            return self._responder_local(local, candidatos, aviso="A IA leu os trechos mais próximos e nenhum "
                                         "responde à pergunta. Tente descrever de outro jeito. Abaixo, os que "
                                         "têm mais palavras em comum." if candidatos else "")
        if resposta.pop("completa"):
            salvar_cache_ia(self.conn, consulta, resposta)
        return self._responder_ia(resposta)

    def _pesquisar_com_ia(self, consulta, local, candidatos, chave):
        modelos, plano = modelos_configurados(), local
        try:
            resposta, _ = consultar_gemini(modelos, chave, SISTEMA_PLANO, "PERGUNTA: " + consulta,
                                           ESQUEMA_PLANO, PRAZO_PLANO, ESPERA_PLANO)
            plano = plano_da_ia(resposta, local)
            candidatos = self._fundir(self.recuperar(plano), candidatos)
        except ErroIA as e:
            if e.tipo in ("chave", "internet"):
                raise   # nas outras falhas a avaliacao ainda pode dar certo com o plano local
        if not candidatos:
            return {"itens": []}

        destaques = self._palavras_destaque(plano, local)
        citam = self._citacoes(local.referencias)
        paragrafos = self._paragrafos(candidatos)
        linhas = []
        for n, i in enumerate(candidatos, 1):
            _, _, titulo, ano, _, _, num, texto = paragrafos[i]
            cita = " (%s)" % citam[i][1] if i in citam else ""
            linhas.append("[%d] %s (%s) §%s%s: %s" % (n, titulo, ano, num, cita, _recortar(texto, destaques)))
        avaliados, resumo, modelo, completa = self._avaliar(consulta, linhas, modelos, chave)
        so_passagem = bool(local.referencias) and not local.conceitos
        itens, posicao = self._conferir_itens(avaliados, candidatos, citam, so_passagem)
        resumo = _renumerar(resumo, posicao)
        if so_passagem and itens:
            resumo = self._contar_citacoes(local.referencias, citam, itens) + " " + resumo
        return {"itens": itens, "resumo": resumo.strip(), "modelo": modelo, "completa": completa,
                "destaques": self._destaques_presentes(plano, local, itens)}

    @staticmethod
    def _avaliar(consulta, linhas, modelos, chave):
        """A IA da nota aos trechos, em duas partes ao mesmo tempo: com os 80 numa chamada so ela
        parava cedo (de 6 a 25 itens para a mesma pergunta). O resumo sai da primeira parte, a dos
        mais bem colocados. Devolve (avaliacoes, resumo, modelo, leu todos?)."""
        def ler(ini, esquema):
            parte = linhas[ini:ini + TRECHOS_POR_LEITURA]
            # So a pergunta original: com a interpretacao do plano junto ("a sucessao de Elias"), a
            # IA deixava de fora justamente os trechos que leem a passagem pedida
            resposta, modelo = consultar_gemini(
                modelos, chave, SISTEMA_AVALIACAO, "PERGUNTA: %s\n\nTRECHOS:\n%s" % (consulta, "\n".join(parte)),
                esquema, PRAZO_AVALIACAO, ESPERA_AVALIACAO)
            # so valem os numeros desta parte: um numero inventado apontaria para outro trecho
            itens = [a for a in resposta.get("itens") or []
                     if isinstance(a, dict) and str(a.get("n")).isdigit() and ini < int(a["n"]) <= ini + len(parte)]
            return itens, str(resposta.get("resumo") or ""), modelo

        segunda = []

        def ler_segunda():
            try:
                segunda.append(ler(TRECHOS_POR_LEITURA, ESQUEMA_ITENS)[0])
            except ErroIA:
                pass   # fica a primeira parte, e a resposta nao vai para o cache

        thread = threading.Thread(target=ler_segunda, daemon=True)
        ha_segunda = len(linhas) > TRECHOS_POR_LEITURA
        if ha_segunda:
            thread.start()
        itens, resumo, modelo = ler(0, ESQUEMA_AVALIACAO)
        if ha_segunda:
            thread.join(ESPERA_SEGUNDA_PARTE)
        return itens + (segunda[0] if segunda else []), resumo, modelo, bool(segunda) or not ha_segunda

    def _conferir_itens(self, avaliados, candidatos, citam, so_passagem):
        """Fica so com numeros que foram mesmo enviados. Paragrafos colados do mesmo sermao viram
        um so (o leitor da tela ja mostra os vizinhos). Trecho que a IA achou util e cita a passagem
        digitada responde a pergunta: vai para a nota 3. Se a pergunta e so sobre a passagem
        ("onde ele usou II Reis 2?"), a nota 3 fica para quem le a passagem, depois quem cita, e
        entram tambem os que a IA esqueceu; quem so conta a mesma historia fica com 2.
        Devolve (itens, numero -> posicao)."""
        itens, posicao, por_sermao, validos, reserva = [], {}, collections.Counter(), [], 0
        for a in avaliados:
            try:
                n, nota = int(a.get("n") or 0), min(3, int(a.get("nota") or 0))
            except (AttributeError, TypeError, ValueError):
                continue
            if 1 <= n <= len(candidatos) and nota >= 2:
                forca = citam.get(candidatos[n - 1], (0, ""))[0]
                final = 3 if forca >= 2 else 2 if so_passagem else nota
                ordem = (-final, -forca if forca >= 2 else 0, -nota) if so_passagem else (-nota, forca < 2)
                validos.append((ordem, final, n, str(a.get("motivo") or "").strip()))
        if so_passagem and validos:
            vistos = {candidatos[v[2] - 1] for v in validos}
            for n, i in enumerate(candidatos, 1):
                forca, rotulo = citam.get(i, (0, ""))
                vizinho = any(j in vistos and self.sermao[j] == self.sermao[i] for j in (i - 1, i, i + 1))
                if forca in (2, 4) and not vizinho:
                    # quem so cita e a IA nao escolheu vai para o fim (pode ser citacao de passagem),
                    # mas com lugar reservado: os que so contam a historia nao o tiram da lista
                    final, posto = (3, -forca) if forca == 4 else (2, 1)
                    reserva += posto == 1
                    validos.append(((-final, posto, 0), final, n, "C" + rotulo[1:]))
        validos.sort(key=lambda v: v[0])   # estavel: no empate vale a ordem da IA
        for _, nota, n, motivo in validos:
            if n in posicao:
                continue
            idp = candidatos[n - 1]
            sermao = self.sermao[idp]
            teto = MAX_RESULTADOS - (reserva if citam.get(idp, (0, ""))[0] < 2 else 0)
            vizinho = next((k for k, it in enumerate(itens, 1)
                            if abs(it[0] - idp) <= 1 and self.sermao[it[0]] == sermao), 0)
            if vizinho:
                posicao[n] = vizinho
            elif por_sermao[sermao] < MAX_RESULTADOS_SERMAO and len(itens) < teto:
                por_sermao[sermao] += 1
                itens.append([idp, nota, motivo])
                posicao[n] = len(itens)
        return itens, posicao

    def _contar_citacoes(self, referencias, citam, itens):
        """Frase do programa, e nao da IA: em quantos lugares a passagem foi citada. A lista tem
        teto, e quem pergunta "onde ele usou" precisa saber que ha mais."""
        nomes = " e ".join(dict.fromkeys(rotulo_referencia(r.livro, r.cap, r.v1, r.v2) for r in referencias))
        ids = [i for i, (forca, _) in citam.items() if forca in (2, 4)]
        if not ids:
            return "Nenhuma citação de %s foi encontrada; abaixo, trechos do mesmo assunto." % nomes
        sermoes = len({self.sermao[i] for i in ids})
        mostrados = {i[0] for i in itens}
        falta = any(not mostrados & {i - 1, i, i + 1} for i in ids)
        return "%s em %d parágrafo%s de %d serm%s%s" % (
            nomes + (" foram encontrados" if " e " in nomes else " foi encontrado"), len(ids), "s" * (len(ids) > 1),
            sermoes, "ões" if sermoes > 1 else "ão", "; aqui estão os principais." if falta else ".")

    @staticmethod
    def _palavras_destaque(plano, local):
        """Radicais que mostram por que o trecho apareceu (para recortar e para marcar na tela)."""
        saida = [p for r in local.referencias for p in _palavras(NOMES_LIVROS[r.livro]) if len(p) >= 4]
        for termos, peso in sorted(plano.conceitos, key=lambda c: -c[1]) + local.conceitos:
            for p in (p for t in termos for p in _palavras(t) if peso > 1):
                if len(p) >= 4 and p not in VAZIAS and p not in DA_PERGUNTA:
                    rad = _radical(p)[0]
                    p = rad if len(rad) >= 5 else p
                    if p not in saida:
                        saida.append(p)
        return saida

    def _destaques_presentes(self, plano, local, itens):
        """Radicais presentes nos resultados. O programa marca toda palavra que CONTEM o termo
        ('capa' marcaria 'capaz' e 'escapar'), entao sai o termo que mais erra do que acerta."""
        paragrafos = self._paragrafos([i[0] for i in itens])
        textos = collections.Counter(p for r in paragrafos.values() for p in _palavras(r[7]))
        saida = []
        for rad in self._palavras_destaque(plano, local):
            certas = sum(q for p, q in textos.items()
                         if p in (rad, rad + "s") or (len(rad) >= 5 and p.startswith(rad)))
            if certas and 2 * certas > sum(q for p, q in textos.items() if rad in p):
                saida.append(rad)
        return saida[:16]

    # --- resposta ----------------------------------------------------------

    def _montar(self, itens):
        paragrafos = self._paragrafos([i[0] for i in itens])
        resultados = []
        for pos, (idp, nota, motivo) in enumerate(itens):
            _, codigo, titulo, ano, data, local, num, texto = paragrafos[idp]
            resultados.append({
                "score": 1000 - pos, "id_mensagem": 0, "codigo": codigo, "titulo": titulo, "ano": ano,
                "data": data, "local": local, "paragrafo": num, "nota": nota, "motivo": motivo, "texto": texto})
        return resultados

    def _responder_ia(self, resposta):
        return {"success": True, "modo": "ia", "final": True, "aviso": "", "detalhe": resposta.get("modelo") or "",
                "resumo": resposta.get("resumo") or "", "destaques": resposta.get("destaques") or [],
                "resultados": self._montar(resposta.get("itens") or [])}

    def _responder_local(self, plano, candidatos, erro=None, aviso=None):
        """Resultado sem IA. Sem resumo: nao se finge uma resposta que ninguem leu.
        Sem erro nem aviso e a primeira passada, e a resposta da IA ainda vem."""
        citam = self._citacoes(plano.referencias)
        itens, usados, por_sermao = [], set(), collections.Counter()
        for idp in candidatos:
            sermao = self.sermao[idp]
            if por_sermao[sermao] >= MAX_RESULTADOS_SERMAO or usados & {idp - 2, idp - 1, idp + 1, idp + 2}:
                continue
            por_sermao[sermao] += 1
            usados.add(idp)
            forca, rotulo = citam.get(idp, (0, ""))
            itens.append((idp, 0, "C" + rotulo[1:] if forca and forca != 3 else ""))
            if len(itens) == MAX_RESULTADOS_LOCAL:
                break
        return {"success": True, "modo": "local", "final": erro is not None or aviso is not None,
                "aviso": erro.para_usuario() if erro else aviso or "", "detalhe": erro.detalhe if erro else "",
                "resumo": "", "destaques": self._destaques_presentes(plano, plano, itens),
                "resultados": self._montar(itens)}


def _recortar(texto, palavras, tamanho=CARACTERES_TRECHO):
    """Pedaco do paragrafo que reune mais palavras procuradas."""
    texto = re.sub(r"\s+", " ", texto).strip()
    if len(texto) <= tamanho:
        return texto
    norm = normalizar(texto)
    achadas = [(m.start(), p) for p in palavras for m in re.finditer(r"\b" + re.escape(p), norm)]
    melhor, inicio = 0, 0
    for pos, _ in sorted(achadas):
        ini = max(0, min(pos - 80, len(texto) - tamanho))
        distintas = len({p for q, p in achadas if ini <= q < ini + tamanho - 10})
        if distintas > melhor:
            melhor, inicio = distintas, ini
    return ("…" if inicio else "") + texto[inicio:inicio + tamanho] + ("…" if inicio + tamanho < len(texto) else "")


def _renumerar(resumo, posicao):
    """Troca [numero do trecho enviado] pela posicao do cartao na tela; citacao invalida sai."""
    def trocar(m):
        novos = []
        for n in re.findall(r"\d+", m.group(1)):
            p = posicao.get(int(n))
            if p and p not in novos:
                novos.append(p)
        return "[%s]" % ", ".join(map(str, sorted(novos))) if novos else ""
    s = re.sub(r"\[([\d\s,;e]+)\]", trocar, resumo)
    s = re.sub(r"(\[[\d, ]+\])(?:,? (?:e )?(\[[\d, ]+\]))+", lambda m: "[%s]" % ", ".join(
        map(str, sorted({int(n) for n in re.findall(r"\d+", m.group(0))}))), s)
    return re.sub(r"\s+([.,;:])", r"\1", re.sub(r"\s{2,}", " ", s)).strip()


# ---------------------------------------------------------------------------
# Saida para o Delphi, daemon e linha de comando
# ---------------------------------------------------------------------------

def formatar_json_delphi(resultado):
    """Um resultado por linha, comecando em "score", como o parser do Delphi 7 espera."""
    def texto(campo):
        return json.dumps(_limpar_texto_json_delphi(resultado.get(campo)), ensure_ascii=False)

    itens = resultado.get("resultados") or []
    linhas = [
        "{",
        '  "success": %s,' % json.dumps(bool(resultado.get("success"))),
        '  "modo": %s,' % texto("modo"),
        '  "final": "%s",' % ("sim" if resultado.get("final") else "nao"),
        '  "aviso": %s,' % texto("aviso"),
        '  "detalhe": %s,' % texto("detalhe"),
        '  "destaques": %s,' % json.dumps("|".join(resultado.get("destaques") or []), ensure_ascii=False),
        '  "resumo": %s,' % texto("resumo"),
        '  "total_encontrados": %d,' % len(itens),
        '  "resultados": [',
    ]
    for k, r in enumerate(itens):
        obj = {c: int(r.get(c) or 0) if c in ("score", "id_mensagem", "ano", "paragrafo", "nota")
               else _limpar_texto_json_delphi(r.get(c))
               for c in ("score", "id_mensagem", "codigo", "titulo", "ano", "data", "local", "paragrafo",
                         "nota", "motivo", "texto")}
        linhas.append("    %s%s" % (json.dumps(obj, ensure_ascii=False, separators=(", ", ": ")),
                                    "," if k < len(itens) - 1 else ""))
    linhas += ["  ]", "}"]
    return "\n".join(linhas)


def gravar_saida_arquivo(output_file, json_str):
    if not output_file:
        return
    with open(output_file, "w", encoding="cp1252", errors="replace") as f:
        f.write(json_str)


def executar_daemon():
    """Worker persistente: zero cold-start de Python/SQLite durante o culto."""
    try:
        sys.stdin.reconfigure(encoding="utf-8", errors="replace")
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    except Exception:
        pass

    # So as respostas vao para o Delphi; o que a montagem do indice imprime vai para o stderr
    canal, sys.stdout = sys.stdout, sys.stderr

    def responder(obj):
        canal.write(json.dumps(obj, ensure_ascii=False) + "\n")
        canal.flush()

    eng = WmbSearchEngine()
    eng.ensure_open()
    for raw_line in sys.stdin:
        line = raw_line.strip()
        if not line:
            continue
        if line.upper() in ("QUIT", "EXIT"):
            break
        req = {}
        try:
            req = json.loads(line)
            if req.get("cmd") == "quit":
                break
            if req.get("cmd") == "ping":
                responder({"ok": True})
                continue
            out_file = (req.get("out") or "").strip()
            if req.get("cmd") == "palavras":
                if not eng.ensure_open():
                    raise RuntimeError("indice indisponivel")
                gravar_saida_arquivo(out_file, eng.palavras_para_delphi(req))
                responder({"ok": True, "id": req.get("id")})
                continue
            q = (req.get("q") or "").strip()
            if q:
                res = eng.buscar(q, api_key=req.get("api_key") or "", local_only=bool(req.get("local_only")))
            else:
                res = {"success": False, "final": True, "aviso": "Consulta vazia."}
            gravar_saida_arquivo(out_file, formatar_json_delphi(res))
            responder({"ok": True, "id": req.get("id"), "out": out_file})
        except Exception as e:
            responder({"ok": False, "id": req.get("id"), "error": str(e)})
    eng.close()


def _ler_texto(caminho):
    for enc in ("utf-8-sig", "cp1252"):
        try:
            with open(caminho, "r", encoding=enc) as f:
                return f.read().strip()
        except UnicodeDecodeError:
            continue
    return ""


def main():
    if "--daemon" in sys.argv:
        executar_daemon()
        return
    if len(sys.argv) < 2:
        print("Uso: python gemini_wmb_search.py <pergunta | -q pergunta.txt | --daemon> "
              "[--local-only] [--key-file chave.txt] [-o saida.json]")
        return

    consulta = api_key = saida = arq_consulta = arq_chave = ""
    local_only = False
    args = iter(sys.argv[1:])
    for arg in args:
        if arg in ("-o", "--output"):
            saida = next(args, "")
        elif arg in ("-q", "--query-file"):
            arq_consulta = next(args, "")
        elif arg == "--key-file":
            arq_chave = next(args, "")
        elif arg == "--local-only":
            local_only = True
        elif not consulta:
            consulta = arg
        elif not api_key:
            api_key = arg

    if arq_chave and os.path.exists(arq_chave):
        try:
            api_key = _ler_texto(arq_chave)
        finally:
            try:
                os.remove(arq_chave)
            except OSError:
                pass
    if arq_consulta and os.path.exists(arq_consulta):
        consulta = _ler_texto(arq_consulta)

    if consulta.strip():
        eng = WmbSearchEngine()
        try:
            resultado = eng.buscar(consulta.strip(), api_key=api_key, local_only=local_only)
        finally:
            eng.close()
    else:
        resultado = {"success": False, "final": True, "aviso": "Consulta vazia."}

    json_str = formatar_json_delphi(resultado)
    gravar_saida_arquivo(saida, json_str)
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except Exception:
        pass
    print(json_str)


if __name__ == "__main__":
    main()
