-- =============================================================
-- turismo_ddl.sql -- estrutura do banco turismo (Etapa Banco de Dados & SQL)
-- Projeto Evolutivo de Dados -- Equipe 19 -- Turismo e Eventos
-- Microinformática Aplicada (ILP590) -- Fatec São Paulo -- Prof. Veríssimo
-- SGBD de referência: SQLite 3 (DB Browser for SQLite).
-- Compatível com MySQL 8 (ver README.md, seção "SQLite x MySQL").
-- Ordem: primeiro as tabelas "pai" (sem FK), depois as "filhas".
-- =============================================================

PRAGMA foreign_keys = ON;        -- SQLite: liga a verificação de FK

-- Recriação limpa: apaga na ordem inversa das dependências
DROP VIEW IF EXISTS fato_avaliacao;
DROP VIEW IF EXISTS fato_evento;
DROP VIEW IF EXISTS fato_ocupacao;
DROP VIEW IF EXISTS dim_tempo;
DROP VIEW IF EXISTS dim_evento;
DROP VIEW IF EXISTS dim_hospedagem;
DROP VIEW IF EXISTS dim_destino;
DROP TABLE IF EXISTS avaliacao;
DROP TABLE IF EXISTS realizacao_evento;
DROP TABLE IF EXISTS ocupacao;
DROP TABLE IF EXISTS evento;
DROP TABLE IF EXISTS hospedagem;
DROP TABLE IF EXISTS destino;
DROP TABLE IF EXISTS uf;
DROP TABLE IF EXISTS calendario;
DROP TABLE IF EXISTS stg_ocupacao;
DROP TABLE IF EXISTS stg_eventos;
DROP TABLE IF EXISTS stg_avaliacoes;
DROP TABLE IF EXISTS stg_hospedagem;
DROP TABLE IF EXISTS stg_evento;
DROP TABLE IF EXISTS stg_destino;
DROP TABLE IF EXISTS stg_calendario;

-- -------------------------------------------------------------
-- 1) Dimensões / cadastros
-- -------------------------------------------------------------

-- uf: separada de destino para atingir a 3ª forma normal.
-- Em dDestino (Etapa 2) a região se repete em cada bairro do estado
-- (estado -> região é dependência transitiva). Aqui ela aparece uma vez.
CREATE TABLE uf (
    sigla   CHAR(2)      NOT NULL,
    regiao  VARCHAR(15)  NOT NULL,
    CONSTRAINT pk_uf PRIMARY KEY (sigla),
    CONSTRAINT ck_uf_regiao
        CHECK (regiao IN ('Norte', 'Nordeste', 'Centro-Oeste', 'Sudeste', 'Sul'))
);

CREATE TABLE destino (
    destino_sk  INT          NOT NULL,
    bairro      VARCHAR(60),                 -- vazio em 6 destinos (pendência da Etapa 2)
    cidade      VARCHAR(60)  NOT NULL,
    uf          CHAR(2)      NOT NULL,
    latitude    DECIMAL(9,6),                -- vazia quando inválida na origem
    longitude   DECIMAL(9,6),
    CONSTRAINT pk_destino PRIMARY KEY (destino_sk),
    CONSTRAINT fk_destino_uf FOREIGN KEY (uf) REFERENCES uf (sigla),
    -- coordenadas dentro do território brasileiro (mesma regra de fnCoordenada)
    CONSTRAINT ck_destino_coordenadas
        CHECK ((latitude  IS NULL OR latitude  BETWEEN -34 AND 6)
           AND (longitude IS NULL OR longitude BETWEEN -74 AND -28))
);

CREATE TABLE hospedagem (
    hospedagem_sk     INT          NOT NULL,
    nome              VARCHAR(80)  NOT NULL,
    tipo_acomodacao   VARCHAR(20)  NOT NULL,
    capacidade_uhs    INT,                   -- vazia quando N/I, 0 ou negativa na origem
    capacidade_leitos INT,
    CONSTRAINT pk_hospedagem PRIMARY KEY (hospedagem_sk),
    CONSTRAINT ck_hospedagem_tipo
        CHECK (tipo_acomodacao IN ('Hotel', 'Pousada', 'Apart-hotel', 'Hostel',
                                   'Flat', 'Resort', 'Camping', 'Chalé')),
    CONSTRAINT ck_hospedagem_capacidade
        CHECK ((capacidade_uhs IS NULL OR capacidade_uhs > 0)
           AND (capacidade_leitos IS NULL OR capacidade_leitos > 0))
);

