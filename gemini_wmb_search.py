# -*- coding: utf-8 -*-
"""
gemini_wmb_search.py
Motor de busca hibrida de ultra-alto desempenho e precisao cirurgica para as mensagens de William M. Branham.
Executado pelo Delphi Letras Utility (modo CLI ou Daemon persistente sem cold-start).
- Descriptografia nativa Windows DPAPI / cifra simetrica de LetrasConfig.ini (P-02)
- Tabela virtual fts5vocab para calculo IDF instantaneo em 1 query (< 1 ms)
- Cache SQLite LRU persistente (wmb_ia_cache) para respostas teologicas do Gemini
- Modo --daemon via JSONL (stdin/stdout) mantendo conexao e catalogo aquecidos em RAM
"""

import os
import sys
import json
import time
import hashlib
import sqlite3
import re
import math
import ctypes
from ctypes import wintypes
import urllib.request
import urllib.error

ROOT_DIR = os.path.dirname(os.path.abspath(__file__))
DATA_DIR = os.path.join(ROOT_DIR, "DATA")
DATA_JSON = os.path.join(DATA_DIR, "mensagens_wmb_completo.json")
DB_PATH = os.path.join(DATA_DIR, "wmb_index.db")
CONFIG_INI = os.path.join(ROOT_DIR, "LetrasConfig.ini")
GEMINI_SEC_ENTROPY = b"LETRAS_GEMINI_SEC_2026"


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


def ler_api_key_config():
    k = os.environ.get("GEMINI_API_KEY") or os.environ.get("GOOGLE_API_KEY")
    if k and not k.strip().startswith(("DPAPI:", "ENC:")):
        return k.strip()

    if os.path.exists(CONFIG_INI):
        try:
            with open(CONFIG_INI, "r", encoding="cp1252", errors="ignore") as f:
                for line in f:
                    line = line.strip()
                    if line.startswith("GeminiApiKey=") or line.startswith("ApiKey="):
                        val = line.split("=", 1)[1].strip()
                        if not val:
                            continue
                        if val.startswith("DPAPI:"):
                            dec = desproteger_dpapi_windows(val[6:], GEMINI_SEC_ENTROPY)
                            if dec:
                                return dec
                        elif not val.startswith("ENC:"):
                            return val
        except Exception:
            pass
    return ""


def normalizar(texto):
    if not texto:
        return ""
    texto = texto.lower()
    mapa = {
        'á': 'a', 'à': 'a', 'ã': 'a', 'â': 'a', 'é': 'e', 'ê': 'e',
        'í': 'i', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ú': 'u', 'ü': 'u',
        'ç': 'c'
    }
    for k, v in mapa.items():
        texto = texto.replace(k, v)
    return re.sub(r'[^a-z0-9\s]', ' ', texto)


STOP_WORDS = {
    'a', 'o', 'os', 'as', 'um', 'uma', 'uns', 'umas', 'de', 'do', 'da', 'dos', 'das',
    'em', 'no', 'na', 'nos', 'nas', 'por', 'pelo', 'pela', 'pelos', 'pelas', 'para', 'pra',
    'com', 'como', 'que', 'qual', 'quais', 'quando', 'onde', 'quem', 'e', 'ou', 'se', 'mas',
    'ele', 'ela', 'eles', 'elas', 'eu', 'voce', 'irmao', 'branham', 'mensagem', 'mensagens',
    'fala', 'falou', 'diz', 'disse', 'sobre', 'apos', 'depois', 'ter', 'tinha', 'foi', 'era',
    'estava', 'estavam', 'teve', 'deus', 'senhor', 'quase', 'num', 'numa', 'coisa', 'dia',
    'muito', 'pouco', 'bem', 'aqui', 'ali', 'isso', 'aquilo', 'ser', 'algo', 'tudo'
}


def extrair_termos_chave(texto):
    norm = normalizar(texto)
    return [w for w in norm.split() if (len(w) > 2 or w.isdigit()) and w not in STOP_WORDS]


