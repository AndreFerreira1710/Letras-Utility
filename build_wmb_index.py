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

    # Remove banco antigo se existir
    if os.path.exists(db_path):
        try:
            os.remove(db_path)
        except Exception as e:
            print(f"[AVISO] Nao foi possivel remover banco existente: {e}")

    conn = sqlite3.connect(db_path)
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
    cur.execute("INSERT INTO wmb_fts(wmb_fts) VALUES('optimize');")
    conn.commit()
    conn.close()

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
