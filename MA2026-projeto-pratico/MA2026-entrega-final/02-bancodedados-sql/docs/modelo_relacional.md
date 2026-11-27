# Modelo relacional — turismo.db (SQLite)

Origem: `MA2026-entrega-parcial/02-powerquery/Turismo_02_PowerQuery.xlsx` (Etapa 2), exportada em `csv/`
(fOcupacao, fEventos, fAvaliacoes, dHospedagem, dEvento, dDestino, dCalendario). Nenhum dado é digitado.

Scripts, na ordem: `turismo_ddl.sql` → (importar os 7 CSVs) → `turismo_carga.sql` → `turismo_views.sql`
→ `turismo_consultas.sql` / `turismo_conferencia.sql`. Diagnóstico de carga: `turismo_diagnostico.sql`.

![Diagrama entidade-relacionamento](diagrama_er.png)

## Duas camadas

1. **Armazenamento (tabelas)** — normalizado, com chaves e restrições. A diferença em relação à Etapa 3 é a
   tabela `uf`: em `dDestino` a região se repetia em cada bairro do estado (estado → região é dependência
   transitiva). No banco, a região aparece uma única vez por estado (3ª forma normal) e uma contradição
   (o mesmo estado em duas regiões) seria recusada pela chave primária.
2. **Analítica (views)** — remonta a estrela da Etapa 3 para o Power BI: `dim_destino` junta `destino` e `uf`
   de volta; as regras "por linha" (taxa do registro, tipo do dia, situação de evento) ficam só nas views.

Por que não dividir os fatos em cabeçalho e itens, como cupom/item_cupom no projeto modelo? Porque nenhum fato
do tema tem itens: um registro de ocupação é uma hospedagem em um dia; uma realização é um evento em um dia;
uma avaliação é uma nota. O guia (Apêndice F) prevê esse caso: "se o evento não tiver itens, uma única tabela
de fato basta". Também não há dependência hospedagem → destino que permitisse tirar `destino_sk` dos fatos:
39 das 440 hospedagens aparecem em mais de um destino na Etapa 2.

## Tabelas

| Tabela | Papel | Grão (1 linha =) | PK | FKs | Outras restrições | Linhas |
|---|---|---|---|---|---|---:|
| uf | dimensão | estado | sigla | — | CHECK região (5 valores) | 27 |
| destino | dimensão | bairro de uma cidade | destino_sk | uf | CHECK coordenadas no Brasil | 250 |
| hospedagem | dimensão | estabelecimento | hospedagem_sk | — | CHECK tipo (8 valores), capacidade > 0 | 440 |
| evento | dimensão | evento do cadastro | evento_sk | — | CHECK porte (4 valores ou vazio) | 55 |
| calendario | dimensão | dia (01/01/2024 a 31/12/2025) | data | — | CHECK mês, dia da semana, Sim/Não, estação | 731 |
| ocupacao | fato | hospedagem em um dia | id | data, destino_sk, hospedagem_sk | UNIQUE (hospedagem_sk, data); disponíveis > 0; 0 ≤ ocupados ≤ disponíveis | 64.162 |
| realizacao_evento | fato | evento em um dia | id | data, destino_sk, evento_sk | UNIQUE (evento_sk, data); público ≥ 0 | 546 |
| avaliacao | fato | uma avaliação | id | data, destino_sk, hospedagem_sk | nota entre 0 e 5 | 10.205 |
| stg_* (7) | staging | linha do CSV, tudo texto | — | — | nenhuma (área de recebimento) | = CSV |

## Mapeamento Etapa 2 → banco (dicionário de dados)