def garantir_indice_fts5():
    """Garante que o banco de dados wmb_index.db esteja criado e indexado."""
    if os.path.exists(DB_PATH) and os.path.getsize(DB_PATH) > 1024 * 1024:
        return True
    try:
        import build_wmb_index
        return build_wmb_index.build_index(DATA_JSON, DB_PATH)
    except Exception as e:
        print(f"[AVISO] Falha ao construir indice FTS5 automaticamente: {e}", file=sys.stderr)
        return False


def garantir_estruturas_auxiliares(conn):
    cur = conn.cursor()
    try:
        cur.execute("CREATE VIRTUAL TABLE IF NOT EXISTS wmb_vocab USING fts5vocab(wmb_fts, row);")
        cur.execute("""
        CREATE TABLE IF NOT EXISTS wmb_ia_cache (
            query_hash TEXT PRIMARY KEY,
            query_norm TEXT,
            response_json TEXT,
            updated_at INTEGER
        );
        """)
        conn.commit()
    except Exception:
        pass


def obter_cache_ia(conn, consulta):
    if conn is None:
        return None
    norm = " ".join(normalizar(consulta).split())
    if not norm:
        return None
    qhash = hashlib.sha256(norm.encode("utf-8")).hexdigest()
    try:
        cur = conn.cursor()
        cur.execute(
            "SELECT response_json, updated_at FROM wmb_ia_cache WHERE query_hash = ?",
            (qhash,),
        )
        row = cur.fetchone()
        if row and row[0]:
            # Cache valido por 45 dias
            if int(time.time()) - int(row[1] or 0) <= 45 * 86400:
                return json.loads(row[0])
    except Exception:
        pass
    return None


def salvar_cache_ia(conn, consulta, gemini_dict):
    if conn is None or not gemini_dict:
        return
    norm = " ".join(normalizar(consulta).split())
    if not norm:
        return
    qhash = hashlib.sha256(norm.encode("utf-8")).hexdigest()
    try:
        cur = conn.cursor()
        cur.execute(
            """
            INSERT OR REPLACE INTO wmb_ia_cache (query_hash, query_norm, response_json, updated_at)
            VALUES (?, ?, ?, ?)
            """,
            (qhash, norm[:240], json.dumps(gemini_dict, ensure_ascii=False), int(time.time())),
        )
        conn.commit()
    except Exception:
        pass


def sanitizar_token_fts(termo):
    norm = normalizar(termo)
    tokens = [w for w in norm.split() if w and w.upper() not in ("AND", "OR", "NOT", "NEAR")]
    return " ".join(tokens).strip()


def consultar_gemini_api(api_key, consulta, conn=None):
    """Consulta cache local primeiro; caso ausente, consulta modelos Gemini com fallback."""
    cached = obter_cache_ia(conn, consulta)
    if cached:
        return cached

    modelos = [
        "gemini-2.5-flash",
        "gemini-2.5-flash-lite",
        "gemini-2.0-flash",
        "gemini-flash-latest"
    ]

    system_instruction = (
        "Você é o maior arquivista e teólogo especialista nas 1200 pregações de William Marrion Branham. "
        "O usuário descreverá uma história, relato biográfico, profecia, visão, doutrina ou pergunta em linguagem natural. "
        "Sua tarefa é identificar com máxima acurácia os sermões exatos onde o relato ocorre, o parágrafo estimado, "
        "as frases textuais pronunciadas, e os pares conceituais chave para localização no texto.\n"
        "Responda estritamente em JSON puro com a seguinte estrutura:\n"
        "{\n"
        '  "resumo": "Explicação teológica e histórica precisa do contexto da mensagem e ensinamento.",\n'
        '  "mensagens": [\n'
        '    {\n'
        '      "titulo_pt": "Título em português (ex: A SEMENTE DA SERPENTE)",\n'
        '      "ano": 1958,\n'
        '      "paragrafo_estimado": 133,\n'
        '      "frases_exatas": ["comer uma maçã", "árvore frutífera", "fruto proibido"]\n'
        '    }\n'
        '  ],\n'
        '  "frases_exatas": ["frase marcante 1", "frase marcante 2"],\n'
        '  "pares_conceito": [["termoA", "termoB"], ["termoC", "termoD"]],\n'
        '  "termos_raros": ["palavra_rara1", "nome_proprio"]\n'
        "}"
    )

    payload = {
        "contents": [
            {
                "parts": [
                    {"text": system_instruction + "\n\nConsulta do usuário: " + consulta}
                ]
            }
        ],
        "generationConfig": {
            "temperature": 0.1,
            "responseMimeType": "application/json"
        }
    }

    data_bytes = json.dumps(payload).encode("utf-8")

    for mod in modelos:
        url = f"https://generativelanguage.googleapis.com/v1beta/models/{mod}:generateContent"
        try:
            req = urllib.request.Request(
                url,
                data=data_bytes,
                headers={
                    "Content-Type": "application/json",
                    "x-goog-api-key": api_key,
                }
            )
            with urllib.request.urlopen(req, timeout=12) as resp:
                data = json.loads(resp.read().decode("utf-8"))
                txt = data["candidates"][0]["content"]["parts"][0]["text"]
                parsed = json.loads(txt)
                if isinstance(parsed, dict):
                    salvar_cache_ia(conn, consulta, parsed)
                    return parsed
        except Exception:
            continue
    return None


