import os
import re
import shutil
import configparser
import zipfile
import subprocess
import xml.etree.ElementTree as ET

ROOT_DIR = os.path.dirname(os.path.abspath(__file__))


def resolve_firebird_config():
    cfg = configparser.ConfigParser()
    ini_path = os.path.join(ROOT_DIR, "LetrasConfig.ini")
    if os.path.exists(ini_path):
        cfg.read(ini_path, encoding="cp1252")
    fb_user = os.environ.get("FB_USER") or os.environ.get("ISC_USER") or cfg.get("FIREBIRD", "Usuario", fallback="").strip()
    fb_pass = os.environ.get("FB_PASSWORD") or os.environ.get("ISC_PASSWORD") or cfg.get("FIREBIRD", "Senha", fallback="").strip()
    if not fb_user or not fb_pass:
        raise RuntimeError("Configure FB_USER/FB_PASSWORD ou a secao [FIREBIRD] em LetrasConfig.ini antes de executar.")
    if fb_pass.startswith(("DPAPI:", "ENC:")):
        raise RuntimeError("Senha Firebird em LetrasConfig.ini esta protegida (DPAPI/ENC). Defina FB_PASSWORD no ambiente antes de executar.")

    isql_exe = (
        os.environ.get("ISQL_EXE")
        or cfg.get("FIREBIRD", "IsqlExe", fallback="").strip()
        or shutil.which("isql")
        or r"C:\Firebird\Firebird_2_5\bin\isql.exe"
    )
    hymns_dir = os.environ.get("HYMNS_DIR", "").strip() or os.path.join(ROOT_DIR, "02 - Hinos Luma Uberlândia")
    db_file = os.environ.get("LETRAS_FDB", "").strip() or os.path.join(ROOT_DIR, "DATA", "LETRAS.FDB")
    db_target = db_file if db_file.startswith(("127.0.0.1:", "localhost:")) else f"127.0.0.1:{db_file}"
    return fb_user, fb_pass, isql_exe, hymns_dir, db_target

def clean_sql(text):
    if not text:
        return ""
    # Remove null bytes and sanitize for single quotes
    text = text.replace("\x00", "").replace("'", "''")
    # Truncate if too huge to avoid buffer overrun in single insert
    if len(text) > 8000:
        text = text[:8000]
    return text

def parse_pptx(file_path):
    creator = ""
    lyrics_parts = []
    try:
        with zipfile.ZipFile(file_path, 'r') as z:
            # Try to read docProps/core.xml
            try:
                core_xml = z.read("docProps/core.xml").decode("utf-8", errors="ignore")
                m = re.search(r"<dc:creator>([^<]+)</dc:creator>", core_xml)
                if m:
                    creator = m.group(1).strip()
            except Exception:
                pass

            # Read all slide XMLs
            slide_names = [n for n in z.namelist() if n.startswith("ppt/slides/slide") and n.endswith(".xml")]
            # Sort numerically
            def slide_num(name):
                m = re.search(r"slide(\d+)\.xml", name)
                return int(m.group(1)) if m else 9999
            slide_names.sort(key=slide_num)

            for idx_s, sname in enumerate(slide_names):
                if idx_s == 0 and len(slide_names) > 1:
                    continue
                try:
                    sxml = z.read(sname).decode("utf-8", errors="ignore")
                    paras = re.findall(r"<a:p>.*?</a:p>", sxml, flags=re.DOTALL)
                    slide_lines = []
                    slide_is_coro = False
                    for pxml in paras:
                        ts = "".join(re.findall(r"<a:t>([^<]+)</a:t>", pxml)).strip()
                        if ts:
                            if re.search(r'(?i)val="(FFFF00|FEE12B|FFE500|FFD700|FFC000|FFCC00)"', pxml):
                                slide_is_coro = True
                            slide_lines.append(ts)
                    if slide_lines:
                        slide_text = " ".join(slide_lines).strip("*").strip()
                        if slide_text:
                            if slide_is_coro:
                                slide_text = f"*{slide_text}*"
                            lyrics_parts.append(slide_text)
                except Exception:
                    continue
    except Exception as e:
        pass
    
    return creator, "\r\n".join(lyrics_parts)

