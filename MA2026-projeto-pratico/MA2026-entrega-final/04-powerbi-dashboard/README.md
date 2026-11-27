# Dashboard no Power BI — Turismo e Eventos (Equipe 19)

## Objetivo

Painel de três páginas que responde à pergunta central do projeto, seguindo o **Guia Prático – Etapa V: Dashboard
no Power BI** transposto para o tema da equipe (Apêndice F do guia):

> **Como a sazonalidade, os eventos e as avaliações influenciam o turismo e a ocupação dos destinos?**

| Página | Pergunta da página | Visuais (máx. 6 de dados) |
|---|---|---|
| 1 – Visão Executiva | Como está a ocupação, quando os destinos enchem e onde? (**sazonalidade**) | V1 cartão (Taxa, Quartos Ocupados, Check-ins, Nota, Público); V2 linha taxa por mês, 2024 × 2025; V3 barras taxa por região; V4 dispersão lat/long por cidade; V5 mapa de calor região × mês do Índice vs Histórico. Segmentações: Ano, Estação |
| 2 – Hospedagens & Avaliações | Quais destinos e hospedagens mais ocupam, e a nota acompanha? (**avaliações**) | V1 Top 10 destinos; V2 matriz tipo × região; V3 treemap por tipo; V4 dispersão nota × taxa por hospedagem; V5 cartão. Segmentações: Ano, Acomodação |
| 3 – Eventos & Ocupação | Os eventos aumentam a ocupação do destino? (**eventos**) | V1 colunas taxa por porte do evento do dia; V2 dispersão público × taxa por evento; V3 combinado público (colunas) × taxa (linha) por mês; V4 matriz por porte (= C4); V5 cartão. Segmentações: Ano, Região |
| Detalhe do Destino | Por que este destino está assim? | detalhamento por `dim_destino[cidade_uf]`, com botão Voltar: KPIs, tipo de hospedagem, tipo de dia, mês × histórico |
| Dica Destino (oculta) | — | dica de ferramenta por `cidade_uf`: Taxa, Índice vs Histórico, Quartos Ocupados, Nota |
| Conferência (oculta) | Os números estão certos? | 17 medidas Conf + tabela por ano (= K4 do banco) |

## Fonte e conexão

- Banco: `../02-bancodedados-sql/turismo.db` (SQLite), via ODBC.
- Driver: SQLite3 ODBC Driver 64 bits; DSN de usuário **`turismo`**; parâmetro `pConexaoODBC = "dsn=turismo"`.
- Importado: views `dim_destino`, `dim_hospedagem`, `dim_evento`, `dim_tempo`, `fato_ocupacao`, `fato_evento`, `fato_avaliacao`.
- Modo: Importar. Nenhum dado digitado no Power BI. Tipos convertidos com localidade en-US em todas as consultas.

## Modelo

7 tabelas + `_Medidas`, 9 relacionamentos N:1 de direção única (cada fato → `dim_destino`, `dim_tempo` e
`dim_hospedagem`/`dim_evento`), nenhuma ligação entre fatos, `dim_tempo` marcada como tabela de datas e data/hora
automática desligada (sem LocalDateTable). Diagrama: `evidencias/diagrama_modelo_pbi.png` (exibição Modelo) e
`docs/diagrama_modelo.png`; detalhes em `docs/modelo_powerbi.md`.

## Arquivos

| Arquivo | Conteúdo |
|---|---|
| `Turismo_Dashboard.pbix` | Painel final: consultas, modelo, 54 medidas, tema e as 6 páginas |
| `Turismo_Dashboard.pdf` | Exportação das páginas do painel (texto copiável) |
| `Turismo_Dashboard.pbip` + pastas `.SemanticModel` e `.Report` | O mesmo painel em formato de projeto (texto, versionável no Git) |
| `m/*.pq` | Código M de cada consulta (`_TODAS_AS_CONSULTAS.txt` reúne tudo); `m/alternativa_sem_odbc/` = Seção 3.6 do guia |
| `dax/medidas_finais.dax` | Todas as medidas |
| `dax/validacao.dax` | Consultas DAX que reproduzem K4, K4b, K5 e C1–C6 do banco |
| `tema/tema_turismo.json` | Tema de cores e fontes |
| `docs/` | `modelo_powerbi.md`, `diagrama_modelo.png`, `gabarito.md` (valor esperado de cada visual) |
| `evidencias/` | Capturas das páginas, conferência, modelo, teste de linhagem e `validacao_resultados.md` |

## Medidas (pastas de exibição e formatos)

