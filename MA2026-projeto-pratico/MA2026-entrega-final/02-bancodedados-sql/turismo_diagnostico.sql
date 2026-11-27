-- =============================================================
-- turismo_diagnostico.sql -- consultas de diagnóstico na STAGING
-- Projeto Evolutivo de Dados -- Equipe 19 -- Turismo e Eventos
-- Use quando a carga (turismo_carga.sql) falhar: elas mostram QUAIS linhas
-- causam o problema. Todas devem devolver ZERO linhas.
-- Nunca "force" a carga com PRAGMA foreign_keys = OFF ou INSERT OR IGNORE:
-- o banco carregaria "sem erro" e com números diferentes da Etapa 2.
-- A linha problemática é explicada e tratada na origem (Etapa 1 ou 2).
-- =============================================================

-- D1) Estado com mais de uma região (faria a PK de uf recusar a carga)
SELECT TRIM(estado) AS uf,
       COUNT(DISTINCT TRIM(regiao_geografica)) AS regioes
FROM stg_destino
GROUP BY TRIM(estado)
HAVING COUNT(DISTINCT TRIM(regiao_geografica)) > 1;

-- D2) Chaves repetidas na staging (PK e UNIQUE das tabelas finais)
SELECT 'ocupacao: id' AS regra, TRIM(id) AS chave, COUNT(*) AS vezes
FROM stg_ocupacao GROUP BY TRIM(id) HAVING COUNT(*) > 1
UNION ALL
SELECT 'ocupacao: hospedagem + dia', TRIM(hospedagem_sk) || ' | ' || TRIM(data), COUNT(*)
FROM stg_ocupacao GROUP BY TRIM(hospedagem_sk), TRIM(data) HAVING COUNT(*) > 1
UNION ALL
SELECT 'eventos: id', TRIM(id), COUNT(*)
FROM stg_eventos GROUP BY TRIM(id) HAVING COUNT(*) > 1
UNION ALL
SELECT 'eventos: evento + dia', TRIM(evento_sk) || ' | ' || TRIM(data), COUNT(*)
FROM stg_eventos GROUP BY TRIM(evento_sk), TRIM(data) HAVING COUNT(*) > 1
UNION ALL
SELECT 'avaliacoes: id', TRIM(id), COUNT(*)
FROM stg_avaliacoes GROUP BY TRIM(id) HAVING COUNT(*) > 1;

-- D3) Códigos usados nos fatos que não existem nos cadastros
SELECT 'ocupacao -> destino' AS tipo, TRIM(o.destino_sk) AS codigo
FROM stg_ocupacao o LEFT JOIN stg_destino d ON TRIM(d.destino_sk) = TRIM(o.destino_sk)
WHERE d.destino_sk IS NULL
UNION
SELECT 'ocupacao -> hospedagem', TRIM(o.hospedagem_sk)
FROM stg_ocupacao o LEFT JOIN stg_hospedagem h ON TRIM(h.hospedagem_sk) = TRIM(o.hospedagem_sk)
WHERE h.hospedagem_sk IS NULL
UNION
SELECT 'eventos -> evento', TRIM(e.evento_sk)
FROM stg_eventos e LEFT JOIN stg_evento c ON TRIM(c.evento_sk) = TRIM(e.evento_sk)
WHERE c.evento_sk IS NULL
UNION
SELECT 'eventos -> destino', TRIM(e.destino_sk)
FROM stg_eventos e LEFT JOIN stg_destino d ON TRIM(d.destino_sk) = TRIM(e.destino_sk)
WHERE d.destino_sk IS NULL
UNION
SELECT 'avaliacoes -> hospedagem', TRIM(a.hospedagem_sk)
FROM stg_avaliacoes a LEFT JOIN stg_hospedagem h ON TRIM(h.hospedagem_sk) = TRIM(a.hospedagem_sk)
WHERE h.hospedagem_sk IS NULL
UNION
SELECT 'avaliacoes -> destino', TRIM(a.destino_sk)
FROM stg_avaliacoes a LEFT JOIN stg_destino d ON TRIM(d.destino_sk) = TRIM(a.destino_sk)
WHERE d.destino_sk IS NULL;

-- D4) Datas que não viram um dia do período (rode depois de gerar o calendário)
SELECT 'ocupacao' AS tabela, TRIM(id) AS id, data
FROM stg_ocupacao WHERE SUBSTR(TRIM(data), 1, 10) NOT IN (SELECT data FROM calendario)
UNION ALL
SELECT 'eventos', TRIM(id), data
FROM stg_eventos WHERE SUBSTR(TRIM(data), 1, 10) NOT IN (SELECT data FROM calendario)
UNION ALL
SELECT 'avaliacoes', TRIM(id), data
FROM stg_avaliacoes WHERE SUBSTR(TRIM(data), 1, 10) NOT IN (SELECT data FROM calendario);

-- D5) Valores que as restrições CHECK recusariam
SELECT 'ocupados > disponíveis ou disponíveis <= 0' AS regra, TRIM(id) AS id
FROM stg_ocupacao
WHERE CAST(quartos_disponiveis AS INT) <= 0
   OR CAST(quartos_ocupados AS INT) < 0
   OR CAST(quartos_ocupados AS INT) > CAST(quartos_disponiveis AS INT)
UNION ALL
SELECT 'nota fora de 0 a 5', TRIM(id)
FROM stg_avaliacoes
WHERE CAST(REPLACE(nota_geral, ',', '.') AS REAL) NOT BETWEEN 0 AND 5
UNION ALL
SELECT 'público negativo', TRIM(id)
FROM stg_eventos
WHERE CAST(publico_real_confirmado AS INT) < 0
UNION ALL
SELECT 'tipo de acomodação fora da lista', TRIM(hospedagem_sk)
FROM stg_hospedagem
WHERE TRIM(tipo_acomodacao) NOT IN ('Hotel', 'Pousada', 'Apart-hotel', 'Hostel',
                                    'Flat', 'Resort', 'Camping', 'Chalé');
