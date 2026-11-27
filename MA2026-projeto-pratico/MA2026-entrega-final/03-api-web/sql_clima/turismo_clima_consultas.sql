-- Consultas que cruzam ocupação com o clima (API). Rodar depois de carregar clima_diario.

-- C8. CLIMA: ocupação por faixa térmica (JOIN com dim_destino e clima_diario)
SELECT c.faixa_termica,
       COUNT(*)                                                            AS registros,
       ROUND(100.0 * SUM(o.quartos_ocupados) / SUM(o.quartos_disponiveis), 1) AS taxa_ocupacao_pct
FROM fato_ocupacao o
JOIN dim_destino d  ON d.destino_sk = o.destino_sk
JOIN clima_diario c ON c.cidade = d.cidade AND c.estado = d.uf AND c.data = o.data
GROUP BY c.faixa_termica
ORDER BY c.faixa_termica;

-- C9. CLIMA: ocupação por condição de chuva
SELECT c.condicao_chuva,
       COUNT(*)                                                            AS registros,
       ROUND(100.0 * SUM(o.quartos_ocupados) / SUM(o.quartos_disponiveis), 1) AS taxa_ocupacao_pct
FROM fato_ocupacao o
JOIN dim_destino d  ON d.destino_sk = o.destino_sk
JOIN clima_diario c ON c.cidade = d.cidade AND c.estado = d.uf AND c.data = o.data
GROUP BY c.condicao_chuva
ORDER BY c.condicao_chuva;

-- C10. CLIMA x EVENTO: dias de evento com chuva forte (EXISTS)
SELECT d.cidade, d.uf, e.data, ev.evento, c.precipitacao
FROM fato_evento e
JOIN dim_evento ev  ON ev.evento_sk = e.evento_sk
JOIN dim_destino d  ON d.destino_sk = e.destino_sk
JOIN clima_diario c ON c.cidade = d.cidade AND c.estado = d.uf AND c.data = e.data
WHERE c.condicao_chuva LIKE '4-%'
ORDER BY c.precipitacao DESC;
