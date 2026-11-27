-- =============================================================
-- turismo_conferencia.sql -- o banco reproduz a Etapa 2 e a Etapa 3?
-- Projeto Evolutivo de Dados -- Equipe 19 -- Turismo e Eventos
-- Cada linha da K1 mostra: indicador | staging (CSV) | banco | diferença
-- Regra de ouro: a coluna "diferenca" tem de ser 0 em todas as linhas.
-- Pré-requisito: carga e views gravadas, staging ainda preenchida
-- (ela é a referência do batimento). Execute uma consulta por vez.
-- =============================================================

-- K1) Batimento de linhas e de valores: staging x tabelas finais
SELECT 'Linhas de ocupação' AS indicador,
       (SELECT COUNT(*) FROM stg_ocupacao) AS staging,
       (SELECT COUNT(*) FROM ocupacao)     AS banco,
       (SELECT COUNT(*) FROM ocupacao) - (SELECT COUNT(*) FROM stg_ocupacao) AS diferenca
UNION ALL
SELECT 'Linhas de eventos (realizações)',
       (SELECT COUNT(*) FROM stg_eventos),
       (SELECT COUNT(*) FROM realizacao_evento),
       (SELECT COUNT(*) FROM realizacao_evento) - (SELECT COUNT(*) FROM stg_eventos)
UNION ALL
SELECT 'Linhas de avaliações',
       (SELECT COUNT(*) FROM stg_avaliacoes),
       (SELECT COUNT(*) FROM avaliacao),
       (SELECT COUNT(*) FROM avaliacao) - (SELECT COUNT(*) FROM stg_avaliacoes)
UNION ALL
SELECT 'Quartos disponíveis (soma)',
       (SELECT SUM(CAST(quartos_disponiveis AS INT)) FROM stg_ocupacao),
       (SELECT SUM(quartos_disponiveis) FROM fato_ocupacao),
       (SELECT SUM(quartos_disponiveis) FROM fato_ocupacao)
     - (SELECT SUM(CAST(quartos_disponiveis AS INT)) FROM stg_ocupacao)
UNION ALL
SELECT 'Quartos ocupados (soma)',
       (SELECT SUM(CAST(quartos_ocupados AS INT)) FROM stg_ocupacao),
       (SELECT SUM(quartos_ocupados) FROM fato_ocupacao),
       (SELECT SUM(quartos_ocupados) FROM fato_ocupacao)
     - (SELECT SUM(CAST(quartos_ocupados AS INT)) FROM stg_ocupacao)
UNION ALL
SELECT 'Hóspedes em check-in (soma)',
       (SELECT SUM(CAST(NULLIF(total_hospedes_checkin, '') AS INT)) FROM stg_ocupacao),
       (SELECT SUM(hospedes_checkin) FROM fato_ocupacao),
       (SELECT SUM(hospedes_checkin) FROM fato_ocupacao)
     - (SELECT SUM(CAST(NULLIF(total_hospedes_checkin, '') AS INT)) FROM stg_ocupacao)
UNION ALL
SELECT 'Público de eventos (soma)',
       (SELECT SUM(CAST(publico_real_confirmado AS INT)) FROM stg_eventos),
       (SELECT SUM(publico) FROM fato_evento),
       (SELECT SUM(publico) FROM fato_evento)
     - (SELECT SUM(CAST(publico_real_confirmado AS INT)) FROM stg_eventos)
UNION ALL
SELECT 'Soma das notas',
       (SELECT ROUND(SUM(CAST(REPLACE(nota_geral, ',', '.') AS DECIMAL(4,2))), 2) FROM stg_avaliacoes),
       (SELECT ROUND(SUM(nota), 2) FROM fato_avaliacao),
       ROUND((SELECT SUM(nota) FROM fato_avaliacao)
           - (SELECT SUM(CAST(REPLACE(nota_geral, ',', '.') AS DECIMAL(4,2))) FROM stg_avaliacoes), 2)
UNION ALL
SELECT 'Hospedagens', (SELECT COUNT(*) FROM stg_hospedagem), (SELECT COUNT(*) FROM hospedagem),
       (SELECT COUNT(*) FROM hospedagem) - (SELECT COUNT(*) FROM stg_hospedagem)
UNION ALL
SELECT 'Eventos (cadastro)', (SELECT COUNT(*) FROM stg_evento), (SELECT COUNT(*) FROM evento),
       (SELECT COUNT(*) FROM evento) - (SELECT COUNT(*) FROM stg_evento)
UNION ALL
SELECT 'Destinos', (SELECT COUNT(*) FROM stg_destino), (SELECT COUNT(*) FROM destino),
       (SELECT COUNT(*) FROM destino) - (SELECT COUNT(*) FROM stg_destino)
