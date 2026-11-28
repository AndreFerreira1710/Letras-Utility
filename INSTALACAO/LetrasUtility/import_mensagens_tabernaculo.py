import urllib.request
import urllib.parse
import json
import subprocess
import os
import sys
import shutil
import configparser
import time
from concurrent.futures import ThreadPoolExecutor, as_completed

ROOT_DIR = os.path.dirname(os.path.abspath(__file__))
JSON_CACHE = os.path.join(ROOT_DIR, "DATA", "mensagens_wmb_completo.json")


def resolve_firebird_config():
    cfg = configparser.ConfigParser()
    ini_path = os.path.join(ROOT_DIR, "LetrasConfig.ini")
    if os.path.exists(ini_path):
        cfg.read(ini_path, encoding="cp1252")
    fb_user = os.environ.get("FB_USER") or os.environ.get("ISC_USER") or cfg.get("FIREBIRD", "Usuario", fallback="").strip()
    fb_pass = os.environ.get("FB_PASSWORD") or os.environ.get("ISC_PASSWORD") or cfg.get("FIREBIRD", "Senha", fallback="").strip()
    if not fb_user or not fb_pass:
        raise RuntimeError("Configure FB_USER/FB_PASSWORD ou a secao [FIREBIRD] em LetrasConfig.ini antes de executar.")

    isql_exe = (
        os.environ.get("ISQL_EXE")
        or cfg.get("FIREBIRD", "IsqlExe", fallback="").strip()
        or shutil.which("isql")
        or r"C:\Firebird\Firebird_2_5\bin\isql.exe"
    )

    override_db = os.environ.get("LETRAS_FDB", "").strip()
    if override_db:
        targets = [override_db]
    else:
        targets = [
            os.path.join(ROOT_DIR, "DATA", "LETRAS.FDB"),
            os.path.join(ROOT_DIR, "INSTALACAO", "LetrasUtility", "DATA", "LETRAS.FDB"),
        ]
    return fb_user, fb_pass, isql_exe, targets

WIN1252_MAP = {
    "\u2018": "'",
    "\u2019": "'",
    "\u201c": '"',
    "\u201d": '"',
    "\u2013": "-",
    "\u2014": "-",
    "\u2026": "...",
    "\u00a0": " ",
}

def sanitize_cp1252(text, max_len=7800):
    if not text:
        return ""
    text = text.replace("\x00", "").replace("\r", " ").replace("\n", " ").strip()
    for k, v in WIN1252_MAP.items():
        text = text.replace(k, v)
    # Encode/decode through cp1252 replacing unsupported chars
    text = text.encode("cp1252", errors="replace").decode("cp1252")
    if len(text) > max_len:
        text = text[:max_len]
    return text.replace("'", "''")

def fetch_message_paragraphs(msg_meta):
    code = msg_meta.get("code", "")
    url = f"https://apibusca.tabernaculodafe.org.br/messageGetParagraphs?codeId={urllib.parse.quote(code)}"
    for attempt in range(4):
        try:
            req = urllib.request.Request(
                url,
                headers={"User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64)"}
            )
            with urllib.request.urlopen(req, timeout=25) as resp:
                pars = json.loads(resp.read().decode("utf-8"))
                return code, pars
        except Exception as e:
            if attempt == 3:
                print(f"[ERRO] {code}: {e}")
                return code, []
            time.sleep(0.5 * (attempt + 1))
    return code, []

