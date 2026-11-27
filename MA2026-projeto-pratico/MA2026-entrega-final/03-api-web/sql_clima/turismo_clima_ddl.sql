-- Tabela do clima (API Open-Meteo) para o banco turismo.db -- SQLite / MySQL 8.
-- Rode DEPOIS de turismo_ddl.sql, da carga e de turismo_views.sql (banco refeito: calendario, views dim_*/fato_*).
DROP TABLE IF EXISTS clima_diario;
CREATE TABLE clima_diario (
  data           DATE         NOT NULL REFERENCES calendario(data),
  cidade         VARCHAR(60)  NOT NULL,
  estado         CHAR(2)      NOT NULL,
  temp_max       DECIMAL(4,1),
  temp_min       DECIMAL(4,1),
  precipitacao   DECIMAL(5,1) CHECK (precipitacao IS NULL OR precipitacao >= 0),
  faixa_termica  VARCHAR(40),
  condicao_chuva VARCHAR(40),
  PRIMARY KEY (cidade, estado, data)
);
CREATE INDEX ix_clima_data ON clima_diario(data);
