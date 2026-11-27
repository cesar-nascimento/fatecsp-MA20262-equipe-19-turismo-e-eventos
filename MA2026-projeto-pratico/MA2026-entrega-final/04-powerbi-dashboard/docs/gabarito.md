# Gabarito do painel — valores esperados (base completa, sem filtros)

Calculados com SQL sobre as views de `turismo.db` (mesmas regras das medidas). Use para conferir cada visual
depois de **Atualizar**. Formato brasileiro (vírgula decimal).

## Página 1 – Visão Executiva

**V1 (cartão):** Taxa de Ocupação 59,1% | Quartos Ocupados 3.881.943 | Hóspedes em Check-in 3.162.348 | Nota Média Válida 4,01 | Público Total 66.691.488. Título: "Como está a ocupação? – todas as regiões".

**V2 (linha, taxa por mês e ano):**

| Mês | 2024 | 2025 |
|---|---:|---:|
| Janeiro | 65,9% | 64,8% |
| Fevereiro | 63,9% | 64,1% |
| Março | 55,6% | 56,3% |
| Abril | 54,0% | 55,8% |
| Maio | 51,7% | 50,9% |
| Junho | 51,7% | 52,6% |
| Julho | 66,1% | 66,5% |
| Agosto | 56,0% | 56,3% |
| Setembro | 59,6% | 59,4% |
| Outubro | 60,8% | 60,9% |
| Novembro | 59,6% | 59,8% |
| Dezembro | 62,2% | 63,8% |

**V3 (barras, taxa por região, maior primeiro):** Centro-Oeste 60,6%; Sul 60,4%; Sudeste 59,9%; Norte 59,3%; Nordeste 57,4%.

**V4 (dispersão lat/long):** 108 bolhas (uma por cidade/UF), 5 cores de região; a maior é São Paulo/SP (130.473 quartos ocupados).

**V5 (mapa de calor, Índice vs Histórico, região × mês, 2024+2025):** verde ≥ 100%, amarelo 90–99,9%, vermelho < 90%.

| Região | Jan | Fev | Mar | Abr | Mai | Jun | Jul | Ago | Set | Out | Nov | Dez |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Centro-Oeste | 84,4% | 88,9% | 95,0% | 98,7% | 103,0% | 103,8% | 102,4% | 109,6% | 110,9% | 113,2% | 106,8% | 84,1% |
| Nordeste | 129,4% | 120,8% | 96,6% | 87,5% | 75,9% | 76,8% | 120,1% | 87,3% | 93,7% | 95,4% | 97,5% | 119,9% |
| Norte | 82,2% | 89,5% | 92,3% | 95,9% | 102,5% | 100,6% | 96,6% | 111,4% | 115,8% | 121,2% | 107,6% | 83,7% |
| Sudeste | 112,1% | 110,4% | 94,4% | 94,1% | 86,6% | 89,9% | 112,4% | 92,9% | 99,2% | 101,0% | 100,1% | 107,3% |
| Sul | 106,8% | 105,5% | 92,8% | 96,7% | 88,5% | 91,0% | 112,4% | 93,4% | 99,6% | 102,9% | 101,4% | 108,7% |

## Página 2 – Hospedagens & Avaliações

**V1 (Top 10 destinos, quartos ocupados):** São Paulo/SP 130.473; Salvador/BA 111.173; Fortaleza/CE 86.555; Bombinhas/SC 85.384; São Luís/MA 79.877; Penha/SC 74.967; Curitiba/PR 72.987; Teresina/PI 72.243; Cuiabá/MT 71.094; Aracati/CE 67.309 (= C1).

**V2 (matriz tipo × região, taxa):**

| Tipo | Centro-Oeste | Nordeste | Norte | Sudeste | Sul |
|---|---:|---:|---:|---:|---:|
| Apart-hotel | 63,8% | 56,0% | 60,4% | 62,9% | 59,2% |
| Camping | 50,4% | 60,9% | 53,4% | 59,1% | 59,5% |
| Chalé | 59,2% | 52,7% | 62,5% | 55,4% | 62,0% |
| Flat | 57,4% | 57,9% | 58,1% | 59,8% | 58,1% |
| Hostel | 57,6% | 61,6% | 61,9% | 57,9% | 56,5% |
| Hotel | 61,1% | 57,8% | 59,3% | 59,5% | 61,3% |
| Pousada | 54,0% | 56,9% | 58,2% | 56,6% | 57,6% |
| Resort | – | 55,8% | – | 61,9% | 60,7% |

**V3 (treemap, quartos ocupados por tipo):** Hotel 2.199.087; Apart-hotel 532.415; Resort 490.276; Flat 316.373; Pousada 199.365; Hostel 85.107; Camping 41.340; Chalé 17.980.

**V4 (dispersão nota × taxa):** 440 pontos (uma hospedagem cada). Por faixa de nota (= C6): Excelente 56,4%; Boa 58,9%; Regular 59,6%; Baixa 59,1% — a nota não explica a ocupação.

**V5 (cartão):** Nota Média Válida 4,01 | Qtd Avaliações 10.205 | Check-ins por Quarto 0,815 | Hospedagens Ativas 440.

## Página 3 – Eventos & Ocupação

**V1 (colunas) e V4 (matriz) por porte do evento do dia (= C4):**

| Porte | Registros | Quartos ocupados | Taxa |
|---|---:|---:|---:|
| Sem evento | 63.951 | 3.864.313 | 59,0% |
| Pequeno | 18 | 994 | 51,3% |
| Médio | 64 | 4.270 | 78,1% |
| Grande | 78 | 8.425 | 87,6% |
| Mega | 48 | 3.547 | 97,3% |
| Não informado | 3 | 394 | 66,2% |

**V2 (dispersão por evento):** 55 eventos; os que têm realização no mesmo destino de uma hospedagem mostram [Taxa nos Dias do Evento]; os demais ficam sem ponto no eixo Y (o destino não tem registro de ocupação naquele dia).

**V5 (cartão):** Taxa c/ Evento 82,9% | Taxa s/ Evento 59,0% | Ganho por Evento +23,9 p.p. | Público Total 66.691.488.

**V3 (colunas = público, linha = taxa, por mês, 2024+2025):**

| Mês | Público | Taxa |
|---|---:|---:|
| Janeiro | 318.389 | 65,4% |
| Fevereiro | 18.667.978 | 64,0% |
| Março | 12.793.257 | 56,0% |
| Abril | 31.480 | 54,9% |
| Maio | 60.372 | 51,3% |
| Junho | 13.063.804 | 52,1% |
| Julho | 976.970 | 66,3% |
| Agosto | 1.629.396 | 56,1% |
| Setembro | 1.558.659 | 59,5% |
| Outubro | 10.577.035 | 60,8% |
| Novembro | 1.610.824 | 59,7% |
| Dezembro | 5.403.324 | 63,0% |

## Páginas de apoio

**Detalhe do Destino (São Paulo/SP):** Taxa 64,1% | Índice vs Histórico 100,0% (sem filtro de período) | Quartos Ocupados 130.473. Os números por tipo e por tipo de dia seguem a C3 filtrada pela cidade.

**Conferência:** Conf Linhas 64.162 / 546 / 10.205; todas as demais medidas Conf = 0. Tabela por ano = K4 (2024: 3.278.971 / 1.932.456 / 58,9%; 2025: 3.290.295 / 1.949.487 / 59,2%).

**Medida [Pares Abaixo de 90%]:** 850 (= linhas da C5).
