import urllib.request
import json
import subprocess
import os
import shutil
import configparser
import time

ROOT_DIR = os.path.dirname(os.path.abspath(__file__))
ISQL_EXE = (
    os.environ.get("FIREBIRD_ISQL")
    or shutil.which("isql")
    or r"C:\Firebird\Firebird_2_5\bin\isql.exe"
)
JSON_CACHE = os.path.join(ROOT_DIR, "DATA", "biblia_arc.json")


def resolve_firebird_config():
    cfg = configparser.ConfigParser()
    ini_path = os.path.join(ROOT_DIR, "LetrasConfig.ini")
    if os.path.exists(ini_path):
        cfg.read(ini_path, encoding="cp1252")
    fb_user = os.environ.get("FB_USER") or os.environ.get("ISC_USER") or cfg.get("FIREBIRD", "Usuario", fallback="").strip()
    fb_pass = os.environ.get("FB_PASSWORD") or os.environ.get("ISC_PASSWORD") or cfg.get("FIREBIRD", "Senha", fallback="").strip()
    if not fb_user or not fb_pass:
        raise RuntimeError("Configure FB_USER/FB_PASSWORD ou a secao [FIREBIRD] em LetrasConfig.ini antes de executar.")

    dbs = []
    env_db = os.environ.get("LETRAS_FDB", "").strip()
    if env_db:
        dbs.append(env_db)
    else:
        for rel in (
            os.path.join(ROOT_DIR, "DATA", "LETRAS.FDB"),
            os.path.join(ROOT_DIR, "INSTALACAO", "LetrasUtility", "DATA", "LETRAS.FDB"),
        ):
            if os.path.exists(rel):
                dbs.append(f"127.0.0.1:{rel}")
    return fb_user, fb_pass, dbs

# Nomes e abreviações canônicas em Português (Almeida Revista e Corrigida - 66 livros)
LIVROS_ARC = [
    (1, "AT", "Gênesis", "Gn"),
    (2, "AT", "Êxodo", "Êx"),
    (3, "AT", "Levítico", "Lv"),
    (4, "AT", "Números", "Nm"),
    (5, "AT", "Deuteronômio", "Dt"),
    (6, "AT", "Josué", "Js"),
    (7, "AT", "Juízes", "Jz"),
    (8, "AT", "Rute", "Rt"),
    (9, "AT", "1 Samuel", "1Sm"),
    (10, "AT", "2 Samuel", "2Sm"),
    (11, "AT", "1 Reis", "1Rs"),
    (12, "AT", "2 Reis", "2Rs"),
    (13, "AT", "1 Crônicas", "1Cr"),
    (14, "AT", "2 Crônicas", "2Cr"),
    (15, "AT", "Esdras", "Ed"),
    (16, "AT", "Neemias", "Ne"),
    (17, "AT", "Ester", "Et"),
    (18, "AT", "Jó", "Jó"),
    (19, "AT", "Salmos", "Sl"),
    (20, "AT", "Provérbios", "Pv"),
    (21, "AT", "Eclesiastes", "Ec"),
    (22, "AT", "Cantares de Salomão", "Ct"),
    (23, "AT", "Isaías", "Is"),
    (24, "AT", "Jeremias", "Jr"),
    (25, "AT", "Lamentações de Jeremias", "Lm"),
    (26, "AT", "Ezequiel", "Ez"),
    (27, "AT", "Daniel", "Dn"),
    (28, "AT", "Oséias", "Os"),
    (29, "AT", "Joel", "Jl"),
    (30, "AT", "Amós", "Am"),
    (31, "AT", "Obadias", "Ob"),
    (32, "AT", "Jonas", "Jn"),
    (33, "AT", "Miquéias", "Mq"),
    (34, "AT", "Naum", "Na"),
    (35, "AT", "Habacuque", "Hc"),
    (36, "AT", "Sofonias", "Sf"),
    (37, "AT", "Ageu", "Ag"),
    (38, "AT", "Zacarias", "Zc"),
    (39, "AT", "Malaquias", "Ml"),
    (40, "NT", "Mateus", "Mt"),
    (41, "NT", "Marcos", "Mc"),
    (42, "NT", "Lucas", "Lc"),
    (43, "NT", "João", "Jo"),
    (44, "NT", "Atos dos Apóstolos", "At"),
    (45, "NT", "Romanos", "Rm"),
    (46, "NT", "1 Coríntios", "1Co"),
    (47, "NT", "2 Coríntios", "2Co"),
    (48, "NT", "Gálatas", "Gl"),
    (49, "NT", "Efésios", "Ef"),
    (50, "NT", "Filipenses", "Fp"),
    (51, "NT", "Colossenses", "Cl"),
    (52, "NT", "1 Tessalonicenses", "1Ts"),
    (53, "NT", "2 Tessalonicenses", "2Ts"),
    (54, "NT", "1 Timóteo", "1Tm"),
    (55, "NT", "2 Timóteo", "2Tm"),
    (56, "NT", "Tito", "Tt"),
    (57, "NT", "Filemom", "Fm"),
    (58, "NT", "Hebreus", "Hb"),
    (59, "NT", "Tiago", "Tg"),
    (60, "NT", "1 Pedro", "1Pe"),
    (61, "NT", "2 Pedro", "2Pe"),
    (62, "NT", "1 João", "1Jo"),
    (63, "NT", "2 João", "2Jo"),
    (64, "NT", "3 João", "3Jo"),
    (65, "NT", "Judas", "Jd"),
    (66, "NT", "Apocalipse", "Ap")
]

