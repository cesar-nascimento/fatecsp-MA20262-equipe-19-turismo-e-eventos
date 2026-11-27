# MA2026 — Entrega final · Turismo e Eventos (Equipe 19)

Pergunta central: **como a sazonalidade, os eventos e as avaliações influenciam o turismo e a ocupação dos destinos?**

As etapas de Banco de Dados e de Dashboard foram **refeitas** seguindo os guias do professor
(*Etapa 5 – Banco de Dados & SQL* e *Etapa V – Dashboard no Power BI*), transpostos para o tema da equipe e
alimentados apenas pelas Etapas 1, 2 e 3 (`MA2026-entrega-parcial`). Nada é digitado: a linha é
Etapa 1 → Etapa 2 (Power Query) → CSV → banco (staging → tabelas → views) → Power BI.

| Pasta | Etapa | Situação |
|---|---|---|
| `01-vba/` | Automação VBA (macro GerarResumoDiario) | Mantida. Só o caminho do arquivo de origem no README foi corrigido. O exemplo de 01/03/2025 bate com o banco novo. |
| `02-bancodedados-sql/` | Banco de Dados & SQL | **Refeita**: DDL com PK/FK/CHECK/UNIQUE, staging, carga a partir dos CSVs da Etapa 2, 7 views em estrela, 6 consultas, conferência (K1 zerada; K4/K5 batem com a Etapa 3). |
| `03-api-web/` | APIs (opcional) | Mantida e não usada (APIs deixaram de ser obrigatórias). Scripts `sql_clima/` ajustados aos nomes do banco novo. |
| `04-powerbi-dashboard/` | Dashboard Power BI | **Refeita**: `Turismo_Dashboard.pbix` (e o mesmo projeto em PBIP) com ODBC no banco, 9 relacionamentos, 54 medidas, 3 páginas + detalhamento, dica e conferência; PDF exportado; validação DAX contra o SQL com diferença 0. |

## Ordem para apresentar ou reproduzir

1. `02-bancodedados-sql/README.md` — o banco já vem carregado (`turismo.db`); os passos recriam do zero.
2. `04-powerbi-dashboard/README.md` — DSN `turismo` apontando para `02-bancodedados-sql/turismo.db`; abrir
   `Turismo_Dashboard.pbix` e **Atualizar**.

## Números-chave (iguais em Etapa 3, banco e painel)

| Indicador | Valor |
|---|---|
| Registros de ocupação / eventos / avaliações | 64.162 / 546 / 10.205 |
| Taxa de ocupação 2024–2025 | 59,09% (2024: 58,93%; 2025: 59,25%) |
| Taxa com evento no destino × sem evento | 82,9% × 59,0% (+23,9 p.p.); Mega 97,3%, Grande 87,6% |
| Nota média válida | 4,01 — hospedagens mais bem avaliadas não ocupam mais (Excelentes 56,4% × Regulares 59,6%) |
| Sazonalidade | Julho (66%) e janeiro (65%) no topo; maio e junho (≈ 51–52%) no fundo |

## Situação da entrega

- `04-powerbi-dashboard/Turismo_Dashboard.pbix` e `Turismo_Dashboard.pdf` gerados no Power BI Desktop a partir do banco
  (DSN `turismo`); validação DAX × SQL com todas as diferenças 0 (`evidencias/validacao_resultados.md`).
- Teste de linhagem executado da Etapa 1 até o painel e desfeito (`02-bancodedados-sql/evidencias/linhagem_teste_banco.md`).
- Batimento com a Etapa 3 registrado em `02-bancodedados-sql/docs/conferencia_power_pivot.md`.
