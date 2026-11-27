# Banco de Dados & SQL — Turismo e Eventos (Equipe 19)

Etapa refeita seguindo o **Guia Prático – Etapa 5: Banco de Dados & SQL** (Prof. Veríssimo), transposto para o
nosso tema (Apêndice F do guia). O banco persiste os dados tratados nas Etapas 1 e 2 em um modelo relacional,
responde a perguntas de negócio com SQL e expõe uma camada em estrela (views) que o Power BI lê.

**Regra de ouro:** o banco não cria nem perde nada. Linhas e somas do banco são idênticas às da Etapa 2
(K1, todas as diferenças 0) e aos números do Power Pivot da Etapa 3 (K4, K4b, K5).

## Entrada e saída

| Entrada | Uso | Origem |
|---|---|---|
| `csv/fOcupacao.csv`, `fEventos.csv`, `fAvaliacoes.csv` | fatos | cópia de `02-powerquery/dados_limpos/` (Etapa 2), conferida célula a célula contra a pasta de trabalho |
| `csv/dHospedagem.csv`, `dEvento.csv`, `dDestino.csv`, `dCalendario.csv` | cadastros | tabelas de mesmo nome de `Turismo_02_PowerQuery.xlsx`, exportadas no mesmo formato dos fatos |
| aba Validacao de `Turismo_03_PowerPivot.xlsx` e medidas da Etapa 3 | números de referência | Etapa 3 |

Formato dos CSVs (o mesmo que a equipe usou em `dados_limpos`): UTF-8, **vírgula** separando colunas,
**ponto** decimal (`4.18`, `-9.9747`), datas `aaaa-mm-dd`, lógicos `TRUE`/`FALSE`. A carga trata esse formato
(ponto não é removido) e aceita também `dd/mm/aaaa`.

| Saída | Conteúdo |
|---|---|
| `turismo.db` | Banco SQLite: 8 tabelas finais + 7 de staging, 9 índices, 7 views. Já carregado. |
| `turismo_ddl.sql` | Estrutura (DDL): tabelas, PK, FK, CHECK, UNIQUE, índices e staging |
| `turismo_carga.sql` | Carga (DML) staging → tabelas finais, reexecutável |
| `turismo_views.sql` | Camada analítica em estrela para o Power BI |
| `turismo_consultas.sql` | 6 consultas de análise (C1 a C6) |
| `turismo_conferencia.sql` | Batimento com a Etapa 2 e a Etapa 3, integridade (K1 a K5) |
| `turismo_diagnostico.sql` | Consultas na staging para quando a carga falhar (D1 a D5) |
| `docs/` | `modelo_relacional.md` (dicionário de dados) e `diagrama_er.png` |
| `evidencias/` | Prints do DB Browser (`estrutura_tabelas.png`, `estrutura_indices_views.png`, `plano_c5.png`, `c5_execucao_db4s.png`), resultado de cada consulta (C1–C6, K1–K5) em CSV, catálogo do banco, plano da C5 em texto, imagens em `renders/` e `linhagem_teste_banco.md` |
| `ferramentas/recriar_banco.py` | Opcional: recria o banco inteiro pela linha de comando |

## Como executar (DB Browser for SQLite 3.12+)

1. **Arquivo → Abrir Banco de Dados** → `turismo.db` (ou **Novo Banco de Dados** com esse nome, nesta pasta).
   Aba **Editar Pragmas**: *Chaves Estrangeiras* marcada.
2. Aba **Executar SQL** → abrir `turismo_ddl.sql` → **F5** → **Escrever Alterações** (Ctrl+S).
3. **Arquivo → Importar → Tabela de arquivo CSV**, uma vez para cada arquivo de `csv/`:
   *Nomes das colunas na primeira linha* marcado; *Separador* **vírgula**; *Caractere de citação* `"`;
   *Codificação* UTF-8; *Aparar campos* marcado. Nome da tabela e destino:

   | CSV | Tabela |
   |---|---|
   | fOcupacao.csv | stg_ocupacao |
   | fEventos.csv | stg_eventos |
   | fAvaliacoes.csv | stg_avaliacoes |
   | dHospedagem.csv | stg_hospedagem |
   | dEvento.csv | stg_evento |
   | dDestino.csv | stg_destino |
   | dCalendario.csv | stg_calendario |

   Ao aviso de que a tabela já existe, **Sim** (importar para ela). Depois, **Escrever Alterações**.