def casar_titulo_catalogo(tit_gemini, catalogo_titulos):
    """Localiza o titulo no catalogo com rigor de similaridade (exige >= 75% dos tokens)."""
    alvo = set(extrair_termos_chave(tit_gemini))
    if not alvo:
        return []

    matches = []
    for item_cat in catalogo_titulos:
        cod, tit, ano, tit_words = item_cat
        if not tit_words:
            continue
        inter = len(alvo.intersection(tit_words))
        ratio = inter / len(alvo)
        if ratio >= 0.75:
            jaccard = inter / len(alvo.union(tit_words))
            matches.append((cod, tit, ano, ratio, jaccard))

    matches.sort(key=lambda x: (x[3], x[4]), reverse=True)
    return [(m[0], m[1], m[2]) for m in matches]


def _limpar_texto_json_delphi(val):
    if val is None:
        return ""
    s = str(val)
    return (
        s.replace("\r", " ")
        .replace("\n", " ")
        .replace("\t", " ")
        .replace("{", "(")
        .replace("}", ")")
        .strip()
    )


class WmbSearchEngine:
    """Mantem conexao SQLite, total_docs e catalogo pre-tokenizado em RAM."""

    def __init__(self):
        self.conn = None
        self.total_docs = 1
        self.catalogo_titulos = []
        self.has_vocab = False

    def ensure_open(self):
        if self.conn is not None:
            return True
        if not garantir_indice_fts5():
            return False
        self.conn = sqlite3.connect(DB_PATH)
        garantir_estruturas_auxiliares(self.conn)
        cur = self.conn.cursor()
        cur.execute("SELECT COUNT(*) FROM wmb_paragrafos")
        self.total_docs = max(1, cur.fetchone()[0])

        cur.execute("SELECT DISTINCT codigo, titulo, ano FROM wmb_paragrafos")
        raw_cat = cur.fetchall()
        self.catalogo_titulos = [
            (cod, tit, ano, frozenset(extrair_termos_chave(tit)))
            for cod, tit, ano in raw_cat
        ]

        try:
            cur.execute("SELECT term, doc FROM wmb_vocab LIMIT 1")
            cur.fetchone()
            self.has_vocab = True
        except Exception:
            self.has_vocab = False
        return True

    def close(self):
        if self.conn is not None:
            try:
                self.conn.close()
            except Exception:
                pass
            self.conn = None

    def obter_idfs_em_lote(self, termos_candidatos):
        if not termos_candidatos:
            return []
        cur = self.conn.cursor()
        word_idfs = []
        if self.has_vocab:
            placeholders = ",".join(["?"] * len(termos_candidatos))
            cur.execute(
                f"SELECT term, doc FROM wmb_vocab WHERE term IN ({placeholders})",
                tuple(termos_candidatos),
            )
            counts = {row[0]: int(row[1]) for row in cur.fetchall()}
            for w in termos_candidatos:
                cnt = counts.get(w, 0)
                if cnt > 0:
                    idf = math.log(self.total_docs / (cnt + 1.0))
                    word_idfs.append((w, idf, cnt))
        else:
            for w in termos_candidatos:
                try:
                    cur.execute("SELECT count(*) FROM wmb_fts WHERE wmb_fts MATCH ?", (f'"{w}"',))
                    cnt = cur.fetchone()[0]
                    if cnt > 0:
                        idf = math.log(self.total_docs / (cnt + 1.0))
                        word_idfs.append((w, idf, cnt))
                except Exception:
                    pass
        word_idfs.sort(key=lambda x: x[1], reverse=True)
        return word_idfs

    def buscar(self, consulta, api_key="", local_only=False):
        if not self.ensure_open():
            return {
                "success": False,
                "resumo": "Indice de mensagens nao disponivel.",
                "total_encontrados": 0,
                "resultados": [],
            }

        gemini_result = None
        if not local_only:
            eff_key = (api_key or "").strip()
            if eff_key.startswith("DPAPI:"):
                eff_key = desproteger_dpapi_windows(eff_key[6:], GEMINI_SEC_ENTROPY)
            if not eff_key:
                eff_key = ler_api_key_config()
            if eff_key:
                try:
                    gemini_result = consultar_gemini_api(eff_key, consulta, self.conn)
                except Exception:
                    gemini_result = None

        return self._executar_busca_com_conn(consulta, gemini_result)

    def _executar_busca_com_conn(self, consulta, gemini_result=None):
        cur = self.conn.cursor()
        palavras_consulta = extrair_termos_chave(consulta)
        cands = {}

        frases_exatas = []
        pares_conceito = []
        termos_raros_gemini = set()
        mensagens_gemini = []

        if gemini_result:
            if "frases_exatas" in gemini_result:
                for fr in gemini_result["frases_exatas"]:
                    if fr and len(fr.strip()) > 3:
                        frases_exatas.append(normalizar(fr.strip()))
            if "pares_conceito" in gemini_result:
                for par in gemini_result["pares_conceito"]:
                    if isinstance(par, list) and len(par) >= 2:
                        p1 = normalizar(par[0]).strip()
                        p2 = normalizar(par[1]).strip()
                        if p1 and p2:
                            pares_conceito.append((p1, p2))
            if "termos_raros" in gemini_result:
                for tr in gemini_result["termos_raros"]:
                    ntr = normalizar(tr).strip()
                    if ntr and ntr not in STOP_WORDS and len(ntr) > 2:
                        termos_raros_gemini.add(ntr)
            if "mensagens" in gemini_result:
                mensagens_gemini = gemini_result["mensagens"]

        termos_candidatos = list(dict.fromkeys(palavras_consulta + list(termos_raros_gemini)))
        word_idfs = self.obter_idfs_em_lote(termos_candidatos)
        termos_ordenados = [w for w, idf, cnt in word_idfs]

        ancoras_principais = [w for w, idf, cnt in word_idfs if cnt < 300]
        ancora_topo = ancoras_principais[0] if ancoras_principais else (termos_ordenados[0] if termos_ordenados else "")

        if len(termos_ordenados) >= 2:
            rarest = termos_ordenados[0]
            for other in termos_ordenados[1:4]:
                pares_conceito.append((rarest, other))

        titulos_alvo_codigos = set()
        for m in mensagens_gemini:
            tit_pt = m.get("titulo_pt", "")
            p_est = int(m.get("paragrafo_estimado") or 0)
            fr_list = [normalizar(x) for x in m.get("frases_exatas", []) if x]
            frases_exatas.extend(fr_list)

            matched_sermons = casar_titulo_catalogo(tit_pt, self.catalogo_titulos)
            for cod, tit, ano in matched_sermons[:1]:
                titulos_alvo_codigos.add(cod)
                if p_est > 0:
                    p_min = max(1, p_est - 10)
                    p_max = p_est + 10
                    cur.execute(
                        """
                        SELECT codigo, titulo, ano, data, local, paragrafo, texto
                        FROM wmb_paragrafos
                        WHERE codigo = ? AND paragrafo BETWEEN ? AND ?
                        """,
                        (cod, p_min, p_max),
                    )
                    for r in cur.fetchall():
                        c_cod, c_tit, c_ano, c_dt, c_loc, c_par, c_txt = r
                        txt_norm = normalizar(c_txt)
                        has_anchor = (ancora_topo and ancora_topo in txt_norm) or any(fr in txt_norm for fr in fr_list)
                        if has_anchor:
                            diff = abs(c_par - p_est)
                            prox_bonus = max(30, 140 - (diff * 10))
                            cands[(c_cod, c_par)] = {
                                "score": 220 + prox_bonus,
                                "id_mensagem": 0,
                                "codigo": c_cod,
                                "titulo": c_tit,
                                "ano": c_ano,
                                "data": c_dt,
                                "local": c_loc,
                                "paragrafo": c_par,
                                "texto": c_txt,
                            }

        fts_queries = []
        for fr in frases_exatas[:4]:
            fr_clean = sanitizar_token_fts(fr)
            if fr_clean:
                fts_queries.append(f'"{fr_clean}"')

        for p1, p2 in pares_conceito[:6]:
            p1_clean = sanitizar_token_fts(p1)
            p2_clean = sanitizar_token_fts(p2)
            if p1_clean and p2_clean:
                fts_queries.append(f'NEAR("{p1_clean}" "{p2_clean}", 15)')

        termos_fts = [sanitizar_token_fts(t) for t in termos_ordenados]
        termos_fts = [t for t in termos_fts if t]
        if len(termos_fts) >= 2:
            fts_queries.append(f'("{termos_fts[0]}" AND "{termos_fts[1]}")')
            if len(termos_fts) >= 3:
                fts_queries.append(f'("{termos_fts[0]}" AND "{termos_fts[2]}")')

        for t in termos_fts[:5]:
            fts_queries.append(f'"{t}"')

        if fts_queries:
            match_expr = " OR ".join(fts_queries)
            try:
                cur.execute(
                    """
                    SELECT p.codigo, p.titulo, p.ano, p.data, p.local, p.paragrafo, p.texto, bm25(wmb_fts) as rank
                    FROM wmb_fts f
                    JOIN wmb_paragrafos p ON p.id = f.rowid
                    WHERE wmb_fts MATCH ?
                    ORDER BY rank
                    LIMIT 70;
                    """,
                    (match_expr,),
                )
                for r in cur.fetchall():
                    cod, tit, ano, dt, loc, par, txt, bm25_rank = r
                    key = (cod, par)
                    txt_norm = normalizar(txt)
                    score = max(15, int(abs(bm25_rank) * 8))

                    matched_cnt = 0
                    has_ancora = False
                    for w, idf, cnt in word_idfs:
                        if w in txt_norm:
                            score += int(idf * 35)
                            matched_cnt += 1
                            if w in ancoras_principais:
                                has_ancora = True

                    for fr in frases_exatas:
                        if fr and fr in txt_norm:
                            score += 260

                    if has_ancora and matched_cnt >= 2:
                        score += 180

                    for p1, p2 in pares_conceito:
                        if p1 in txt_norm and p2 in txt_norm:
                            score += 130

                    if cod in titulos_alvo_codigos:
                        score += 120

                    if key in cands:
                        cands[key]["score"] += score
                    else:
                        cands[key] = {
                            "score": score,
                            "id_mensagem": 0,
                            "codigo": cod,
                            "titulo": tit,
                            "ano": ano,
                            "data": dt,
                            "local": loc,
                            "paragrafo": par,
                            "texto": txt,
                        }
            except Exception:
                pass

        paragrafos_por_codigo = {}
        for (cod, par), item in cands.items():
            if cod not in paragrafos_por_codigo:
                paragrafos_por_codigo[cod] = {}
            paragrafos_por_codigo[cod][par] = item

        for cod, pars in paragrafos_por_codigo.items():
            for par, item in pars.items():
                if (par - 1) in pars or (par + 1) in pars:
                    item["score"] += 35

        sorted_cands = sorted(cands.values(), key=lambda x: x["score"], reverse=True)
        agrupados = []
        mensagens_vistas = set()

        for item in sorted_cands:
            cod = item["codigo"]
            if cod not in mensagens_vistas:
                mensagens_vistas.add(cod)
                item["codigo"] = _limpar_texto_json_delphi(item.get("codigo", ""))
                item["titulo"] = _limpar_texto_json_delphi(item.get("titulo", ""))
                item["data"] = _limpar_texto_json_delphi(item.get("data", ""))
                item["local"] = _limpar_texto_json_delphi(item.get("local", ""))
                item["texto"] = _limpar_texto_json_delphi(item.get("texto", ""))
                agrupados.append(item)
            if len(agrupados) >= 8:
                break

        resumo_texto = ""
        if gemini_result and gemini_result.get("resumo"):
            resumo_texto = _limpar_texto_json_delphi(gemini_result["resumo"])
        elif agrupados:
            top = agrupados[0]
            resumo_texto = _limpar_texto_json_delphi(
                f"A pesquisa identificou ocorrências conceituais do tema pesquisado no sermão '{top['titulo']}' "
                f"(§{top['paragrafo']}) e em mensagens correlatas do mesmo período."
            )
        else:
            resumo_texto = "Nenhum parágrafo específico pôde ser correlacionado com essa consulta."

        return {
            "success": True,
            "resumo": resumo_texto,
            "total_encontrados": len(agrupados),
            "resultados": agrupados,
        }


