-- =============================================================
-- turismo_views.sql -- camada analítica em estrela (Etapa Banco de Dados & SQL)
-- Projeto Evolutivo de Dados -- Equipe 19 -- Turismo e Eventos
-- Estas VIEWS são o que o Power BI importa (04-powerbi-dashboard).
-- Elas reproduzem, em SQL, o modelo estrela do Power Pivot (Etapa 3):
--   dim_destino    (= dDestino, com a região trazida de uf)
--   dim_hospedagem (= dHospedagem)   dim_evento (= dEvento)
--   dim_tempo      (= dCalendario)
--   fato_ocupacao  (= fOcupacao)     fato_evento (= fEventos)
--   fato_avaliacao (= fAvaliacoes)
-- Regras "por linha" ficam aqui, num só lugar: taxa do registro,
-- tipo do dia, situação de evento no destino e porte do evento do dia.
-- =============================================================

DROP VIEW IF EXISTS fato_avaliacao;
DROP VIEW IF EXISTS fato_evento;
DROP VIEW IF EXISTS fato_ocupacao;
DROP VIEW IF EXISTS dim_tempo;
DROP VIEW IF EXISTS dim_evento;
DROP VIEW IF EXISTS dim_hospedagem;
DROP VIEW IF EXISTS dim_destino;

-- Grão: um destino (bairro de uma cidade)
CREATE VIEW dim_destino AS
SELECT d.destino_sk,
       d.bairro,
       d.cidade,
       d.uf,
       d.cidade || '/' || d.uf                                   AS cidade_uf,
       d.cidade || '/' || d.uf || ' - '
           || COALESCE(d.bairro, '(sem bairro)')                 AS destino,
       u.regiao,
       d.latitude,
       d.longitude
FROM destino d
JOIN uf u ON u.sigla = d.uf;

-- Grão: uma hospedagem
CREATE VIEW dim_hospedagem AS
SELECT hospedagem_sk,
       nome              AS hospedagem,
       tipo_acomodacao,
       capacidade_uhs,
       capacidade_leitos
FROM hospedagem;

-- Grão: um evento do cadastro
CREATE VIEW dim_evento AS
SELECT evento_sk,
       nome                                  AS evento,
       COALESCE(porte, 'Não informado')      AS porte,
       CASE porte WHEN 'Pequeno' THEN 1 WHEN 'Médio' THEN 2
                  WHEN 'Grande'  THEN 3 WHEN 'Mega'  THEN 4
                  ELSE 5 END                 AS ordem_porte
FROM evento;

-- Grão: um dia (01/01/2024 a 31/12/2025)
CREATE VIEW dim_tempo AS
SELECT data, ano, trimestre, mes, nome_mes, ano_mes, mes_inicio, dia,
       dia_semana, nome_dia, fim_de_semana, feriado, estacao,
       CASE WHEN feriado = 'Sim'       THEN 'Feriado'
            WHEN fim_de_semana = 'Sim' THEN 'Fim de semana'
            ELSE 'Dia útil' END                                  AS tipo_dia
FROM calendario;

-- Grão: uma hospedagem em um dia (igual a fOcupacao)
-- situacao_evento: houve pelo menos um evento NO MESMO destino e NO MESMO dia
-- (mesma regra da medida [Ocupados c/ Evento] da Etapa 3, feita com TREATAS).
-- porte_evento_dia: o maior porte entre os eventos daquele destino naquele dia.
CREATE VIEW fato_ocupacao AS
WITH agenda AS (
    SELECT r.destino_sk,
           r.data,
           MAX(CASE e.porte WHEN 'Pequeno' THEN 1 WHEN 'Médio' THEN 2
                            WHEN 'Grande'  THEN 3 WHEN 'Mega'  THEN 4
                            ELSE 0 END)                          AS nivel
    FROM realizacao_evento r
    JOIN evento e ON e.evento_sk = r.evento_sk
    GROUP BY r.destino_sk, r.data
)
SELECT o.id,
       o.data,
       o.destino_sk,
       o.hospedagem_sk,
       o.quartos_disponiveis,
       o.quartos_ocupados,
       o.hospedes_checkin,
       ROUND(1.0 * o.quartos_ocupados / o.quartos_disponiveis, 4)   AS taxa_ocupacao,
       CASE WHEN a.nivel IS NULL THEN 'Sem evento'
            ELSE 'Com evento' END                                   AS situacao_evento,
       CASE a.nivel WHEN 4 THEN 'Mega'    WHEN 3 THEN 'Grande'
                    WHEN 2 THEN 'Médio'   WHEN 1 THEN 'Pequeno'
                    WHEN 0 THEN 'Não informado'
                    ELSE 'Sem evento' END                           AS porte_evento_dia,
       CASE a.nivel WHEN 4 THEN 4 WHEN 3 THEN 3 WHEN 2 THEN 2
                    WHEN 1 THEN 1 WHEN 0 THEN 5
                    ELSE 0 END                                      AS ordem_porte_dia
FROM ocupacao o
LEFT JOIN agenda a ON a.destino_sk = o.destino_sk
                  AND a.data       = o.data;

-- Grão: um evento em um dia (igual a fEventos)
CREATE VIEW fato_evento AS
SELECT id, data, destino_sk, evento_sk, publico
FROM realizacao_evento;

-- Grão: uma avaliação (igual a fAvaliacoes)
CREATE VIEW fato_avaliacao AS
SELECT id, data, destino_sk, hospedagem_sk, nota
FROM avaliacao;
