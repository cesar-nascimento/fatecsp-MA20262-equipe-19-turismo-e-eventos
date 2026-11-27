# Modelo do Power BI — Turismo_Dashboard

![Diagrama do modelo](diagrama_modelo.png)

## Fonte

Banco `02-bancodedados-sql/turismo.db` (SQLite) via ODBC: driver *SQLite3 ODBC Driver* 64 bits, DSN de usuário
`turismo`, parâmetro `pConexaoODBC = "dsn=turismo"`. Modo **Importar**. Só as views são importadas (nunca as
tabelas `stg_*` nem as tabelas de armazenamento). Nenhum dado é digitado no Power BI.

## Tabelas

| Tabela (= view) | Grão | Chave | Linhas | Colunas visíveis ao usuário |
|---|---|---|---:|---|
| dim_destino | destino (bairro) | destino_sk | 250 | destino, cidade_uf, bairro, cidade, uf, regiao, latitude, longitude |
| dim_hospedagem | hospedagem | hospedagem_sk | 440 | hospedagem, tipo_acomodacao, capacidades |
| dim_evento | evento | evento_sk | 55 | evento, porte (ordenado por ordem_porte) |
| dim_tempo | dia | data (tabela de datas) | 731 | hierarquia Calendário (ano › trimestre › nome_mes › data), ano_mes, nome_mes, nome_dia, estacao, tipo_dia, feriado, fim_de_semana |
| fato_ocupacao | hospedagem × dia | id | 64.162 | situacao_evento, porte_evento_dia (as quantidades ficam ocultas: use as medidas) |
| fato_evento | evento × dia | id | 546 | — (tudo oculto; use as medidas) |
| fato_avaliacao | avaliação | id | 10.205 | — (tudo oculto; use as medidas) |
| _Medidas | — | — | 0 | 54 medidas em 8 pastas |

## Relacionamentos (todos N:1, ativos, filtro em direção única)

| Id | De (N, fato) | Para (1, dimensão) | Etapa 3 |
|---|---|---|---|
| R1 | fato_ocupacao[hospedagem_sk] | dim_hospedagem[hospedagem_sk] | R1 |
| R2 | fato_ocupacao[destino_sk] | dim_destino[destino_sk] | R2 |
| R3 | fato_ocupacao[data] | dim_tempo[data] | R3 |
| R4 | fato_evento[evento_sk] | dim_evento[evento_sk] | R4 |
| R5 | fato_evento[destino_sk] | dim_destino[destino_sk] | R5 |
| R6 | fato_evento[data] | dim_tempo[data] | R6 |
| R7 | fato_avaliacao[hospedagem_sk] | dim_hospedagem[hospedagem_sk] | R7 |
| R8 | fato_avaliacao[destino_sk] | dim_destino[destino_sk] | R8 |
| R9 | fato_avaliacao[data] | dim_tempo[data] | R9 |

Fatos nunca se ligam entre si. A relação "ocupação no dia do evento" não é um relacionamento: vem pronta na
coluna `situacao_evento` (regra da view, igual à consulta C4) e é conferida pela medida `[Taxa nos Dias do Evento]`,
que usa `TREATAS` exatamente como a medida `[Ocupados c/ Evento]` da Etapa 3 (`[Conf Dif Evento]` = 0).

## Configurações do modelo já gravadas no projeto

- Data/hora automática **desligada** (`__PBI_TimeIntelligenceEnabled = 0`): sem tabelas `LocalDateTable`.
- `dim_tempo` marcada como tabela de datas (coluna `data`); `nome_mes` ordenado por `mes`, `nome_dia` por
  `dia_semana`, `porte` por `ordem_porte`, `porte_evento_dia` por `ordem_porte_dia`.
- Medidas implícitas desencorajadas (`discourageImplicitMeasures`): todo número vem de uma medida explícita.
- `latitude`/`longitude` com categoria de dados Latitude/Longitude; anos, meses, coordenadas e chaves com
  *Não resumir*.

## Correspondência de nomes Etapa 3 → banco → Power BI

| Etapa 3 (Power Pivot) | Banco (view) | Power BI |
|---|---|---|
| fOcupacao | fato_ocupacao | fato_ocupacao |
| fOcupacao[total_hospedes_checkin] | hospedes_checkin | fato_ocupacao[hospedes_checkin] |
| fEventos[publico_real_confirmado] | publico | fato_evento[publico] |
| fAvaliacoes[nota_geral] | nota | fato_avaliacao[nota] |
| dDestino[estado], [regiao_geografica] | uf, regiao | dim_destino[uf], [regiao] |
| dHospedagem[nome_estabelecimento] | hospedagem | dim_hospedagem[hospedagem] |
| dEvento[nome_evento], [porte_evento] | evento, porte | dim_evento[evento], [porte] |
| dCalendario | dim_tempo | dim_tempo |
| [Taxa de Ocupação %] | — | [Taxa de Ocupação %] (mesma fórmula) |
| [Nota Média Válida] | — | [Nota Média Válida] (mesma fórmula) |
| [Taxa Ocupação c/ Evento %] (TREATAS) | situacao_evento | [Taxa c/ Evento %] + [Taxa nos Dias do Evento] (TREATAS) |
| [Público Total], [Público Mês Anterior] | — | [Público Total]; tempo em [Ocupados Mês Anterior], [Taxa Ano Anterior] |