def formatar_json_delphi(resultado):
    """Formata saida JSON com objetos de resultados em linha unica para facil parse do Delphi 7."""
    lines = [
        "{",
        f'  "success": {json.dumps(bool(resultado.get("success")))},',
        f'  "resumo": {json.dumps(_limpar_texto_json_delphi(resultado.get("resumo", "")), ensure_ascii=False)},',
        f'  "total_encontrados": {int(resultado.get("total_encontrados") or 0)},',
        '  "resultados": ['
    ]
    res_list = resultado.get("resultados") or []
    for i, r in enumerate(res_list):
        comma = "," if i < len(res_list) - 1 else ""
        obj = {
            "score": int(r.get("score") or 0),
            "id_mensagem": int(r.get("id_mensagem") or 0),
            "codigo": _limpar_texto_json_delphi(r.get("codigo", "")),
            "titulo": _limpar_texto_json_delphi(r.get("titulo", "")),
            "ano": int(r.get("ano") or 0),
            "data": _limpar_texto_json_delphi(r.get("data", "")),
            "local": _limpar_texto_json_delphi(r.get("local", "")),
            "paragrafo": int(r.get("paragrafo") or 0),
            "texto": _limpar_texto_json_delphi(r.get("texto", "")),
        }
        lines.append(f"    {json.dumps(obj, ensure_ascii=False, separators=(', ', ': '))}{comma}")
    lines.append("  ]")
    lines.append("}")
    return "\n".join(lines)