CREATE TABLE evento (
    evento_sk  INT          NOT NULL,
    nome       VARCHAR(80)  NOT NULL,
    porte      VARCHAR(10),                  -- vazio nos eventos 10 e 38 (pendência)
    CONSTRAINT pk_evento PRIMARY KEY (evento_sk),
    CONSTRAINT ck_evento_porte
        CHECK (porte IS NULL OR porte IN ('Pequeno', 'Médio', 'Grande', 'Mega'))
);

CREATE TABLE calendario (
    data           DATE         NOT NULL,
    ano            INT          NOT NULL,
    trimestre      CHAR(2)      NOT NULL,    -- 'T1' ... 'T4'
    mes            INT          NOT NULL,
    nome_mes       VARCHAR(10)  NOT NULL,
    ano_mes        CHAR(7)      NOT NULL,    -- '2025-03'
    mes_inicio     DATE         NOT NULL,    -- '2025-03-01'
    dia            INT          NOT NULL,
    dia_semana     INT          NOT NULL,    -- 1 = domingo ... 7 = sábado (igual à Etapa 2)
    nome_dia       VARCHAR(15)  NOT NULL,
    fim_de_semana  CHAR(3)      NOT NULL,    -- 'Sim' / 'Não'
    feriado        CHAR(3)      NOT NULL,    -- 'Sim' / 'Não' (vem do cadastro da Etapa 1)
    estacao        VARCHAR(10)  NOT NULL,    -- vem do cadastro da Etapa 1
    CONSTRAINT pk_calendario PRIMARY KEY (data),
    CONSTRAINT ck_calendario_mes CHECK (mes BETWEEN 1 AND 12),
    CONSTRAINT ck_calendario_dia_semana CHECK (dia_semana BETWEEN 1 AND 7),
    CONSTRAINT ck_calendario_flags
        CHECK (fim_de_semana IN ('Sim', 'Não') AND feriado IN ('Sim', 'Não')),
    CONSTRAINT ck_calendario_estacao
        CHECK (estacao IN ('Verão', 'Outono', 'Inverno', 'Primavera'))
);

-- -------------------------------------------------------------
-- 2) Fatos
-- -------------------------------------------------------------

-- Um registro diário de ocupação de uma hospedagem (fOcupacao da Etapa 2).
-- Taxa_Ocupacao NÃO é armazenada: é derivada (ocupados / disponíveis) e
-- recalculada na view fato_ocupacao.
CREATE TABLE ocupacao (
    id                   INT  NOT NULL,
    data                 DATE NOT NULL,
    destino_sk           INT  NOT NULL,
    hospedagem_sk        INT  NOT NULL,
    quartos_disponiveis  INT  NOT NULL,
    quartos_ocupados     INT  NOT NULL,
    hospedes_checkin     INT,                -- check-ins do dia; vazio aceito na Etapa 2 (50 linhas)
    CONSTRAINT pk_ocupacao PRIMARY KEY (id),
    -- uma hospedagem tem um único registro por dia
    CONSTRAINT uq_ocupacao_hospedagem_dia UNIQUE (hospedagem_sk, data),
    CONSTRAINT fk_ocupacao_calendario FOREIGN KEY (data)
        REFERENCES calendario (data),
    CONSTRAINT fk_ocupacao_destino FOREIGN KEY (destino_sk)
        REFERENCES destino (destino_sk),
    CONSTRAINT fk_ocupacao_hospedagem FOREIGN KEY (hospedagem_sk)
        REFERENCES hospedagem (hospedagem_sk),
    CONSTRAINT ck_ocupacao_quartos
        CHECK (quartos_disponiveis > 0
           AND quartos_ocupados >= 0
           AND quartos_ocupados <= quartos_disponiveis),
    CONSTRAINT ck_ocupacao_hospedes CHECK (hospedes_checkin IS NULL OR hospedes_checkin >= 0)
);

-- Um dia de realização de um evento em um destino (fEventos da Etapa 2).
CREATE TABLE realizacao_evento (
    id          INT  NOT NULL,
    data        DATE NOT NULL,
    destino_sk  INT  NOT NULL,
    evento_sk   INT  NOT NULL,
    publico     INT  NOT NULL,
    CONSTRAINT pk_realizacao_evento PRIMARY KEY (id),
    -- um evento tem um único registro de público por dia
    CONSTRAINT uq_realizacao_evento_dia UNIQUE (evento_sk, data),
    CONSTRAINT fk_realizacao_calendario FOREIGN KEY (data)
        REFERENCES calendario (data),
    CONSTRAINT fk_realizacao_destino FOREIGN KEY (destino_sk)
        REFERENCES destino (destino_sk),
    CONSTRAINT fk_realizacao_evento FOREIGN KEY (evento_sk)
        REFERENCES evento (evento_sk),
    CONSTRAINT ck_realizacao_publico CHECK (publico >= 0)
);

