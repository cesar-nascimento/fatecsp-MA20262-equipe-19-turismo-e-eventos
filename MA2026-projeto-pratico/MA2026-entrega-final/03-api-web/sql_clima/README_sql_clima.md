# Levar o clima (API) para o banco SQL

O Projeto Modelo CaféData tem a tabela `clima_diario` no banco. Aqui é igual: o clima vem da API no Power Query e depois é persistido no SQL.

1. No Excel (arquivo com a consulta `dClima` pronta), carregue também a consulta `exp_clima_sql` como tabela em uma aba nova.
2. Nessa aba: **Arquivo > Salvar como > CSV (separado por vírgulas)** com o nome `clima_diario.csv`.
   No Excel em português o CSV sai separado por **ponto e vírgula**, e a primeira linha é o cabeçalho.
3. No terminal, dentro de `02-bancodedados-sql`:
   ```
   sqlite3 turismo.db
   .read ../03-api-web/sql_clima/turismo_clima_ddl.sql
   .mode csv
   .separator ;
   .import --skip 1 clima_diario.csv clima_diario
   .read ../03-api-web/sql_clima/turismo_clima_consultas.sql
   ```
4. Confira: `SELECT COUNT(*) FROM clima_diario;` deve dar **78.948** (108 cidades x 731 dias).

As colunas do CSV seguem a ordem da tabela: data, cidade, estado, temp_max, temp_min, precipitacao, faixa_termica, condicao_chuva.
