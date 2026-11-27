# -*- coding: utf-8 -*-
"""
recriar_banco.py -- recria turismo.db do zero, sem o DB Browser (OPCIONAL).

Faz exatamente o que o README manda fazer no DB4S, na mesma ordem:
  1. turismo_ddl.sql              (estrutura + staging vazia)
  2. importa os 7 CSVs de csv/    (Arquivo > Importar > Tabela de arquivo CSV)
  3. turismo_carga.sql            (staging -> tabelas finais)
  4. turismo_views.sql            (camada para o Power BI)
  5. turismo_conferencia.sql      (opcional: --conferir, grava evidencias/k*.csv)
     turismo_consultas.sql        (opcional: --conferir, grava evidencias/c*.csv)

Uso (na pasta 02-bancodedados-sql):
    python ferramentas/recriar_banco.py            # recria o banco
    python ferramentas/recriar_banco.py --conferir # recria e grava as evidências

Só usa a biblioteca padrão do Python (sqlite3 e csv). Não altera nenhum dado:
os CSVs entram na staging como TEXTO, linha a linha, como no DB4S.
"""
import csv
import os
import re
import sqlite3
import sys

PASTA = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BANCO = os.path.join(PASTA, "turismo.db")

# CSV (pasta csv/) -> tabela de staging
CSVS = [
    ("fOcupacao.csv", "stg_ocupacao"),
    ("fEventos.csv", "stg_eventos"),
    ("fAvaliacoes.csv", "stg_avaliacoes"),
    ("dHospedagem.csv", "stg_hospedagem"),
    ("dEvento.csv", "stg_evento"),
    ("dDestino.csv", "stg_destino"),
    ("dCalendario.csv", "stg_calendario"),
]


def ler_sql(nome):
    with open(os.path.join(PASTA, nome), encoding="utf-8") as f:
        return f.read()


def executar_script(con, nome):
    con.executescript(ler_sql(nome))
    con.commit()
    print(f"  ok  {nome}")


def importar_csvs(con):
    for arquivo, tabela in CSVS:
        caminho = os.path.join(PASTA, "csv", arquivo)
        with open(caminho, encoding="utf-8-sig", newline="") as f:
            linhas = list(csv.reader(f))
        cabecalho, dados = linhas[0], linhas[1:]
        n_colunas = len(con.execute(f"PRAGMA table_info({tabela})").fetchall())
        if len(cabecalho) != n_colunas:
            raise SystemExit(f"{arquivo}: {len(cabecalho)} colunas no CSV, "
                             f"{n_colunas} em {tabela}. Ajuste o DDL.")
        marcas = ",".join("?" * n_colunas)
        # "Aparar campos": tira só espaços nas pontas, como a opção do DB4S
        con.executemany(f"INSERT INTO {tabela} VALUES ({marcas})",
                        [[c.strip() for c in linha] for linha in dados])
        con.commit()
        print(f"  ok  {arquivo:<16} -> {tabela:<15} {len(dados):>6} linhas")


def separar_consultas(texto):
    """Divide um script em consultas, guardando o rótulo do comentário '-- Xn)'."""
    blocos, rotulo, atual = [], None, []
    for linha in texto.splitlines():
        m = re.match(r"^--\s*([CK]\d+[a-z]?)\)", linha)
        if m:
            rotulo = m.group(1).lower()
        if linha.strip().startswith("--") and not atual:
            continue
        atual.append(linha)
        if linha.rstrip().endswith(";"):
            sql = "\n".join(atual).strip()
            if sql:
                blocos.append((rotulo, sql))
            atual = []
    return blocos


NOMES_EVIDENCIA = {
    "c1": "c1_ranking_destinos.csv", "c2": "c2_sazonalidade_regiao.csv",
    "c3": "c3_checkins_por_quarto.csv", "c4": "c4_ocupacao_por_evento.csv",
    "c5": "c5_abaixo_historico.csv", "c6": "c6_avaliacao_ocupacao.csv",
    "k1": "k1_batimento.csv", "k2": "k2_foreign_key_check.csv",
    "k3": "k3_orfas.csv", "k4": "k4_batimento_etapa3.csv", "k4b": "k4b_2025_por_mes.csv",
    "k5": "k5_kpis.csv",
}


def gravar_evidencias(con, nome_script):
    for rotulo, sql in separar_consultas(ler_sql(nome_script)):
        if sql.upper().startswith("PRAGMA FOREIGN_KEYS"):
            continue
        cur = con.execute(sql)
        if cur.description is None:
            continue
        nome = NOMES_EVIDENCIA.get(rotulo, f"{rotulo}.csv")
        linhas = cur.fetchall()
        with open(os.path.join(PASTA, "evidencias", nome), "w",
                  encoding="utf-8-sig", newline="") as f:
            w = csv.writer(f, delimiter=";")
            w.writerow([d[0] for d in cur.description])
            w.writerows(linhas)
        print(f"  ok  evidencias/{nome:<34} {len(linhas):>5} linhas")


def main():
    conferir = "--conferir" in sys.argv
    if os.path.exists(BANCO):
        os.remove(BANCO)
    con = sqlite3.connect(BANCO)
    con.execute("PRAGMA foreign_keys = ON")
    print(f"SQLite {sqlite3.sqlite_version} -> {BANCO}")
    executar_script(con, "turismo_ddl.sql")
    importar_csvs(con)
    executar_script(con, "turismo_carga.sql")
    executar_script(con, "turismo_views.sql")
    if conferir:
        os.makedirs(os.path.join(PASTA, "evidencias"), exist_ok=True)
        gravar_evidencias(con, "turismo_conferencia.sql")
        gravar_evidencias(con, "turismo_consultas.sql")
    con.close()
    print("Concluído.")


if __name__ == "__main__":
    main()