4. Abrir e executar `turismo_carga.sql` (F5). Se parar com erro, **Reverter Alterações**, rode
   `turismo_diagnostico.sql` e corrija na Etapa 1/2. Sem erro: **Escrever Alterações**.
5. Abrir e executar `turismo_views.sql` (F5) → **Escrever Alterações**.
6. `turismo_consultas.sql` e `turismo_conferencia.sql`: selecione **uma** consulta e **Ctrl+Enter**.
7. Feche o DB4S (ou grave) antes de abrir o banco no Power BI: com alterações pendentes ele fica bloqueado.

Alternativa pela linha de comando (faz os passos 2 a 6 e grava `evidencias/`):
`python ferramentas/recriar_banco.py --conferir` (Python 3, sem bibliotecas extras).

SGBD usado na geração deste pacote: **SQLite 3.53.1** (`SELECT sqlite_version();`). No DB4S do laboratório a
versão pode ser outra; os scripts usam só recursos presentes desde o SQLite 3.25.

## Consultas de análise (pergunta central: como sazonalidade, eventos e avaliações influenciam a ocupação?)

Taxa de ocupação sempre como `SUM(quartos_ocupados) / SUM(quartos_disponiveis)`, nunca a média das taxas.

| # | Pergunta | Papel (Apêndice F do guia) | Resultado na base |
|---|---|---|---|
| C1 | Quais 10 destinos (cidade/UF) mais ocupam quartos? | ranking | São Paulo/SP lidera (130.473 quartos, 64,1%), seguido de Salvador/BA e Fortaleza/CE |
| C2 | Em que meses cada região fica acima ou abaixo do seu padrão? | realizado × esperado | 120 linhas (5 regiões × 24 meses); referência = taxa histórica 2024–2025 da região |
| C3 | Quantos check-ins por quarto ocupado e qual a taxa, por tipo de acomodação e tipo de dia? | razão por segmento | 24 linhas; check-ins/quarto entre 0,77 e 0,85 |
| C4 | Dias com evento no destino ocupam mais? E eventos maiores? | cruzamento com o fator | Sem evento 59,0%; Pequeno 51,3%; Médio 78,1%; Grande 87,6%; Mega 97,3% |
| C5 | Quais cidades e meses ficaram abaixo de 90% da taxa histórica da cidade? | exceções (HAVING) | 850 de 2.592 pares cidade × mês (ver decisão abaixo) |
| C6 | Hospedagens mais bem avaliadas ocupam mais? | segundo fator da pergunta | Não: Excelentes 56,4% × Regulares 59,6% |

## Batimento com a Etapa 2 e a Etapa 3

K1 (staging × banco): **todas as 15 diferenças são 0** (`evidencias/k1_batimento.csv`). K2 vazio. K3: as 12
verificações com 0 ocorrências.

| Indicador | Etapa 3 | Banco (consulta) | Diferença |
|---|---|---|---|
| Linhas fOcupacao | 64.162 (aba Conferencia) | K1 / K4 64.162 | 0 |
| Linhas fEventos | 546 | K1 546 | 0 |
| Linhas fAvaliacoes | 10.205 | K1 10.205 | 0 |
| Quartos disponíveis 2025 | 3.290.295 (Validacao, Total Geral) | K4 3.290.295 | 0 |
| Quartos ocupados 2025 | 1.949.487 (Validacao) | K4 1.949.487 | 0 |
| Público de eventos 2025 | 32.648.666 (Validacao) | K4 32.648.666 | 0 |
| Janeiro/2025 disponíveis / ocupados / público | 272.861 / 176.793 / 139.032 (Validacao) | K4b, mesma linha | 0 |
| Os 12 meses de 2025 | Validacao | K4b (12 linhas) | 0 em todos |
| Taxa de Ocupação % (base) | [Taxa de Ocupação %] = 59,09% * | K5 59.09 | 0 |
| Taxa c/ evento / s/ evento | [Taxa Ocupação c/ Evento %] 82,9% / 59,0% * | K5 82.9 / 59.0 | 0 |
| Nota Média Válida | [Nota Média Válida] = 4,01 * | K5 4.01 | 0 |

Conferência extra com a Etapa 4 (VBA): o relatório de exemplo `01-vba/relatorios/Resumo_01-03-2025_EXEMPLO.pdf`
bate com as views do banco em todos os indicadores de 01/03/2025 — 7.786 / 4.790 quartos, 61,5%, 56 cidades,
4 eventos / 2.727.961 de público, nota 3,89 (14 avaliações), fim de semana / verão, 22 de 56 cidades em vermelho.