| Pasta | Medidas | Formato |
|---|---|---|
| 01 Ocupação | Quartos Disponíveis, Quartos Ocupados, **Taxa de Ocupação %**, Hóspedes em Check-in, Check-ins por Quarto, Registros de Ocupação, Hospedagens Ativas | inteiros `#,0`; taxa `0,0%`; razão `0,000` |
| 02 Avaliações | Qtd Avaliações, Nota Média, **Nota Média Válida**, Notas Zero | nota `0,00` |
| 03 Referência histórica | Taxa Histórica, **Índice vs Histórico**, Cor Índice, Pares Abaixo de 90% | `0,0%`; cor: texto |
| 04 Tempo | Taxa Ano Anterior, Var. vs Ano Anterior (p.p.), Ocupados Mês Anterior, Cresc. Ocupados MoM %, Ocupados Acumulado Ano | `0,0%`; p.p. `+0,0` |
| 05 Destinos e hospedagens | Participação % Ocupados, Ranking Destino, Ocupados Top 10, Cor Região, Latitude Média, Longitude Média | |
| 06 Eventos | Público Total, Realizações de Eventos, Eventos Distintos, Público Médio por Realização, **Taxa c/ Evento %**, **Taxa s/ Evento %**, **Ganho por Evento (p.p.)**, Taxa nos Dias do Evento | |
| 07 Rótulos | Título Executiva, Título Destino, Período Selecionado | texto |
| 99 Conferência | 17 medidas `Conf ...` (linhas, órfãs, PK duplicada, notas/taxas/coordenadas fora da faixa, diferença TREATAS × view) | inteiro |

Transposição do projeto modelo: Faturamento → **Quartos Ocupados / Taxa de Ocupação**; Ticket Médio →
**Check-ins por Quarto**; % Meta → **Índice vs Histórico** (a base não tem metas; a referência é a taxa histórica
2024–2025 do próprio recorte); % Bebidas Frias × faixa térmica → **Taxa com/sem evento × porte do evento**;
Ranking Produto → **Ranking Destino**.

## Batimento

Resultados de `dax/validacao.dax` executados na Exibição de Consulta DAX (detalhe em `evidencias/validacao_resultados.md`).

| Indicador | Etapa 3 | Banco (SQL) | Power BI | Diferença |
|---|---|---|---|---|
| Linhas de ocupação / eventos / avaliações | 64.162 / 546 / 10.205 | K1 64.162 / 546 / 10.205 | 64.162 / 546 / 10.205 | 0 |
| Taxa de Ocupação % | 59,09% | K5 59,09 | 59,09 | 0 |
| Quartos disponíveis / ocupados 2025 | 3.290.295 / 1.949.487 (Validacao) | K4 3.290.295 / 1.949.487 | 3.290.295 / 1.949.487 | 0 |
| Público 2025 | 32.648.666 (Validacao) | K4 32.648.666 | 32.648.666 | 0 |
| 2025 mês a mês (disp., ocup., público) | aba Validacao | K4b | V-K4b, 12 meses iguais | 0 |
| Taxa c/ evento / s/ evento | 82,9% / 59,0% | K5 82,9 / 59,0 | 82,9 / 59,0 | 0 |
| Nota Média Válida | 4,01 | K5 4,01 | 4,01 | 0 |
| Top 10 destinos | — | C1 (São Paulo/SP 130.473 … Aracati/CE 67.309) | V-C1, mesma ordem e valores | 0 |
| Taxa por porte do evento | — | C4 (Mega 97,3%) | V-C4 (Mega 97,3%) | 0 |
| Pares cidade × mês abaixo de 90% | — | C5 850 linhas | [Pares Abaixo de 90%] = 850 | 0 |
| Faixas de nota | — | C6 (Excelente 56,4%) | V-C6 (Excelente 56,4%) | 0 |
| Medidas Conf (exceto contagens) | — | — | todas 0 | 0 |

## Interatividade

- Segmentação de **Ano** sincronizada nas três páginas; Estação (P1), Acomodação (P2) e Região (P3).
- Navegador de páginas (Visão Executiva, Hospedagens & Avaliações, Eventos & Ocupação) e botão **Limpar filtros** no
  cabeçalho das três páginas.
- Interações da P1: barras por região (V3) filtram a linha (V2) e o mapa de calor (V5); o mapa de calor (V5) não
  filtra a linha (V2).
- Dica de ferramenta **Dica Destino** nos visuais por cidade (ex.: Top 10 da P2: São Paulo/SP → 64,1%, 130K, nota 4,12).
- Detalhamento: botão direito em um destino → Detalhamento → **Detalhe do Destino** (ex.: São Paulo/SP → 64,1% /
  130K / 0,799 / 4,12), com botão Voltar.
- Arquivo salvo com todas as segmentações em "tudo selecionado".

## Teste de linhagem (Seção 9.4 do guia)

Destino de teste `9999 | Centro | Cidade Teste | AC | Norte` incluído na tabela Localidades da Etapa 1 → Etapa 2
atualizada → CSVs reexportados → banco recriado → Power BI atualizado:

| Verificação | Original | Com o 9999 | Depois de desfazer |
|---|---|---|---|
| Destinos (dDestino / dim_destino) | 250 | 251 | 250 |
| Registros de ocupação | 64.162 | 64.177 (+15 antes rejeitados) | 64.162 |
| Realizações de eventos | 546 | 549 (+3) | 546 |
| Rejeitados na Etapa 2 | 440 | 422 | 440 |
| Quartos ocupados | 3.881.943 | 3.883.113 | 3.881.943 |
| K1 (staging × banco) / K2 / K3 | 0 / vazio / 0 | 0 / vazio / 0 | 0 / vazio / 0 |
| Página Conferência do painel | contagens + Conf 0 | 64.177 / 549 / 10.205; Conf 0 | 64.162 / 546 / 10.205; Conf 0 |

Captura do painel com o 9999: `evidencias/linhagem_painel_com_9999.png`. Depois de desfazer, os 7 CSVs voltaram a
ser idênticos byte a byte aos originais.

## Decisões registradas

- **Sem API / sem clima.** O professor retirou a obrigatoriedade das APIs. O fator externo do projeto modelo
  (temperatura) deu lugar ao fator da nossa pergunta central: **eventos** no mesmo destino e dia. A pasta
  `03-api-web` não é usada pelo painel.
- **Mapa.** V4 é a dispersão lat/long que o guia indica como alternativa offline (Seção 6.2), com medidas
  [Latitude Média]/[Longitude Média].
- **Top 10 por medida.** `[Ocupados Top 10]` devolve vazio fora do top 10 (empates na 10ª posição entram juntos,
  pois o ranking é DENSE). A C1 desempata pelo nome.
- **Índice vs Histórico sem filtro de período = 100%.** A referência é o próprio período; o índice ganha sentido
  com mês, estação ou ano no contexto (mapa de calor, segmentações).
- **Check-ins, não hóspedes presentes** (≈ 0,82 por quarto ocupado): a coluna da Etapa 2 conta check-ins do dia.
- **Notas 0,00** ficam fora da média ([Nota Média Válida]), como na Etapa 3; [Notas Zero] mostra quantas são (20).
- **[Conf Coordenadas Fora do Brasil]** só avalia destinos com latitude e longitude preenchidas; os destinos 11,
  73 e 231 têm uma das coordenadas vazia e ficam fora dessa conferência (e do V4).

## Pendências herdadas (o painel evidencia, não corrige)

Códigos 9999 de destino/hospedagem rejeitados na Etapa 2; notas acima de 5 e público aproximado rejeitados;
10 registros com check-ins muito acima dos quartos ocupados (pontos fora da curva em [Check-ins por Quarto]);
porte vazio nos eventos 10 e 38 ("Não informado"); coordenadas vazias em 9 destinos (fora do V4).

## Tabela de conferência da entrega

| Item | Resultado esperado | Como verificar | Valor neste painel | Status |
|---|---|---|---|---|
| 1 | Arquivo no lugar certo | Explorador | `04-powerbi-dashboard/Turismo_Dashboard.pbix` | Concluído |
| 2 | Fonte única: turismo.db | Transformar dados → parâmetro | `pConexaoODBC = dsn=turismo` | Concluído |
| 3 | Tipos com localidade en-US | Editor Avançado | todas as consultas | Concluído |
| 4 | 7 tabelas + _Medidas | painel Dados | sem LocalDateTable | Concluído |
| 5 | Contagens | atualização | 250 / 440 / 55 / 731 / 64.162 / 546 / 10.205 | Concluído |
| 6 | Relacionamentos R1–R9 | Gerenciar relações | 9 ativos, N:1, direção única | Concluído |
| 7 | Tabela de datas | ícone de calendário | `dim_tempo[data]` | Concluído |
| 8 | Medidas da especificação | `dax/medidas_finais.dax` | 54 medidas em 8 pastas | Concluído |
| 9 | Conferência zerada | página Conferência, V-CONF | 64.162 / 546 / 10.205; demais 0 | Concluído |
| 10 | Batimento com SQL | V-K4, V-K4b, V-K5, V-C1, V-C4, V-C5, V-C6 | todas as diferenças 0 | Concluído |
| 11 | Três páginas da pergunta central | navegar | Visão Executiva, Hospedagens & Avaliações, Eventos & Ocupação | Concluído |
| 12 | Interatividade | checklist 9.5 | segmentações, sincronia, navegação, interações | Concluído |
| 13 | Dica de ferramenta e detalhamento | mouse e botão direito | Dica Destino, Detalhe do Destino | Concluído |
| 14 | Linhagem funciona | Seção 9.4 | 64.177 com o 9999 e volta a 64.162 | Concluído |
| 15 | Exportação e documentação | pasta | `.pdf`, `docs/`, `evidencias/`, README.md | Concluído |
| 16 | Escopo respeitado | consultas e medidas | nada digitado, nenhuma regra de limpeza nova | Concluído |