def download_all_messages():
    if os.path.exists(JSON_CACHE) and os.path.getsize(JSON_CACHE) > 5_000_000:
        print(f"Carregando cache local completo: {JSON_CACHE}")
        with open(JSON_CACHE, "r", encoding="utf-8") as f:
            return json.load(f)

    print("Conectando a https://apibusca.tabernaculodafe.org.br/messageGetTitles ...")
    t0 = time.time()
    req = urllib.request.Request(
        "https://apibusca.tabernaculodafe.org.br/messageGetTitles",
        headers={"User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64)"}
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        titles = json.loads(resp.read().decode("utf-8"))

    print(f"Total de mensagens encontradas no Tabernaculo da Fe: {len(titles)}")
    all_messages = []
    pars_by_code = {}

    with ThreadPoolExecutor(max_workers=20) as pool:
        futures = {pool.submit(fetch_message_paragraphs, m): m for m in titles}
        done_count = 0
        for fut in as_completed(futures):
            code, pars = fut.result()
            pars_by_code[code] = pars
            done_count += 1
            if done_count % 50 == 0 or done_count == len(titles):
                print(f"  Baixadas {done_count}/{len(titles)} mensagens ({time.time() - t0:.1f}s)...")

    total_pars = 0
    for m in titles:
        code = m.get("code", "")
        pars = pars_by_code.get(code, [])
        clean_pars = []
        for p in pars:
            clean_pars.append({
                "paragraph": p.get("paragraph", 0),
                "text": p.get("text", "")
            })
        total_pars += len(clean_pars)
        all_messages.append({
            "code": code,
            "title": m.get("title", ""),
            "place": m.get("place", ""),
            "date": m.get("date", ""),
            "year": m.get("year", 0),
            "translation": m.get("translation", ""),
            "version": m.get("version", 1),
            "paragraphs": clean_pars
        })

    os.makedirs(os.path.dirname(JSON_CACHE), exist_ok=True)
    with open(JSON_CACHE, "w", encoding="utf-8") as f:
        json.dump(all_messages, f, ensure_ascii=False)

    print(f"Download concluido: {len(all_messages)} mensagens e {total_pars} paragrafos salvos em {JSON_CACHE} ({time.time() - t0:.1f}s)")
    return all_messages

def format_date_br(date_str):
    if not date_str or len(str(date_str)) != 8:
        return str(date_str or "")
    s = str(date_str)
    return f"{s[6:8]}/{s[4:6]}/{s[0:4]}"

def import_to_firebird(all_messages):
    fb_user, fb_pass, isql_exe, targets = resolve_firebird_config()
    if not os.path.exists(isql_exe):
        raise FileNotFoundError(f"isql.exe nao encontrado: {isql_exe}")

    env_isql = os.environ.copy()
    env_isql["ISC_USER"] = fb_user
    env_isql["ISC_PASSWORD"] = fb_pass

    for target in targets:
        local_file = target[len("127.0.0.1:"):] if target.startswith("127.0.0.1:") else target
        if not os.path.exists(local_file):
            continue
        db_target = target if target.startswith(("127.0.0.1:", "localhost:")) else f"127.0.0.1:{local_file}"

        t0 = time.time()
        print(f"\nImportando banco completo de mensagens para {db_target}...")
        sql_path = os.path.join(ROOT_DIR, "DATA", "temp_import_wmb.sql")

        with open(sql_path, "w", encoding="cp1252", errors="replace") as f:
            f.write("SET NAMES WIN1252;\n")
            f.write(f"CONNECT '{db_target}';\n")
            f.write("SET AUTODDL ON;\n")
            f.write("SET TERM ^ ;\n")
            f.write("""EXECUTE BLOCK AS BEGIN
  IF (EXISTS(SELECT 1 FROM RDB$RELATIONS WHERE TRIM(RDB$RELATION_NAME) = 'WMB_PARAGRAFOS')) THEN
    EXECUTE STATEMENT 'DROP TABLE WMB_PARAGRAFOS';
  IF (EXISTS(SELECT 1 FROM RDB$RELATIONS WHERE TRIM(RDB$RELATION_NAME) = 'WMB_MENSAGENS')) THEN
    EXECUTE STATEMENT 'DROP TABLE WMB_MENSAGENS';
  IF (not EXISTS(SELECT 1 FROM RDB$RELATIONS WHERE TRIM(RDB$RELATION_NAME) = 'ESTUDOS')) THEN
    EXECUTE STATEMENT 'CREATE TABLE ESTUDOS (
      ID_ESTUDO INTEGER NOT NULL PRIMARY KEY,
      TITULO VARCHAR(150) NOT NULL,
      DESCRICAO VARCHAR(500),
      DATA_CRIACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
      DATA_ATUALIZACAO TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    )';
  IF (not EXISTS(SELECT 1 FROM RDB$RELATIONS WHERE TRIM(RDB$RELATION_NAME) = 'ESTUDOS_ITENS')) THEN
    EXECUTE STATEMENT 'CREATE TABLE ESTUDOS_ITENS (
      ID_ITEM INTEGER NOT NULL PRIMARY KEY,
      ID_ESTUDO INTEGER NOT NULL,
      ORDEM INTEGER NOT NULL,
      TIPO_ITEM VARCHAR(20) NOT NULL,
      REFERENCIA VARCHAR(200) NOT NULL,
      SUBTITULO VARCHAR(200),
      CODIGO_ORIGEM VARCHAR(40),
      NUM_PARAGRAFO INTEGER DEFAULT 0,
      ID_LIVRO INTEGER DEFAULT 0,
      CAPITULO INTEGER DEFAULT 0,
      VERSICULO INTEGER DEFAULT 0,
      TEXTO VARCHAR(7800),
      NOTA VARCHAR(1000),
      ETIQUETAS VARCHAR(300),
      COR_DESTAQUE INTEGER DEFAULT 0
    )';
END^\n""")
            f.write("SET TERM ; ^\n")
            f.write("COMMIT;\n")

            f.write("""CREATE TABLE WMB_MENSAGENS (
  ID_MENSAGEM INTEGER NOT NULL PRIMARY KEY,
  CODIGO VARCHAR(30) NOT NULL,
  TITULO VARCHAR(200) NOT NULL,
  LOCAL_SERMAO VARCHAR(150),
  DATA_SERMAO VARCHAR(20),
  DATA_FORMATADA VARCHAR(15),
  ANO INTEGER NOT NULL,
  TRADUCAO VARCHAR(120),
  QTD_PARAGRAFOS INTEGER NOT NULL
);\n""")
            f.write("""CREATE TABLE WMB_PARAGRAFOS (
  ID_PARAGRAFO INTEGER NOT NULL PRIMARY KEY,
  ID_MENSAGEM INTEGER NOT NULL,
  CODIGO_MENSAGEM VARCHAR(30) NOT NULL,
  ANO INTEGER NOT NULL,
  NUM_PARAGRAFO INTEGER NOT NULL,
  TEXTO VARCHAR(7800) NOT NULL
);\n""")
            f.write("COMMIT;\n")

            id_msg = 0
            id_par = 0
            for m in all_messages:
                id_msg += 1
                code = sanitize_cp1252(m.get("code", ""), 28)
                title = sanitize_cp1252(m.get("title", ""), 195)
                place = sanitize_cp1252(m.get("place", ""), 145)
                date_raw = sanitize_cp1252(str(m.get("date", "")), 18)
                date_br = sanitize_cp1252(format_date_br(date_raw), 14)
                year_val = int(m.get("year") or 0)
                trad = sanitize_cp1252(m.get("translation", ""), 115)
                pars = m.get("paragraphs", [])
                qtd_p = len(pars)

                f.write(
                    f"INSERT INTO WMB_MENSAGENS (ID_MENSAGEM, CODIGO, TITULO, LOCAL_SERMAO, DATA_SERMAO, DATA_FORMATADA, ANO, TRADUCAO, QTD_PARAGRAFOS) "
                    f"VALUES ({id_msg}, '{code}', '{title}', '{place}', '{date_raw}', '{date_br}', {year_val}, '{trad}', {qtd_p});\n"
                )

                for p in pars:
                    p_text = sanitize_cp1252(p.get("text", ""), 7750)
                    if not p_text:
                        continue
                    id_par += 1
                    p_num = int(p.get("paragraph") or 0)
                    f.write(
                        f"INSERT INTO WMB_PARAGRAFOS (ID_PARAGRAFO, ID_MENSAGEM, CODIGO_MENSAGEM, ANO, NUM_PARAGRAFO, TEXTO) "
                        f"VALUES ({id_par}, {id_msg}, '{code}', {year_val}, {p_num}, '{p_text}');\n"
                    )
                    if id_par % 3000 == 0:
                        f.write("COMMIT;\n")

            f.write("COMMIT;\n")
            f.write("CREATE INDEX IDX_WMB_MSG_ANO ON WMB_MENSAGENS (ANO);\n")
            f.write("CREATE INDEX IDX_WMB_MSG_CODIGO ON WMB_MENSAGENS (CODIGO);\n")
            f.write("CREATE INDEX IDX_WMB_MSG_TITULO ON WMB_MENSAGENS (TITULO);\n")
            f.write("CREATE INDEX IDX_WMB_PAR_MSG ON WMB_PARAGRAFOS (ID_MENSAGEM, NUM_PARAGRAFO);\n")
            f.write("CREATE INDEX IDX_WMB_PAR_COD ON WMB_PARAGRAFOS (CODIGO_MENSAGEM, NUM_PARAGRAFO);\n")
            f.write("CREATE INDEX IDX_WMB_PAR_ANO ON WMB_PARAGRAFOS (ANO);\n")
            f.write("COMMIT;\n")
            f.write("EXIT;\n")

        print(f"Executando ISQL para inserir {id_msg} mensagens e {id_par} paragrafos...")
        res = subprocess.run([isql_exe, "-i", sql_path], capture_output=True, text=True, env=env_isql)
        if os.path.exists(sql_path):
            os.remove(sql_path)

        dt = time.time() - t0
        if res.returncode == 0 and "SQL error" not in res.stderr:
            print(f"[OK] {id_msg} mensagens e {id_par} paragrafos importados em {dt:.1f}s em {db_target}")
        else:
            print(f"[AVISO/ERRO] Return={res.returncode}, stderr={res.stderr[:600]}")

def main():
    all_messages = download_all_messages()
    import_to_firebird(all_messages)

if __name__ == "__main__":
    main()