\* Medidas da Etapa 3 (`03-powerpivot/dax/medidas_powerbi_dashboard.dax`) calculadas sobre os mesmos dados; detalhe
em `docs/conferencia_power_pivot.md`.

## Decisões registradas

- **Sem cabeçalho/itens.** Os fatos do tema não têm itens (ver `docs/modelo_relacional.md`). A normalização
  aparece em `uf`, separada de `destino`.
- **Referência no lugar de meta.** A base não tem metas. O "esperado" é a taxa histórica 2024–2025 da própria
  região (C2) ou cidade (C5) — a mesma regra do vermelho da macro VBA (`01-vba`). Não se inventou nenhuma meta.
- **C5 tem lista longa (850 pares).** A referência não desconta a sazonalidade: maio, janeiro e abril
  concentram os pares abaixo de 90%. A lista é o retrato da baixa temporada por cidade, e o painel mostra o mesmo
  no mapa de calor região × mês.
- **Evento no mesmo destino e dia.** Um registro de ocupação está "com evento" quando há realização no mesmo
  `destino_sk` e na mesma data — exatamente a regra da medida `[Ocupados c/ Evento]` da Etapa 3 (TREATAS).
  O porte do dia é o maior porte entre os eventos daquele destino naquele dia.
- **Check-ins, não hóspedes presentes.** `total_hospedes_checkin` conta os check-ins do dia; a razão
  `checkins_por_quarto` (≈ 0,82) mede rotatividade, por isso fica abaixo de 1.
- **Notas 0,00.** As 20 avaliações com nota 0 entram no banco (fidelidade à Etapa 2) e ficam fora das médias
  (C6, K5), como `[Nota Média Válida]` da Etapa 3.
- **Taxa não armazenada.** `Taxa_Ocupacao` é derivada; a view recalcula. Em 64 registros o arredondamento
  difere em 0,0001 (Power Query arredonda 0,68125 para 0,6812; o SQLite para 0,6813). A K3 aceita essa
  tolerância; os KPIs não são afetados porque usam somas.
- **Ranking da C1.** Desempate por `cidade_uf` em ordem alfabética (não houve empate no top 10).
- **Clima / API.** O professor retirou a obrigatoriedade das APIs; o banco não tem a tabela de clima. A pasta
  `03-api-web` foi mantida como estava e não é usada pelo banco nem pelo painel.
- **Pasta.** O guia sugere `MA2026-entrega-parcial/05-sql`; mantivemos `MA2026-entrega-final/02-bancodedados-sql`,
  que é a estrutura do repositório definida na proposta técnica da equipe.

## Plano de execução (índices)

`evidencias/plano_c5.png` (print do DB Browser) e `evidencias/plano_c5.txt` (as 17 linhas completas) mostram `SEARCH ... USING INDEX` nas tabelas do lado N (`ix_ocupacao_destino_data`,
`ix_calendario_mes`, `ix_destino_uf`). O único `AUTOMATIC COVERING INDEX` é sobre a CTE `hist` (resultado
temporário da própria consulta), em que não se cria índice permanente.

## SQLite × MySQL 8

As consultas são SQL padrão, com duas trocas para o MySQL: `a || b` vira `CONCAT(a, b)` (no MySQL `||` é "ou"),
e `PRAGMA ...` é removido (o InnoDB sempre verifica FK; use `information_schema` para o catálogo). Na carga, as
datas já estão em `aaaa-mm-dd`; no calendário, troque `DATE(d, '+1 day')` por `d + INTERVAL 1 DAY` e
`STRFTIME('%w', d)` por `DAYOFWEEK(d) - 1`. Importação no MySQL: `LOAD DATA LOCAL INFILE ... FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"' IGNORE 1 LINES`. Declare `tipo_acomodacao`, `porte` e `regiao` com
`COLLATE utf8mb4_0900_as_cs` para o CHECK diferenciar maiúsculas e acentos, como no SQLite.

## Pendências herdadas da Etapa 2 (o banco evidencia, não corrige)

Notas acima de 5 e público aproximado (rejeitados na Etapa 2); códigos 9999 de destino/hospedagem; 50 registros
sem check-in; 10 registros com check-ins muito acima dos quartos ocupados (ex.: 13.600 em 182 quartos — aceitos e
pendentes na auditoria); 9 latitudes e 8 longitudes vazias; capacidade vazia em 10 hospedagens; porte vazio nos
eventos 10 e 38 ("Não informado" nas views).

