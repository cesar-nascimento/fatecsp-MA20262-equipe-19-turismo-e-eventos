-- =============================================================
-- turismo_consultas.sql -- consultas de análise (Etapa Banco de Dados & SQL)
-- Projeto Evolutivo de Dados -- Equipe 19 -- Turismo e Eventos
-- Pergunta central: como a sazonalidade, os eventos e as avaliações
-- influenciam o turismo e a ocupação dos destinos?
--
-- Regra única da taxa de ocupação (a mesma da medida DAX da Etapa 3):
--   taxa = SUM(quartos_ocupados) / SUM(quartos_disponiveis)
--   nunca a média simples das taxas diárias.
-- Execute UMA consulta por vez no DB4S (selecione e Ctrl+Enter).
-- Escritas como no MySQL: toda coluna não agregada está no GROUP BY.
-- =============================================================

-- C1) Ranking dos 10 destinos (cidade/UF) com mais quartos ocupados
--     ("Onde o turismo mais se hospeda?" - equivale ao ranking de produtos)
SELECT d.cidade || '/' || d.uf                                     AS cidade_uf,
       u.regiao,
       COUNT(DISTINCT o.hospedagem_sk)                             AS hospedagens,
       SUM(o.quartos_ocupados)                                     AS quartos_ocupados,
       SUM(o.quartos_disponiveis)                                  AS quartos_disponiveis,
       ROUND(100.0 * SUM(o.quartos_ocupados)
                   / SUM(o.quartos_disponiveis), 1)                AS taxa_ocupacao_pct
FROM ocupacao o
JOIN destino d ON d.destino_sk = o.destino_sk
JOIN uf      u ON u.sigla      = d.uf
GROUP BY d.cidade, d.uf, u.regiao
ORDER BY quartos_ocupados DESC, cidade_uf
LIMIT 10;

-- C2) Sazonalidade: taxa por região e mês versus a taxa histórica da região
--     (2024-2025). indice_vs_historico = 100 significa "mês normal";
--     abaixo de 100, o mês ficou abaixo do padrão da própria região.
--     A referência (hist) já está no grão região: entra no GROUP BY,
--     nunca somada depois da junção (cuidado de "nunca relacionar duas fatos").
WITH hist AS (
    SELECT u.regiao,
           1.0 * SUM(o.quartos_ocupados) / SUM(o.quartos_disponiveis)  AS taxa_hist
    FROM ocupacao o
    JOIN destino d ON d.destino_sk = o.destino_sk
    JOIN uf      u ON u.sigla      = d.uf
    GROUP BY u.regiao
)
SELECT u.regiao,
       cal.ano_mes,
       SUM(o.quartos_ocupados)                                     AS quartos_ocupados,
       SUM(o.quartos_disponiveis)                                  AS quartos_disponiveis,
       ROUND(100.0 * SUM(o.quartos_ocupados)
                   / SUM(o.quartos_disponiveis), 1)                AS taxa_pct,
       ROUND(100.0 * h.taxa_hist, 1)                               AS taxa_historica_pct,
       ROUND(100.0 * SUM(o.quartos_ocupados)
                   / SUM(o.quartos_disponiveis) / h.taxa_hist, 1)  AS indice_vs_historico
FROM ocupacao o
JOIN destino    d   ON d.destino_sk = o.destino_sk
JOIN uf         u   ON u.sigla      = d.uf
JOIN calendario cal ON cal.data     = o.data
JOIN hist       h   ON h.regiao     = u.regiao
GROUP BY u.regiao, cal.ano_mes, h.taxa_hist
ORDER BY u.regiao, cal.ano_mes;

-- C3) Check-ins por quarto ocupado e taxa, por tipo de acomodação e tipo de dia
--     (razão por segmento - equivale ao ticket médio por filial e canal).
--     total_hospedes_checkin (Etapa 2) conta os check-ins do dia, não quem
--     está hospedado: a razão mede a rotatividade (abaixo de 1 = estadias de
--     mais de um dia). O denominador usa só os registros com check-in
--     informado (50 registros vieram vazios e foram aceitos na Etapa 2).
SELECT h.tipo_acomodacao,
       CASE WHEN cal.feriado = 'Sim'       THEN 'Feriado'
            WHEN cal.fim_de_semana = 'Sim' THEN 'Fim de semana'
            ELSE 'Dia útil' END                                    AS tipo_dia,
       COUNT(*)                                                    AS registros,
       SUM(o.quartos_ocupados)                                     AS quartos_ocupados,
       SUM(o.hospedes_checkin)                                     AS checkins,
       ROUND(1.0 * SUM(o.hospedes_checkin)
             / SUM(CASE WHEN o.hospedes_checkin IS NOT NULL
                        THEN o.quartos_ocupados END), 3)           AS checkins_por_quarto,
       ROUND(100.0 * SUM(o.quartos_ocupados)
                   / SUM(o.quartos_disponiveis), 1)                AS taxa_ocupacao_pct
FROM ocupacao o
JOIN hospedagem h   ON h.hospedagem_sk = o.hospedagem_sk
JOIN calendario cal ON cal.data        = o.data
GROUP BY h.tipo_acomodacao,
         CASE WHEN cal.feriado = 'Sim'       THEN 'Feriado'
              WHEN cal.fim_de_semana = 'Sim' THEN 'Fim de semana'
              ELSE 'Dia útil' END
ORDER BY h.tipo_acomodacao, tipo_dia;

