-- =============================================================
-- turismo_carga.sql -- carga dos dados tratados (Etapa Banco de Dados & SQL)
-- Projeto Evolutivo de Dados -- Equipe 19 -- Turismo e Eventos
-- Pré-requisito: turismo_ddl.sql executado e as 7 tabelas de staging
-- importadas dos CSVs da Etapa 2 (pasta csv/, ver README.md):
--   stg_ocupacao, stg_eventos, stg_avaliacoes,
--   stg_hospedagem, stg_evento, stg_destino, stg_calendario  (tudo TEXTO)
-- O script pode ser reexecutado: ele esvazia as tabelas antes.
-- Nenhum dado é digitado aqui: tudo vem da staging (INSERT ... SELECT).
--
-- Formato dos CSVs (o mesmo de 02-powerquery/dados_limpos):
--   vírgula separando colunas, PONTO decimal ("4.18", "-9.9747"),
--   datas aaaa-mm-dd, lógicos TRUE/FALSE.
--   Por isso a conversão de decimais NÃO remove o ponto (ele é o decimal);
--   só troca uma eventual vírgula decimal por ponto. As datas aceitam
--   aaaa-mm-dd e também dd/mm/aaaa (caso o CSV seja regravado pelo Excel pt-BR).
-- =============================================================

PRAGMA foreign_keys = ON;

-- 0) Limpeza para reexecução (ordem inversa das FKs)
DELETE FROM avaliacao;
DELETE FROM realizacao_evento;
DELETE FROM ocupacao;
DELETE FROM evento;
DELETE FROM hospedagem;
DELETE FROM destino;
DELETE FROM uf;
DELETE FROM calendario;

-- -------------------------------------------------------------
-- 1) calendario: um dia por linha, de 01/01/2024 a 31/12/2025, gerado
--    por SQL (garante dias contínuos). Feriado e estação não são regra
--    de calendário: vêm do cadastro tratado na Etapa 2 (stg_calendario).
--    Se faltar um dia na staging, feriado fica nulo e o NOT NULL recusa.
-- -------------------------------------------------------------
INSERT INTO calendario
    (data, ano, trimestre, mes, nome_mes, ano_mes, mes_inicio, dia,
     dia_semana, nome_dia, fim_de_semana, feriado, estacao)
WITH RECURSIVE dias(d) AS (
    SELECT DATE('2024-01-01')
    UNION ALL
    SELECT DATE(d, '+1 day') FROM dias WHERE d < '2025-12-31'
),
cad AS (
    SELECT CASE WHEN TRIM(data) LIKE '__/__/____'
                THEN SUBSTR(TRIM(data), 7, 4) || '-' || SUBSTR(TRIM(data), 4, 2)
                                              || '-' || SUBSTR(TRIM(data), 1, 2)
                ELSE SUBSTR(TRIM(data), 1, 10) END              AS data_iso,
           CASE WHEN UPPER(TRIM(flag_feriado)) IN ('TRUE', 'VERDADEIRO', '1', 'SIM')
                THEN 'Sim' ELSE 'Não' END                        AS feriado,
           TRIM(estacao_ano)                                     AS estacao
    FROM stg_calendario
)
SELECT
    d.d,
    CAST(SUBSTR(d.d, 1, 4) AS INT),
    'T' || ((CAST(SUBSTR(d.d, 6, 2) AS INT) + 2) / 3),
    CAST(SUBSTR(d.d, 6, 2) AS INT),
    CASE CAST(SUBSTR(d.d, 6, 2) AS INT)
        WHEN 1 THEN 'Janeiro'  WHEN 2 THEN 'Fevereiro' WHEN 3 THEN 'Março'
        WHEN 4 THEN 'Abril'    WHEN 5 THEN 'Maio'      WHEN 6 THEN 'Junho'
        WHEN 7 THEN 'Julho'    WHEN 8 THEN 'Agosto'    WHEN 9 THEN 'Setembro'
        WHEN 10 THEN 'Outubro' WHEN 11 THEN 'Novembro' ELSE 'Dezembro' END,
    SUBSTR(d.d, 1, 7),
    SUBSTR(d.d, 1, 7) || '-01',
    CAST(SUBSTR(d.d, 9, 2) AS INT),
    CAST(STRFTIME('%w', d.d) AS INT) + 1,          -- 1 = domingo ... 7 = sábado
    CASE CAST(STRFTIME('%w', d.d) AS INT)
        WHEN 0 THEN 'Domingo'       WHEN 1 THEN 'Segunda-feira'
        WHEN 2 THEN 'Terça-feira'   WHEN 3 THEN 'Quarta-feira'
        WHEN 4 THEN 'Quinta-feira'  WHEN 5 THEN 'Sexta-feira'
        ELSE 'Sábado' END,
    CASE WHEN STRFTIME('%w', d.d) IN ('0', '6') THEN 'Sim' ELSE 'Não' END,
    c.feriado,
    c.estacao