def main():
    fb_user, fb_pass, isql_exe, hymns_dir, db_target = resolve_firebird_config()
    if not os.path.exists(isql_exe):
        raise FileNotFoundError(f"isql.exe nao encontrado: {isql_exe}")

    print("Iniciando indexação dos hinos...")
    all_files = []
    for root, dirs, files in os.walk(hymns_dir):
        for f in files:
            if f.lower().endswith(".pptx") and not f.startswith("~$"):
                all_files.append(os.path.join(root, f))

    print(f"Total de arquivos encontrados: {len(all_files)}")

    sql_lines = [
        "SET NAMES UTF8;",
        f"CONNECT '{db_target}';"
    ]

    count = 0

    for full_path in all_files:
        rel_path = os.path.relpath(full_path, ROOT_DIR)
        rel_folder = os.path.relpath(os.path.dirname(full_path), hymns_dir)
        if rel_folder == ".":
            rel_folder = "Geral"
        
        fname = os.path.basename(full_path)
        name_no_ext = os.path.splitext(fname)[0]
        
        # Parse number (first 3 digits)
        num_match = re.match(r"^(\d{1,4})", name_no_ext)
        if num_match:
            numero = num_match.group(1).zfill(3)
        else:
            numero = "000"
            
        # Parse title
        titulo = name_no_ext
        if len(titulo) >= 3 and titulo[:3].isdigit():
            titulo = titulo[3:].strip()
            if titulo.startswith("-"):
                titulo = titulo[1:].strip()
        if titulo.lower().startswith("hino -"):
            titulo = titulo[6:].strip()
        if titulo.lower().startswith("hino"):
            titulo = titulo[4:].strip()
        if titulo.startswith("-"):
            titulo = titulo[1:].strip()
        titulo = titulo.strip()
        if not titulo:
            titulo = name_no_ext
            
        creator, lyrics = parse_pptx(full_path)
        if not creator:
            creator = "Desconhecido"
            
        sql_lines.append(
            f"UPDATE OR INSERT INTO HINOS (NUMERO, TITULO, AUTOR, PASTA, CAMINHO_ARQUIVO, LETRA_TEXTO) "
            f"VALUES ('{clean_sql(numero[:10])}', '{clean_sql(titulo[:150])}', '{clean_sql(creator[:150])}', "
            f"'{clean_sql(rel_folder[:150])}', '{clean_sql(rel_path[:300])}', '{clean_sql(lyrics)}') "
            f"MATCHING (CAMINHO_ARQUIVO);"
        )
        count += 1
        
        if count % 200 == 0:
            sql_lines.append("COMMIT;")
            
    sql_lines.append("COMMIT;")
    sql_lines.append("EXIT;")
    
    script_path = os.path.join(ROOT_DIR, "DATA", "load_hinos.sql")
    with open(script_path, "w", encoding="utf-8") as f:
        f.write("\n".join(sql_lines))
        
    print(f"Executando carga de {count} hinos no Firebird...")
    env_isql = os.environ.copy()
    env_isql["ISC_USER"] = fb_user
    env_isql["ISC_PASSWORD"] = fb_pass
    res = subprocess.run([isql_exe, "-i", script_path], capture_output=True, text=True, env=env_isql)
    if res.returncode == 0:
        print(f"Sucesso! {count} hinos importados para o banco de dados!")
    else:
        print(f"Avisos/Erros no ISQL:\n{res.stderr}\n{res.stdout[:500]}")
        
    if os.path.exists(script_path):
        os.remove(script_path)

if __name__ == "__main__":
    main()