UNION ALL
SELECT 'UFs distintas', (SELECT COUNT(DISTINCT TRIM(estado)) FROM stg_destino), (SELECT COUNT(*) FROM uf),
       (SELECT COUNT(*) FROM uf) - (SELECT COUNT(DISTINCT TRIM(estado)) FROM stg_destino)
UNION ALL
SELECT 'Dias no calendário', (SELECT COUNT(*) FROM stg_calendario), (SELECT COUNT(*) FROM calendario),
       (SELECT COUNT(*) FROM calendario) - (SELECT COUNT(*) FROM stg_calendario)
UNION ALL
SELECT 'Feriados', (SELECT COUNT(*) FROM stg_calendario WHERE UPPER(flag_feriado) = 'TRUE'),
       (SELECT COUNT(*) FROM calendario WHERE feriado = 'Sim'),
       (SELECT COUNT(*) FROM calendario WHERE feriado = 'Sim')
     - (SELECT COUNT(*) FROM stg_calendario WHERE UPPER(flag_feriado) = 'TRUE')
UNION ALL
SELECT 'Dias de fim de semana', (SELECT COUNT(*) FROM stg_calendario WHERE UPPER(flag_fim_de_semana) = 'TRUE'),
       (SELECT COUNT(*) FROM calendario WHERE fim_de_semana = 'Sim'),
       (SELECT COUNT(*) FROM calendario WHERE fim_de_semana = 'Sim')
     - (SELECT COUNT(*) FROM stg_calendario WHERE UPPER(flag_fim_de_semana) = 'TRUE');

-- K2) Integridade referencial: não deve devolver NENHUMA linha
PRAGMA foreign_key_check;

-- K3) Órfãs e inconsistências, uma a uma: todas devem ser 0
SELECT 'Ocupação sem destino' AS teste, COUNT(*) AS ocorrencias
FROM ocupacao o LEFT JOIN destino d ON d.destino_sk = o.destino_sk
WHERE d.destino_sk IS NULL
UNION ALL
SELECT 'Ocupação sem hospedagem', COUNT(*)
FROM ocupacao o LEFT JOIN hospedagem h ON h.hospedagem_sk = o.hospedagem_sk
WHERE h.hospedagem_sk IS NULL
UNION ALL
SELECT 'Ocupação fora do calendário', COUNT(*)
FROM ocupacao o LEFT JOIN calendario cal ON cal.data = o.data
WHERE cal.data IS NULL
UNION ALL
SELECT 'Realização sem evento', COUNT(*)
FROM realizacao_evento r LEFT JOIN evento e ON e.evento_sk = r.evento_sk
WHERE e.evento_sk IS NULL
UNION ALL
SELECT 'Realização sem destino', COUNT(*)
FROM realizacao_evento r LEFT JOIN destino d ON d.destino_sk = r.destino_sk
WHERE d.destino_sk IS NULL
UNION ALL
SELECT 'Realização fora do calendário', COUNT(*)
FROM realizacao_evento r LEFT JOIN calendario cal ON cal.data = r.data
WHERE cal.data IS NULL
UNION ALL
SELECT 'Avaliação sem hospedagem', COUNT(*)
FROM avaliacao a LEFT JOIN hospedagem h ON h.hospedagem_sk = a.hospedagem_sk
WHERE h.hospedagem_sk IS NULL
UNION ALL
SELECT 'Avaliação sem destino', COUNT(*)
FROM avaliacao a LEFT JOIN destino d ON d.destino_sk = a.destino_sk
WHERE d.destino_sk IS NULL
UNION ALL
SELECT 'Avaliação fora do calendário', COUNT(*)
FROM avaliacao a LEFT JOIN calendario cal ON cal.data = a.data
WHERE cal.data IS NULL
UNION ALL
SELECT 'Destino sem UF', COUNT(*)
FROM destino d LEFT JOIN uf u ON u.sigla = d.uf
WHERE u.sigla IS NULL
UNION ALL
-- teste que a FK não cobre: o calendário gerado por SQL tem de bater com o da Etapa 2
SELECT 'Calendário diferente da Etapa 2', COUNT(*)
FROM calendario cal
LEFT JOIN stg_calendario s ON s.data = cal.data
WHERE s.data IS NULL
   OR cal.dia_semana    <> CAST(s.dia_semana AS INT)
   OR cal.nome_dia      <> TRIM(s.nome_dia_semana)
   OR cal.nome_mes      <> TRIM(s.nome_mes)
   OR cal.fim_de_semana <> CASE WHEN UPPER(s.flag_fim_de_semana) = 'TRUE' THEN 'Sim' ELSE 'Não' END