def clean_sql(s):
    if not s:
        return ""
    s = s.replace("\x00", "").replace("\r", " ").replace("\n", " ").strip()
    # Convert fancy quotes/dashes outside CP1252 if any
    s = s.replace("'", "''")
    return s[:990]

def main():
    if not os.path.exists(JSON_CACHE):
        print("Baixando Bíblia Sagrada ARC...")
        url = "https://raw.githubusercontent.com/MaatheusGois/bible/main/versions/pt-br/arc.json"
        req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0'})
        with urllib.request.urlopen(req, timeout=30) as resp:
            raw = resp.read().decode('utf-8-sig')
        with open(JSON_CACHE, "w", encoding="utf-8") as f:
            f.write(raw)
    else:
        with open(JSON_CACHE, "r", encoding="utf-8") as f:
            raw = f.read()

    data = json.loads(raw)
    print(f"Livros carregados do JSON: {len(data)}")

    fb_user, fb_pass, dbs = resolve_firebird_config()
    env_isql = os.environ.copy()
    env_isql["ISC_USER"] = fb_user
    env_isql["ISC_PASSWORD"] = fb_pass

    for db_target in dbs:
        t0 = time.time()
        print(f"Importando para {db_target}...")
        ddl_lines = [
            "SET NAMES WIN1252;",
            f"CONNECT '{db_target}';",
            "SET AUTODDL ON;",
            "SET TERM ^ ;",
            """EXECUTE BLOCK AS BEGIN
              IF (EXISTS(SELECT 1 FROM RDB$RELATIONS WHERE RDB$RELATION_NAME = 'BIBLIA_VERSICULOS')) THEN
                EXECUTE STATEMENT 'DROP TABLE BIBLIA_VERSICULOS';
              IF (EXISTS(SELECT 1 FROM RDB$RELATIONS WHERE RDB$RELATION_NAME = 'BIBLIA_LIVROS')) THEN
                EXECUTE STATEMENT 'DROP TABLE BIBLIA_LIVROS';
            END^""",
            "SET TERM ; ^",
            "COMMIT;",
            """CREATE TABLE BIBLIA_LIVROS (
              ID_LIVRO INTEGER NOT NULL PRIMARY KEY,
              TESTAMENTO VARCHAR(2) NOT NULL,
              NOME VARCHAR(60) NOT NULL,
              ABREVIACAO VARCHAR(10) NOT NULL,
              QTD_CAPITULOS INTEGER NOT NULL
            );""",
            """CREATE TABLE BIBLIA_VERSICULOS (
              ID_VERSICULO INTEGER NOT NULL PRIMARY KEY,
              ID_LIVRO INTEGER NOT NULL,
              NOME_LIVRO VARCHAR(60) NOT NULL,
              ABREVIACAO VARCHAR(10) NOT NULL,
              TESTAMENTO VARCHAR(2) NOT NULL,
              CAPITULO INTEGER NOT NULL,
              VERSICULO INTEGER NOT NULL,
              REFERENCIA VARCHAR(80) NOT NULL,
              TEXTO VARCHAR(1000) NOT NULL
            );""",
            "CREATE INDEX IDX_BIBLIA_LIVRO_CAP ON BIBLIA_VERSICULOS (ID_LIVRO, CAPITULO, VERSICULO);",
            "COMMIT;"
        ]

        id_vers = 0
        for idx, book_obj in enumerate(data):
            id_livro, testamento, nome_livro, abrev = LIVROS_ARC[idx]
            chapters = book_obj.get("chapters", [])
            qtd_cap = len(chapters)
            ddl_lines.append(
                f"INSERT INTO BIBLIA_LIVROS (ID_LIVRO, TESTAMENTO, NOME, ABREVIACAO, QTD_CAPITULOS) "
                f"VALUES ({id_livro}, '{testamento}', '{clean_sql(nome_livro)}', '{clean_sql(abrev)}', {qtd_cap});"
            )
            for c_idx, verses in enumerate(chapters):
                cap_num = c_idx + 1
                for v_idx, v_text in enumerate(verses):
                    vers_num = v_idx + 1
                    id_vers += 1
                    ref = f"{nome_livro} {cap_num}:{vers_num}"
                    ddl_lines.append(
                        f"INSERT INTO BIBLIA_VERSICULOS (ID_VERSICULO, ID_LIVRO, NOME_LIVRO, ABREVIACAO, TESTAMENTO, CAPITULO, VERSICULO, REFERENCIA, TEXTO) "
                        f"VALUES ({id_vers}, {id_livro}, '{clean_sql(nome_livro)}', '{clean_sql(abrev)}', '{testamento}', {cap_num}, {vers_num}, '{clean_sql(ref)}', '{clean_sql(v_text)}');"
                    )
                    if id_vers % 2500 == 0:
                        ddl_lines.append("COMMIT;")

        ddl_lines.append("COMMIT;")
        ddl_lines.append("EXIT;")

        sql_path = os.path.join(ROOT_DIR, "DATA", "temp_import_biblia.sql")
        with open(sql_path, "w", encoding="cp1252", errors="replace") as f:
            f.write("\n".join(ddl_lines))

        res = subprocess.run([ISQL_EXE, "-i", sql_path], capture_output=True, text=True, env=env_isql)
        if os.path.exists(sql_path):
            os.remove(sql_path)

        dt = time.time() - t0
        if res.returncode == 0 and "SQL error" not in res.stderr:
            print(f"[OK] {id_vers} versículos importados em {dt:.1f}s para {db_target}")
        else:
            print(f"[AVISO/ERRO] Return={res.returncode}, stderr={res.stderr[:500]}")

if __name__ == "__main__":
    main()