## Teste de linhagem (Seção 7.3 do guia)

Destino de teste `9999 | Centro | Cidade Teste | AC | Norte` incluído na tabela Localidades de
`Turismo_Etapa1_01.xlsx` → Etapa 2 atualizada → 7 CSVs reexportados → DDL, importação, carga e views reexecutados.

| Verificação | Original | Com o 9999 | Depois de desfazer |
|---|---|---|---|
| Destinos (`destino` / `dim_destino`) | 250 | 251 | 250 |
| Registros de ocupação | 64.162 | 64.177 (+15 antes rejeitados por "Destino não cadastrado") | 64.162 |
| Realizações de eventos | 546 | 549 (+3) | 546 |
| Quartos disponíveis / ocupados | 6.569.266 / 3.881.943 | 6.571.337 / 3.883.113 | 6.569.266 / 3.881.943 |
| Público de eventos | 66.691.488 | 66.794.442 | 66.691.488 |
| K1 (15 diferenças) | todas 0 | todas 0 | todas 0 |
| K2 (foreign_key_check) | vazio | vazio | vazio |
| K3 (12 verificações) | todas 0 | todas 0 | todas 0 |

A correção feita na Etapa 1 chega ao banco e, pelas views, ao painel (`04-powerbi-dashboard/evidencias/linhagem_painel_com_9999.png`).
Ao desfazer (Etapa 1 original, Etapa 2 atualizada de novo), os 7 CSVs voltaram a ser idênticos byte a byte aos
desta pasta e o banco voltou aos números acima. Detalhe em `evidencias/linhagem_teste_banco.md`.

## Tabela de conferência da entrega

| Item | Resultado esperado | Como verificar | Valor neste pacote | Status |
|---|---|---|---|---|
| 1 | Banco no lugar certo | Explorador | `02-bancodedados-sql/turismo.db` | Concluído |
| 2 | Verificação de FK ligada | `PRAGMA foreign_keys;` | 1 (todo script começa com `PRAGMA foreign_keys = ON`) | Concluído |
| 3 | Estrutura completa | `evidencias/estrutura_tabelas.png`, `estrutura_indices_views.png`, `estrutura.csv` | 8 tabelas finais, 7 staging, 9 índices, 7 views | Concluído |
| 4 | Restrições nomeadas | `turismo_ddl.sql` | pk_, fk_, ck_, uq_ em todas as tabelas | Concluído |
| 5 | Entrada é a Etapa 2 | `csv/` e staging | nenhum INSERT ... VALUES de dados | Concluído |
| 6 | Calendário contínuo | K1, K3 | 731 dias / 208 fins de semana / 26 feriados | Concluído |
| 7 | Carga reexecutável | rodar a carga duas vezes | mesmos números | Concluído |
| 8 | Batimento com a Etapa 2 | K1 | 15 diferenças 0 | Concluído |
| 9 | Integridade referencial | K2, K3 | K2 vazio; K3 tudo 0 | Concluído |
| 10 | Batimento com a Etapa 3 | K4, K4b, K5 | 59,09% / 82,9% / 59,0% / 4,01; 2025 mês a mês | Concluído |
| 11 | Pelo menos 4 consultas | `turismo_consultas.sql` | 6 consultas, resultados em `evidencias/`; C5 no DB Browser: `c5_execucao_db4s.png` (850 linhas) | Concluído |
| 12 | Views para o Power BI | estrutura | 7 views; fato_ocupacao 64.162 linhas | Concluído |
| 13 | Índices em uso | `evidencias/plano_c5.png`, `plano_c5.txt` | SEARCH ... USING INDEX | Concluído |
| 14 | Linhagem funciona | seção acima | 64.177 com o 9999 e volta a 64.162 | Concluído |
| 15 | Documentação | `docs/` | modelo_relacional.md, diagrama_er.png | Concluído |
| 16 | Artefatos no repositório | pasta `02-bancodedados-sql` | `.db`, 6 scripts, `csv/`, `docs/`, `evidencias/` (prints do DB Browser, CSVs, renders, plano da C5), README | Concluído |
| 17 | Escopo respeitado | ler os scripts | sem dados corrigidos à mão; sem painel | Concluído |

Antes do commit: **Escrever Alterações** e **Arquivo → Fechar Banco de Dados**; acrescente `*.db-journal` ao
`.gitignore`. Cada integrante deve ter commits próprios.