def gravar_saida_arquivo(output_file, json_str):
    if not output_file:
        return
    try:
        with open(output_file, "w", encoding="cp1252", errors="replace") as f:
            f.write(json_str)
    except Exception:
        with open(output_file, "w", encoding="utf-8", errors="replace") as f:
            f.write(json_str)


def buscar_local_no_catalogo(consulta, gemini_result=None):
    eng = WmbSearchEngine()
    try:
        if not eng.ensure_open():
            return {"success": False, "resumo": "Indice de mensagens nao disponivel.", "total_encontrados": 0, "resultados": []}
        return eng._executar_busca_com_conn(consulta, gemini_result)
    finally:
        eng.close()


def executar_daemon():
    """Worker persistente: zero cold-start de Python/SQLite durante o culto."""
    try:
        sys.stdin.reconfigure(encoding="utf-8", errors="replace")
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    except Exception:
        pass

    eng = WmbSearchEngine()
    eng.ensure_open()

    for raw_line in sys.stdin:
        line = raw_line.strip()
        if not line:
            continue
        if line.upper() in ("QUIT", "EXIT"):
            break
        try:
            req = json.loads(line)
            if req.get("cmd") == "quit":
                break
            if req.get("cmd") == "ping":
                sys.stdout.write('{"ok":true}\n')
                sys.stdout.flush()
                continue
            q = (req.get("q") or "").strip()
            api_key = (req.get("api_key") or "").strip()
            local_only = bool(req.get("local_only", False))
            out_file = (req.get("out") or "").strip()

            if not q:
                res = {"success": False, "resumo": "Consulta vazia.", "total_encontrados": 0, "resultados": []}
            else:
                res = eng.buscar(q, api_key=api_key, local_only=local_only)

            json_str = formatar_json_delphi(res)
            if out_file:
                gravar_saida_arquivo(out_file, json_str)
            sys.stdout.write(json.dumps({"ok": True, "out": out_file}, ensure_ascii=False) + "\n")
            sys.stdout.flush()
        except Exception as e:
            sys.stdout.write(json.dumps({"ok": False, "error": str(e)}, ensure_ascii=False) + "\n")
            sys.stdout.flush()

    eng.close()