| Etapa 2 (tabela[coluna]) | Banco (tabela.coluna) | Regra / tipo |
|---|---|---|
| fOcupacao[id] | ocupacao.id | INT, PK |
| fOcupacao[data] | ocupacao.data | DATE gravada como aaaa-mm-dd; FK para calendario |
| fOcupacao[destino_sk], [hospedagem_sk] | ocupacao.destino_sk, .hospedagem_sk | INT; FKs |
| fOcupacao[quartos_disponiveis], [quartos_ocupados] | ocupacao.quartos_disponiveis, .quartos_ocupados | INT; CHECK disponíveis > 0 e ocupados ≤ disponíveis |
| fOcupacao[total_hospedes_checkin] | ocupacao.hospedes_checkin | INT, pode ser vazio (50 linhas aceitas na Etapa 2) |
| fOcupacao[Taxa_Ocupacao] | — (não armazenada) | Derivada: recalculada na view `fato_ocupacao.taxa_ocupacao` e conferida na K3 |
| fEventos[*] | realizacao_evento | publico_real_confirmado → publico |
| fAvaliacoes[nota_geral] | avaliacao.nota | DECIMAL(4,2), CHECK 0 a 5; as 20 notas 0,00 entram (regra da Etapa 3: ficam fora só da média válida) |
| [Linha_Origem] (3 fatos) | — (não armazenada) | Rastreabilidade já documentada na Etapa 2; continua na staging |
| dDestino[estado], [regiao_geografica] | uf.sigla, uf.regiao | DISTINCT na carga |
| dDestino[demais] | destino | estado → uf (FK) |
| dHospedagem[*] | hospedagem | nome_estabelecimento → nome; capacidade_total_* → capacidade_* |
| dEvento[*] | evento | nome_evento → nome; porte_evento → porte |
| dCalendario | calendario | Dias gerados por SQL (CTE recursiva); feriado e estação lidos de dCalendario; K3 confere o resto |
| Rejeitados | — (não carregada) | Auditoria fica na Etapa 2; aqui só entra o que foi aceito |

## Views para o Power BI

| View | Equivale a (Etapa 3) | Grão | Chave | Linhas |
|---|---|---|---|---:|
| dim_destino | dDestino (+ região de uf, cidade_uf, destino) | destino | destino_sk | 250 |
| dim_hospedagem | dHospedagem | hospedagem | hospedagem_sk | 440 |
| dim_evento | dEvento (porte vazio → "Não informado") | evento | evento_sk | 55 |
| dim_tempo | dCalendario (+ tipo_dia) | dia | data | 731 |
| fato_ocupacao | fOcupacao (+ taxa_ocupacao, situacao_evento, porte_evento_dia) | hospedagem × dia | FKs: data, destino_sk, hospedagem_sk | 64.162 |
| fato_evento | fEventos | evento × dia | FKs: data, destino_sk, evento_sk | 546 |
| fato_avaliacao | fAvaliacoes | avaliação | FKs: data, destino_sk, hospedagem_sk | 10.205 |

## Correspondência de nomes Etapa 3 → banco → Power BI

| Etapa 3 (Power Pivot) | Banco (view.coluna) | Power BI (tabela[coluna]) |
|---|---|---|
| fOcupacao[quartos_disponiveis], [quartos_ocupados] | fato_ocupacao.quartos_disponiveis, .quartos_ocupados | fato_ocupacao[...] |
| fOcupacao[total_hospedes_checkin] | fato_ocupacao.hospedes_checkin | fato_ocupacao[hospedes_checkin] |
| fOcupacao[Taxa_Ocupacao] | fato_ocupacao.taxa_ocupacao | fato_ocupacao[taxa_ocupacao] (só conferência; KPIs usam a medida) |
| fEventos[publico_real_confirmado] | fato_evento.publico | fato_evento[publico] |
| fAvaliacoes[nota_geral] | fato_avaliacao.nota | fato_avaliacao[nota] |
| dHospedagem[nome_estabelecimento] | dim_hospedagem.hospedagem | dim_hospedagem[hospedagem] |
| dEvento[nome_evento], [porte_evento] | dim_evento.evento, .porte | dim_evento[evento], [porte] |
| dDestino[estado], [regiao_geografica] | dim_destino.uf, .regiao | dim_destino[uf], [regiao] |
| dCalendario[nome_dia_semana], [flag_fim_de_semana], [flag_feriado], [estacao_ano] | dim_tempo.nome_dia, .fim_de_semana, .feriado, .estacao | dim_tempo[...] |
| medida [Ocupados c/ Evento] (TREATAS) | fato_ocupacao.situacao_evento | fato_ocupacao[situacao_evento] + medida de conferência com TREATAS |