FROM dias d
LEFT JOIN cad c ON c.data_iso = d.d;

-- -------------------------------------------------------------
-- 2) uf: uma linha por estado. DISTINCT sobre a staging de destinos.
--    Se um mesmo estado viesse com duas regiões diferentes, o DISTINCT
--    devolveria duas linhas com a mesma sigla e a PK recusaria:
--    UNIQUE constraint failed: uf.sigla (contradição a corrigir na Etapa 2).
-- -------------------------------------------------------------
INSERT INTO uf (sigla, regiao)
SELECT DISTINCT TRIM(estado), TRIM(regiao_geografica)
FROM stg_destino;

-- 3) destino (coordenadas com ponto decimal: -9.9747)
INSERT INTO destino (destino_sk, bairro, cidade, uf, latitude, longitude)
SELECT CAST(TRIM(destino_sk) AS INT),
       NULLIF(TRIM(bairro), ''),
       TRIM(cidade),
       TRIM(estado),
       CAST(REPLACE(NULLIF(TRIM(latitude), ''),  ',', '.') AS DECIMAL(9,6)),
       CAST(REPLACE(NULLIF(TRIM(longitude), ''), ',', '.') AS DECIMAL(9,6))
FROM stg_destino;

-- 4) hospedagem
INSERT INTO hospedagem (hospedagem_sk, nome, tipo_acomodacao, capacidade_uhs, capacidade_leitos)
SELECT CAST(TRIM(hospedagem_sk) AS INT),
       TRIM(nome_estabelecimento),
       TRIM(tipo_acomodacao),
       CAST(NULLIF(TRIM(capacidade_total_uhs), '') AS INT),
       CAST(NULLIF(TRIM(capacidade_total_leitos), '') AS INT)
FROM stg_hospedagem;

-- 5) evento (porte vazio continua vazio: pendência da Etapa 2)
INSERT INTO evento (evento_sk, nome, porte)
SELECT CAST(TRIM(evento_sk) AS INT),
       TRIM(nome_evento),
       NULLIF(TRIM(porte_evento), '')
FROM stg_evento;

-- -------------------------------------------------------------
-- 6) ocupacao: uma linha por hospedagem e dia.
--    Taxa_Ocupacao e Linha_Origem ficam só na staging (derivada e
--    rastreabilidade, já documentadas na Etapa 2).
-- -------------------------------------------------------------
INSERT INTO ocupacao (id, data, destino_sk, hospedagem_sk,
                      quartos_disponiveis, quartos_ocupados, hospedes_checkin)
SELECT CAST(TRIM(id) AS INT),
       CASE WHEN TRIM(data) LIKE '__/__/____'
            THEN SUBSTR(TRIM(data), 7, 4) || '-' || SUBSTR(TRIM(data), 4, 2)
                                          || '-' || SUBSTR(TRIM(data), 1, 2)
            ELSE SUBSTR(TRIM(data), 1, 10) END,
       CAST(TRIM(destino_sk) AS INT),
       CAST(TRIM(hospedagem_sk) AS INT),
       CAST(TRIM(quartos_disponiveis) AS INT),
       CAST(TRIM(quartos_ocupados) AS INT),
       CAST(NULLIF(TRIM(total_hospedes_checkin), '') AS INT)
FROM stg_ocupacao;

-- 7) realizacao_evento: um evento em um dia
INSERT INTO realizacao_evento (id, data, destino_sk, evento_sk, publico)
SELECT CAST(TRIM(id) AS INT),
       CASE WHEN TRIM(data) LIKE '__/__/____'
            THEN SUBSTR(TRIM(data), 7, 4) || '-' || SUBSTR(TRIM(data), 4, 2)
                                          || '-' || SUBSTR(TRIM(data), 1, 2)
            ELSE SUBSTR(TRIM(data), 1, 10) END,
       CAST(TRIM(destino_sk) AS INT),
       CAST(TRIM(evento_sk) AS INT),
       CAST(TRIM(publico_real_confirmado) AS INT)
FROM stg_eventos;

-- 8) avaliacao (nota com ponto decimal: "4.18")
INSERT INTO avaliacao (id, data, destino_sk, hospedagem_sk, nota)
SELECT CAST(TRIM(id) AS INT),
       CASE WHEN TRIM(data) LIKE '__/__/____'
            THEN SUBSTR(TRIM(data), 7, 4) || '-' || SUBSTR(TRIM(data), 4, 2)
                                          || '-' || SUBSTR(TRIM(data), 1, 2)
            ELSE SUBSTR(TRIM(data), 1, 10) END,
       CAST(TRIM(destino_sk) AS INT),
       CAST(TRIM(hospedagem_sk) AS INT),
       CAST(REPLACE(TRIM(nota_geral), ',', '.') AS DECIMAL(4,2))
FROM stg_avaliacoes;