-- Uma nota diária de uma hospedagem (fAvaliacoes da Etapa 2).
-- Sem UNIQUE (hospedagem, data): a origem tem 288 pares repetidos com ids
-- diferentes (várias avaliações no mesmo dia), o que é legítimo.
CREATE TABLE avaliacao (
    id             INT          NOT NULL,
    data           DATE         NOT NULL,
    destino_sk     INT          NOT NULL,
    hospedagem_sk  INT          NOT NULL,
    nota           DECIMAL(4,2) NOT NULL,
    CONSTRAINT pk_avaliacao PRIMARY KEY (id),
    CONSTRAINT fk_avaliacao_calendario FOREIGN KEY (data)
        REFERENCES calendario (data),
    CONSTRAINT fk_avaliacao_destino FOREIGN KEY (destino_sk)
        REFERENCES destino (destino_sk),
    CONSTRAINT fk_avaliacao_hospedagem FOREIGN KEY (hospedagem_sk)
        REFERENCES hospedagem (hospedagem_sk),
    CONSTRAINT ck_avaliacao_nota CHECK (nota BETWEEN 0 AND 5)
);

-- -------------------------------------------------------------
-- 3) Índices nas chaves estrangeiras (JOINs mais rápidos)
-- -------------------------------------------------------------
CREATE INDEX ix_ocupacao_destino_data   ON ocupacao (destino_sk, data);
CREATE INDEX ix_ocupacao_data           ON ocupacao (data);
CREATE INDEX ix_realizacao_destino_data ON realizacao_evento (destino_sk, data);
CREATE INDEX ix_realizacao_data         ON realizacao_evento (data);
CREATE INDEX ix_avaliacao_hospedagem    ON avaliacao (hospedagem_sk);
CREATE INDEX ix_avaliacao_destino       ON avaliacao (destino_sk);
CREATE INDEX ix_avaliacao_data          ON avaliacao (data);
CREATE INDEX ix_destino_uf              ON destino (uf);
CREATE INDEX ix_calendario_mes          ON calendario (ano_mes);
-- Sem índice extra em ocupacao(hospedagem_sk): a UNIQUE (hospedagem_sk, data)
-- já cria um índice que começa por hospedagem_sk.

-- -------------------------------------------------------------
-- 4) Staging: recebem os CSVs exatamente como vieram (só TEXT)
--    Mesma ordem de colunas dos CSVs exportados da Etapa 2 (pasta csv/).
-- -------------------------------------------------------------
CREATE TABLE stg_ocupacao (
    id TEXT, data TEXT, destino_sk TEXT, hospedagem_sk TEXT,
    quartos_disponiveis TEXT, quartos_ocupados TEXT, total_hospedes_checkin TEXT,
    Taxa_Ocupacao TEXT, Linha_Origem TEXT
);
CREATE TABLE stg_eventos (
    id TEXT, data TEXT, destino_sk TEXT, evento_sk TEXT,
    publico_real_confirmado TEXT, Linha_Origem TEXT
);
CREATE TABLE stg_avaliacoes (
    id TEXT, data TEXT, destino_sk TEXT, hospedagem_sk TEXT,
    nota_geral TEXT, Linha_Origem TEXT
);
CREATE TABLE stg_hospedagem (
    hospedagem_sk TEXT, nome_estabelecimento TEXT, tipo_acomodacao TEXT,
    capacidade_total_uhs TEXT, capacidade_total_leitos TEXT
);
CREATE TABLE stg_evento (
    evento_sk TEXT, nome_evento TEXT, porte_evento TEXT
);
CREATE TABLE stg_destino (
    destino_sk TEXT, bairro TEXT, cidade TEXT, estado TEXT,
    regiao_geografica TEXT, latitude TEXT, longitude TEXT
);
CREATE TABLE stg_calendario (
    data TEXT, ano TEXT, trimestre TEXT, mes TEXT, nome_mes TEXT, dia TEXT,
    dia_semana TEXT, nome_dia_semana TEXT, flag_fim_de_semana TEXT,
    flag_feriado TEXT, estacao_ano TEXT
);