UNION ALL
-- a taxa recalculada na view é a mesma da Etapa 2 (diferença de arredondamento
-- de até 0,0001: o Power Query arredonda 0,68125 para 0,6812, o SQLite para 0,6813)
SELECT 'Taxa do registro diferente da Etapa 2', COUNT(*)
FROM fato_ocupacao f
JOIN stg_ocupacao s ON CAST(s.id AS INT) = f.id
WHERE ABS(f.taxa_ocupacao - CAST(s.Taxa_Ocupacao AS REAL)) > 0.00011;

-- K4) Batimento com a Etapa 3 (aba Validacao do Power Pivot e medidas):
--     totais por ano e da base inteira, lidos das VIEWS que o Power BI importa
SELECT t.ano                                                       AS recorte,
       COUNT(*)                                                    AS registros_ocupacao,
       SUM(f.quartos_disponiveis)                                  AS quartos_disponiveis,
       SUM(f.quartos_ocupados)                                     AS quartos_ocupados,
       ROUND(100.0 * SUM(f.quartos_ocupados) / SUM(f.quartos_disponiveis), 2) AS taxa_ocupacao_pct,
       SUM(f.hospedes_checkin)                                     AS hospedes_checkin,
       (SELECT SUM(e.publico) FROM fato_evento e
         JOIN dim_tempo te ON te.data = e.data WHERE te.ano = t.ano) AS publico_eventos,
       (SELECT COUNT(*) FROM fato_avaliacao a
         JOIN dim_tempo ta ON ta.data = a.data WHERE ta.ano = t.ano) AS avaliacoes
FROM fato_ocupacao f
JOIN dim_tempo t ON t.data = f.data
GROUP BY t.ano
UNION ALL
SELECT 'BASE INTEIRA',
       COUNT(*), SUM(quartos_disponiveis), SUM(quartos_ocupados),
       ROUND(100.0 * SUM(quartos_ocupados) / SUM(quartos_disponiveis), 2),
       SUM(hospedes_checkin),
       (SELECT SUM(publico) FROM fato_evento),
       (SELECT COUNT(*) FROM fato_avaliacao)
FROM fato_ocupacao;

-- K4b) 2025 mês a mês: compare com as tabelas dinâmicas da aba Validacao
--      (Taxa de hospedagem por ano / Eventos, filtro Anos = 2025)
SELECT t.mes,
       t.nome_mes,
       SUM(f.quartos_disponiveis)                                  AS quartos_disponiveis,
       SUM(f.quartos_ocupados)                                     AS quartos_ocupados,
       (SELECT SUM(e.publico) FROM fato_evento e
         JOIN dim_tempo te ON te.data = e.data
         WHERE te.ano = 2025 AND te.mes = t.mes)                   AS publico_eventos
FROM fato_ocupacao f
JOIN dim_tempo t ON t.data = f.data
WHERE t.ano = 2025
GROUP BY t.mes, t.nome_mes
ORDER BY t.mes;

-- K5) KPIs da base: devem ser iguais às medidas da Etapa 3
SELECT ROUND(100.0 * SUM(quartos_ocupados) / SUM(quartos_disponiveis), 2)    AS taxa_ocupacao_pct,
       ROUND(1.0 * SUM(hospedes_checkin)
             / SUM(CASE WHEN hospedes_checkin IS NOT NULL THEN quartos_ocupados END), 3)
                                                                               AS checkins_por_quarto,
       (SELECT ROUND(AVG(nota), 2) FROM fato_avaliacao WHERE nota > 0)          AS nota_media_valida,
       ROUND(100.0 * SUM(CASE WHEN situacao_evento = 'Com evento' THEN quartos_ocupados END)
                   / SUM(CASE WHEN situacao_evento = 'Com evento' THEN quartos_disponiveis END), 1)
                                                                               AS taxa_com_evento_pct,
       ROUND(100.0 * SUM(CASE WHEN situacao_evento = 'Sem evento' THEN quartos_ocupados END)
                   / SUM(CASE WHEN situacao_evento = 'Sem evento' THEN quartos_disponiveis END), 1)
                                                                               AS taxa_sem_evento_pct,
       ROUND(100.0 * SUM(CASE WHEN situacao_evento = 'Com evento' THEN quartos_ocupados END)
                   / SUM(CASE WHEN situacao_evento = 'Com evento' THEN quartos_disponiveis END)
           - 100.0 * SUM(CASE WHEN situacao_evento = 'Sem evento' THEN quartos_ocupados END)
                   / SUM(CASE WHEN situacao_evento = 'Sem evento' THEN quartos_disponiveis END), 1)
                                                                               AS ganho_evento_pp,
       (SELECT ROUND(1.0 * SUM(publico) / COUNT(*), 0) FROM fato_evento)       AS publico_medio_realizacao
FROM fato_ocupacao;
