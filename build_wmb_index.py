import os
import sys
import json
import sqlite3
import time

def build_index(json_path=None, db_path=None):
    root_dir = os.path.dirname(os.path.abspath(__file__))
    if json_path is None:
        json_path = os.path.join(root_dir, "DATA", "mensagens_wmb_completo.json")
    if db_path is None:
        db_path = os.path.join(root_dir, "DATA", "wmb_index.db")

    if not os.path.exists(json_path):
        print(f"[ERRO] Arquivo JSON nao encontrado: {json_path}")
        return False

    print(f"[*] Construindo indice SQLite FTS5 de alto desempenho...")
    print(f"[*] Fonte: {json_path}")
    print(f"[*] Destino: {db_path}")

    # Monta em arquivo separado, que so vira o indice depois de pronto: fechar o programa no
    # meio nao deixa um indice pela metade.
    db_novo = db_path + ".novo"
    if os.path.exists(db_novo):
        try:
            os.remove(db_novo)
        except OSError:
            print("[AVISO] O indice ja esta sendo montado por outro processo.")
            return False

    conn = sqlite3.connect(db_novo)
    cur = conn.cursor()

    cur.execute("PRAGMA synchronous = OFF;")
    cur.execute("PRAGMA journal_mode = MEMORY;")
    cur.execute("PRAGMA cache_size = 100000;")

    cur.execute("""
    CREATE TABLE wmb_paragrafos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        codigo TEXT,
        titulo TEXT,
        ano INTEGER,
        data TEXT,
        local TEXT,
        paragrafo INTEGER,
        texto TEXT
    );
    """)

    cur.execute("""
    CREATE VIRTUAL TABLE wmb_fts USING fts5(
        codigo UNINDEXED,
        titulo,
        ano UNINDEXED,
        data UNINDEXED,
        local UNINDEXED,
        paragrafo UNINDEXED,
        texto,
        content='wmb_paragrafos',
        content_rowid='id',
        tokenize='unicode61 remove_diacritics 2'
    );
    """)

    t0 = time.time()
    with open(json_path, "r", encoding="utf-8") as f:
        mensagens = json.load(f)

    rows = []
    total_par = 0
    for m in mensagens:
        cod = m.get("code", "")
        tit = m.get("title", "")
        ano = int(m.get("year") or 0)
        dt = m.get("date", "")
        loc = m.get("place", "")
        for p in m.get("paragraphs", []):
            p_num = int(p.get("paragraph") or 0)
            txt = p.get("text", "")
            rows.append((cod, tit, ano, dt, loc, p_num, txt))
            total_par += 1

    cur.executemany("""
    INSERT INTO wmb_paragrafos (codigo, titulo, ano, data, local, paragrafo, texto)
    VALUES (?, ?, ?, ?, ?, ?, ?)
    """, rows)

    cur.execute("""
    INSERT INTO wmb_fts(rowid, codigo, titulo, ano, data, local, paragrafo, texto)
    SELECT id, codigo, titulo, ano, data, local, paragrafo, texto FROM wmb_paragrafos;
    """)

    cur.execute("CREATE INDEX idx_wmb_cod_par ON wmb_paragrafos(codigo, paragrafo);")
    cur.execute("CREATE VIRTUAL TABLE IF NOT EXISTS wmb_vocab USING fts5vocab(wmb_fts, row);")
    cur.execute("""
    CREATE TABLE IF NOT EXISTS wmb_ia_cache (
        query_hash TEXT PRIMARY KEY,
        query_norm TEXT,
        response_json TEXT,
        updated_at INTEGER
    );
    """)
    # De qual acervo o indice nasceu: se o arquivo mudar, o motor remonta o indice
    cur.execute("CREATE TABLE IF NOT EXISTS wmb_meta (chave TEXT PRIMARY KEY, valor TEXT);")
    cur.execute("INSERT INTO wmb_meta VALUES ('acervo', ?)", (str(os.path.getsize(json_path)),))
    cur.execute("INSERT INTO wmb_fts(wmb_fts) VALUES('optimize');")
    conn.commit()

    # Onde cada passagem biblica e citada nos sermoes. Se faltar, o motor cria na 1a pesquisa.
    try:
        import gemini_wmb_search
        total_ref = gemini_wmb_search.criar_indice_referencias(conn)
        print(f"[*] Citacoes biblicas indexadas: {total_ref}")
    except Exception as e:
        print(f"[AVISO] Indice de citacoes nao gerado agora: {e}")
    conn.close()
    try:
        os.replace(db_novo, db_path)
    except OSError as e:
        print(f"[ERRO] O indice atual esta em uso; feche o programa e tente de novo: {e}")
        os.remove(db_novo)
        return False

    t1 = time.time()
    db_size = os.path.getsize(db_path)
    print(f"[OK] Indice FTS5 gerado com sucesso!")
    print(f"[*] Mensagens: {len(mensagens)} | Paragrafos indexados: {total_par}")
    print(f"[*] Tempo de geracao: {t1 - t0:.2f} s")
    print(f"[*] Tamanho do banco: {db_size / (1024 * 1024):.2f} MB")

    # Copia tambem para o diretorio INSTALACAO se existir
    inst_dir = os.path.join(root_dir, "INSTALACAO", "LetrasUtility", "DATA")
    if os.path.exists(inst_dir):
        inst_db = os.path.join(inst_dir, "wmb_index.db")
        try:
            import shutil
            shutil.copy2(db_path, inst_db)
            print(f"[OK] Indice copiado para INSTALACAO: {inst_db}")
        except Exception as e:
            print(f"[AVISO] Falha ao copiar para INSTALACAO: {e}")

    return True

if __name__ == "__main__":
    build_index()
