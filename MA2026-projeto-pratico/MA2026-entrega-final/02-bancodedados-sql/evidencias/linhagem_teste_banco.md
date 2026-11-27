# Teste de linhagem - Etapa 1 -> Etapa 2 -> CSV -> banco -> painel

1. `Turismo_Etapa1_01.xlsx`, aba Cadastros, tabela Localidades: nova linha `9999 | Centro | Cidade Teste | AC | Norte`.
2. `Turismo_02_PowerQuery.xlsx`: Atualizar Tudo -> dDestino 251 linhas, fOcupacao 64.177, fEventos 549, Rejeitados 422.
3. Os 7 CSVs reexportados para `csv/`; `turismo_ddl.sql`, importação, `turismo_carga.sql`, `turismo_views.sql` e
   `turismo_conferencia.sql` reexecutados.
4. Power BI: Atualizar -> página Conferência com 64.177 / 549 / 10.205 e medidas Conf em 0.
5. Desfeito na ordem inversa: Etapa 1 original, Etapa 2 atualizada, CSVs reexportados (idênticos byte a byte aos
   originais), banco e painel com os números originais.

| Verificacao | Original | Com o 9999 | Revertido |
|---|---|---|---|
| Destinos (tabela `destino` / view `dim_destino`) | 250 | **251** | 250 |
| Registros de ocupação (K1) | 64.162 | **64.177** | 64.162 |
| Realizações de eventos (K1) | 546 | **549** | 546 |
| Avaliações (K1) | 10.205 | 10.205 | 10.205 |
| Quartos disponíveis (K1) | 6.569.266 | 6.571.337 | 6.569.266 |
| Quartos ocupados (K1) | 3.881.943 | 3.883.113 | 3.881.943 |
| Hóspedes em check-in (K1) | 3.162.348 | 3.163.250 | 3.162.348 |
| Público de eventos (K1) | 66.691.488 | 66.794.442 | 66.691.488 |
| K4 2024: registros / disponíveis / ocupados | 32.064 / 3.278.971 / 1.932.456 | 32.069 / 3.280.200 / 1.933.159 | 32.064 / 3.278.971 / 1.932.456 |
| K4 2025: registros / disponíveis / ocupados | 32.098 / 3.290.295 / 1.949.487 | 32.108 / 3.291.137 / 1.949.954 | 32.098 / 3.290.295 / 1.949.487 |
| K1 (15 diferencas staging x banco) | todas 0 | todas 0 | todas 0 |
| K2 (foreign_key_check) | vazio | vazio | vazio |
| K3 (12 verificações) | todas 0 | todas 0 | todas 0 |
| K5 (taxa / check-ins por quarto / nota / c/ evento / s/ evento) | 59,09 / 0,815 / 4,01 / 82,9 / 59,0 | 59,09 / 0,815 / 4,01 / 82,9 / 59,0 | 59,09 / 0,815 / 4,01 / 82,9 / 59,0 |

Leitura: as 15 linhas de ocupação e as 3 de eventos com `destino_sk = 9999`, antes rejeitadas por "Destino não
cadastrado", entram em todas as camadas assim que o destino existe no cadastro da Etapa 1; K1 continua com
diferença 0 (staging e banco mudam juntos) e, ao desfazer, os números voltam exatamente aos de antes.
