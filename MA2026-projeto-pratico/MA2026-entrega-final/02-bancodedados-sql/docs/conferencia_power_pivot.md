# Conferência com o Power Pivot (Etapa 3)

Valores da Etapa 3 lidos em `MA2026-entrega-parcial/03-powerpivot/Turismo_03_PowerPivot.xlsx` (abas Validacao e
Conferencia) comparados com o `turismo.db` (consultas K1, K4, K4b e K5 de `turismo_conferencia.sql`).

| Medida / indicador | Onde está na Etapa 3 | Etapa 3 | Banco | Diferença |
|---|---|---|---|---|
| Linhas fOcupacao / fEventos / fAvaliacoes | aba Conferencia (Aceitas) | 64.162 / 546 / 10.205 | K1 64.162 / 546 / 10.205 | 0 |
| Quartos disponíveis 2025 | aba Validacao, Total Geral | 3.290.295 | K4 3.290.295 | 0 |
| Quartos ocupados 2025 | aba Validacao, Total Geral | 1.949.487 | K4 1.949.487 | 0 |
| Público de eventos 2025 | aba Validacao, Total Geral | 32.648.666 | K4 32.648.666 | 0 |
| Janeiro/2025: disponíveis / ocupados / público | aba Validacao | 272.861 / 176.793 / 139.032 | K4b 272.861 / 176.793 / 139.032 | 0 |
| Os 12 meses de 2025 | aba Validacao | 12 linhas | K4b, 12 linhas iguais | 0 em todos |
| [Taxa de Ocupação %] (base inteira) | medida da Etapa 3 | 59,09% | K5 59,09 | 0 |
| [Taxa Ocupação c/ Evento %] / [s/ Evento %] | medidas da Etapa 3 | 82,9% / 59,0% | K5 82,9 / 59,0 | 0 |
| [Nota Média Válida] | medida da Etapa 3 | 4,01 | K5 4,01 | 0 |

As quatro medidas são as da Etapa 3 (`03-powerpivot/dax/medidas_powerbi_dashboard.dax`), reescritas em
`04-powerbi-dashboard/dax/medidas_finais.dax` só com a troca dos nomes de tabela (fOcupacao → fato_ocupacao etc.)
e calculadas no Power BI sobre os mesmos dados: os CSVs de fatos do banco são idênticos, byte a byte, aos de
`02-powerquery/dados_limpos`, que alimentam o Power Pivot (`04-powerbi-dashboard/evidencias/validacao_resultados.md`).