-- C4) Eventos x ocupação: taxa nos registros SEM evento e COM evento no
--     mesmo destino e dia, separada pelo maior porte de evento do dia
--     (cruzamento com o fator da pergunta central - equivale a bebidas frias
--     por faixa de temperatura). Mesma regra da view fato_ocupacao.
WITH agenda AS (
    SELECT r.destino_sk,
           r.data,
           MAX(CASE e.porte WHEN 'Pequeno' THEN 1 WHEN 'Médio' THEN 2
                            WHEN 'Grande'  THEN 3 WHEN 'Mega'  THEN 4
                            ELSE 0 END)                            AS nivel
    FROM realizacao_evento r
    JOIN evento e ON e.evento_sk = r.evento_sk
    GROUP BY r.destino_sk, r.data
)
SELECT CASE a.nivel WHEN 4 THEN '4-Mega'    WHEN 3 THEN '3-Grande'
                    WHEN 2 THEN '2-Médio'   WHEN 1 THEN '1-Pequeno'
                    WHEN 0 THEN '5-Não informado'
                    ELSE '0-Sem evento' END                        AS porte_evento_dia,
       COUNT(*)                                                    AS registros,
       COUNT(DISTINCT o.destino_sk || '|' || o.data)               AS dias_destino,
       SUM(o.quartos_ocupados)                                     AS quartos_ocupados,
       SUM(o.quartos_disponiveis)                                  AS quartos_disponiveis,
       ROUND(100.0 * SUM(o.quartos_ocupados)
                   / SUM(o.quartos_disponiveis), 1)                AS taxa_ocupacao_pct
FROM ocupacao o
LEFT JOIN agenda a ON a.destino_sk = o.destino_sk
                  AND a.data       = o.data
GROUP BY porte_evento_dia
ORDER BY porte_evento_dia;

-- C5) Cidades e meses abaixo de 90% da taxa histórica da própria cidade
--     (inclui meses sem nenhum registro, que seriam os piores).
--     Parte da grade cidade x mês (como a C5 do modelo parte das metas):
--     com JOIN comum, um mês sem registro sumiria e nunca seria apontado.
--     Mesma regra do vermelho da macro VBA (01-vba): taxa < 0,9 x histórica.
WITH cidades AS (
    SELECT DISTINCT cidade, uf FROM destino
),
meses AS (
    SELECT DISTINCT ano_mes FROM calendario
),
hist AS (
    SELECT d.cidade, d.uf,
           1.0 * SUM(o.quartos_ocupados) / SUM(o.quartos_disponiveis)  AS taxa_hist
    FROM ocupacao o
    JOIN destino d ON d.destino_sk = o.destino_sk
    GROUP BY d.cidade, d.uf
)
SELECT c.cidade || '/' || c.uf                                     AS cidade_uf,
       m.ano_mes,
       ROUND(100.0 * h.taxa_hist, 1)                               AS taxa_historica_pct,
       COALESCE(SUM(o.quartos_disponiveis), 0)                     AS quartos_disponiveis,
       ROUND(100.0 * SUM(o.quartos_ocupados)
                   / SUM(o.quartos_disponiveis), 1)                AS taxa_mes_pct,
       ROUND(100.0 * SUM(o.quartos_ocupados)
                   / SUM(o.quartos_disponiveis) / h.taxa_hist, 1)  AS indice_vs_historico
FROM cidades c
CROSS JOIN meses m
LEFT JOIN hist       h   ON h.cidade      = c.cidade AND h.uf = c.uf
LEFT JOIN destino    d   ON d.cidade      = c.cidade AND d.uf = c.uf
LEFT JOIN calendario cal ON cal.ano_mes   = m.ano_mes
LEFT JOIN ocupacao   o   ON o.destino_sk  = d.destino_sk
                        AND o.data        = cal.data
GROUP BY c.cidade, c.uf, m.ano_mes, h.taxa_hist
HAVING SUM(o.quartos_disponiveis) IS NULL
    OR SUM(o.quartos_ocupados) < 0.9 * h.taxa_hist * SUM(o.quartos_disponiveis)
ORDER BY indice_vs_historico, cidade_uf, m.ano_mes;

-- C6) Avaliações x ocupação: taxa de ocupação por faixa da nota média
--     válida da hospedagem. Notas 0,00 (20 registros) não entram na média:
--     são avaliações sem nota válida, mantidas na base (regra da medida
--     [Nota Média Válida] da Etapa 3).
WITH nota AS (
    SELECT hospedagem_sk, AVG(nota) AS nota_media
    FROM avaliacao
    WHERE nota > 0
    GROUP BY hospedagem_sk
),
ocup AS (
    SELECT hospedagem_sk,
           SUM(quartos_ocupados)    AS ocupados,
           SUM(quartos_disponiveis) AS disponiveis
    FROM ocupacao
    GROUP BY hospedagem_sk
)
SELECT CASE WHEN n.nota_media >= 4.5 THEN '1-Excelente (4,5 a 5,0)'
            WHEN n.nota_media >= 4.0 THEN '2-Boa (4,0 a 4,49)'
            WHEN n.nota_media >= 3.5 THEN '3-Regular (3,5 a 3,99)'
            ELSE '4-Baixa (< 3,5)' END                             AS faixa_nota,
       COUNT(*)                                                    AS hospedagens,
       ROUND(AVG(n.nota_media), 2)                                 AS nota_media,
       ROUND(100.0 * SUM(o.ocupados) / SUM(o.disponiveis), 1)      AS taxa_ocupacao_pct
FROM nota n
JOIN ocup o ON o.hospedagem_sk = n.hospedagem_sk
GROUP BY faixa_nota
ORDER BY faixa_nota;
