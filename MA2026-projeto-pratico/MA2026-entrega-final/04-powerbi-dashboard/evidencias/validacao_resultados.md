# Validação do painel contra o banco

Consultas de `../dax/validacao.dax` executadas na Exibição de Consulta DAX do Power BI Desktop, com o modelo
atualizado a partir de `turismo.db` (DSN `turismo`), comparadas às evidências SQL de `02-bancodedados-sql/evidencias/`.

| Bloco | Banco (SQL) | Power BI (DAX) | Confere? |
|---|---|---|---|
| V-K4 2024 | 32.064 registros · 3.278.971 disp. · 1.932.456 ocup. · 58,93% · 1.563.028 check-ins · 34.042.822 público · 5.077 avaliações | idem | Sim |
| V-K4 2025 | 32.098 · 3.290.295 · 1.949.487 · 59,25% · 1.599.320 · 32.648.666 · 5.128 | idem | Sim |
| V-K4b (2025, 12 meses) | `k4b_2025_por_mes.csv` (jan 272.861 / 176.793 / 139.032 … dez 283.824 / 180.993 / 2.469.576) | 12 meses idênticos | Sim |
| V-K5 | 59,09 · 0,815 · 4,01 · 82,9 · 59,0 · 23,9 · 122.146 | 59,09 · 0,815 · 4,01 · 82,9 · 59,0 · 23,9 · 122.146 | Sim |
| V-C1 (top 10) | São Paulo/SP 130.473 (64,1%) … Aracati/CE 67.309 (58,0%) | mesmos 10 destinos, mesma ordem e valores | Sim |
| V-C4 | Sem evento 59,0% · Pequeno 51,3% · Médio 78,1% · Grande 87,6% · Mega 97,3% · Não informado 66,2% | idem, mesmos registros e quartos | Sim |
| V-C5 | 850 pares cidade × mês abaixo de 90% | `[Pares Abaixo de 90%]` = 850 | Sim |
| V-C6 | Excelente 37 / 4,65 / 56,4% · Boa 217 / 4,23 / 58,9% · Regular 154 / 3,81 / 59,6% · Baixa 32 / 3,33 / 59,1% | idem | Sim |
| V-CONF | 64.162 / 546 / 10.205 linhas; demais 0 | 64.162 / 546 / 10.205; 14 medidas de conferência = 0 | Sim |

Contagens carregadas na atualização: `dim_destino` 250, `dim_hospedagem` 440, `dim_evento` 55, `dim_tempo` 731,
`fato_ocupacao` 64.162, `fato_evento` 546, `fato_avaliacao` 10.205.

Correções feitas durante a validação:

- `[Conf Coordenadas Fora do Brasil]` passou a exigir latitude **e** longitude preenchidas. Os destinos 11 (Manaus),
  73 (Florianópolis) e 231 (Mossoró) têm só a latitude; no DAX a longitude vazia era comparada como 0 e os três
  apareciam como "fora do Brasil". Com a correção, a medida é 0.
- Bloco V-C6 de `validacao.dax`: o `GROUPBY` passou a agregar primeiro e arredondar depois (o DAX não aceita
  `ROUND` em volta de `CURRENTGROUP()`); o cálculo é o mesmo.
