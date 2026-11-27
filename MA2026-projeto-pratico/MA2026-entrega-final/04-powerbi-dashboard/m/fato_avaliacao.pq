// fato_avaliacao -- view fato_avaliacao do banco (= fAvaliacoes da Etapa 3)
// Grão: uma avaliação. A nota chega com ponto decimal: cultura en-US.
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT id, data, destino_sk, hospedagem_sk, nota
         FROM fato_avaliacao"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"id", Int64.Type},
        {"data", type date},
        {"destino_sk", Int64.Type},
        {"hospedagem_sk", Int64.Type},
        {"nota", type number}}, "en-US")
in
    Tipos
