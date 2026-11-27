// tst_Conexao -- diagnóstico da conexão (NÃO carregar no modelo)
// Mostra a versão do SQLite e quantas linhas cada view devolve.
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT sqlite_version()                      AS versao,
                (SELECT COUNT(*) FROM dim_destino)    AS dim_destino,
                (SELECT COUNT(*) FROM dim_hospedagem) AS dim_hospedagem,
                (SELECT COUNT(*) FROM dim_evento)     AS dim_evento,
                (SELECT COUNT(*) FROM dim_tempo)      AS dim_tempo,
                (SELECT COUNT(*) FROM fato_ocupacao)  AS fato_ocupacao,
                (SELECT COUNT(*) FROM fato_evento)    AS fato_evento,
                (SELECT COUNT(*) FROM fato_avaliacao) AS fato_avaliacao")
in
    Fonte
