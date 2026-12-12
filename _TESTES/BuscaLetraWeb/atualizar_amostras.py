"""Regrava as amostras (fixtures) usadas por TesteBuscaLetraWeb.

Baixa cada URL de amostras/mapa.txt e salva no arquivo indicado. Para o
repositorio nao guardar letras inteiras de terceiros:
  - em JSON, textos com mais de 600 caracteres sao cortados (a estrutura fica);
  - em HTML, o conteudo de <script> e removido (so reduz o tamanho).
As paginas de letra usadas sao do hino "Castelo Forte" (dominio publico).

Uso:  python atualizar_amostras.py
Depois rode testar.ps1 para conferir se o app ainda le o formato novo.
"""
import os
import re
import sys
import urllib.request

PASTA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "amostras")
UA = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36"
LIMITE = 600

TEXTO_JSON = re.compile(r'"((?:[^"\\]|\\.)*)"', re.S)


def cortar_texto_json(m):
    conteudo = m.group(1)
    if len(conteudo) <= LIMITE:
        return m.group(0)
    corte = conteudo[:LIMITE]
    # corta numa quebra de linha (\n) ou num espaco, nunca no meio de um escape
    i = corte.rfind("\\n")
    if i > LIMITE // 3:
        corte = corte[:i]
    else:
        i = corte.rfind(" ")
        corte = corte[:i] if i > 0 else ""
    while corte.endswith("\\") and not corte.endswith("\\\\"):
        corte = corte[:-1]
    return '"' + corte + '"'


def preparar(nome, dados):
    texto = dados.decode("utf-8")
    if nome.endswith(".json"):
        texto = TEXTO_JSON.sub(cortar_texto_json, texto)
    else:
        texto = re.sub(r"(<script\b[^>]*>).*?(</script>)", r"\1\2", texto, flags=re.S | re.I)
    return texto.encode("utf-8")


def main():
    falhas = 0
    with open(os.path.join(PASTA, "mapa.txt"), encoding="utf-8") as f:
        linhas = [l.strip() for l in f if l.strip() and not l.startswith("#")]
    for linha in linhas:
        nome, url = linha.split("|", 1)
        try:
            req = urllib.request.Request(url, headers={"User-Agent": UA})
            with urllib.request.urlopen(req, timeout=20) as r:
                dados = r.read()
            with open(os.path.join(PASTA, nome), "wb") as f:
                f.write(preparar(nome, dados))
            print(f"OK     {nome}  ({len(dados)} bytes)")
        except Exception as e:  # noqa: BLE001 - relata e segue para a proxima
            falhas += 1
            print(f"FALHA  {nome}: {e}")
    return 1 if falhas else 0


if __name__ == "__main__":
    sys.exit(main())