def main():
    if "--daemon" in sys.argv:
        executar_daemon()
        return

    if len(sys.argv) < 2:
        print(json.dumps({"error": "Uso: python gemini_wmb_search.py <termo|-q query.txt|--daemon> [api_key] [--key-file key.txt] [--local-only] [-o output.json]"}, ensure_ascii=False))
        return

    consulta = ""
    api_key = ""
    output_file = ""
    query_file = ""
    key_file = ""
    local_only = False

    idx = 1
    while idx < len(sys.argv):
        arg = sys.argv[idx]
        if arg in ("-o", "--output") and idx + 1 < len(sys.argv):
            output_file = sys.argv[idx + 1]
            idx += 2
        elif arg in ("-q", "--query-file") and idx + 1 < len(sys.argv):
            query_file = sys.argv[idx + 1]
            idx += 2
        elif arg == "--key-file" and idx + 1 < len(sys.argv):
            key_file = sys.argv[idx + 1]
            idx += 2
        elif arg == "--local-only":
            local_only = True
            idx += 1
        elif not consulta:
            consulta = arg
            idx += 1
        else:
            if not api_key:
                api_key = arg
            idx += 1

    if key_file and os.path.exists(key_file):
        try:
            for enc in ("utf-8-sig", "cp1252", "latin-1"):
                try:
                    with open(key_file, "r", encoding=enc) as kf:
                        api_key = kf.read().strip()
                    break
                except Exception:
                    continue
        finally:
            try:
                os.remove(key_file)
            except Exception:
                pass

    if query_file and os.path.exists(query_file):
        for enc in ("utf-8-sig", "cp1252", "latin-1"):
            try:
                with open(query_file, "r", encoding=enc) as qf:
                    consulta = qf.read().strip()
                break
            except Exception:
                continue

    if not consulta:
        err_payload = json.dumps(
            {"success": False, "resumo": "Consulta vazia.", "total_encontrados": 0, "resultados": []},
            ensure_ascii=False,
        )
        gravar_saida_arquivo(output_file, err_payload)
        print(err_payload)
        return

    eng = WmbSearchEngine()
    try:
        resultado = eng.buscar(consulta, api_key=api_key, local_only=local_only)
    finally:
        eng.close()

    json_str = formatar_json_delphi(resultado)
    gravar_saida_arquivo(output_file, json_str)

    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except Exception:
        pass
    print(json_str)


if __name__ == "__main__":
    main()
