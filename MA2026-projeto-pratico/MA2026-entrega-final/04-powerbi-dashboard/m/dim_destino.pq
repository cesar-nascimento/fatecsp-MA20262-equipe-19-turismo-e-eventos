// dim_destino -- view dim_destino do banco (= dDestino da Etapa 3, com a região de uf)
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT destino_sk, destino, cidade_uf, bairro, cidade, uf, regiao,
                latitude, longitude
         FROM dim_destino"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"destino_sk", Int64.Type},
        {"destino", type text},
        {"cidade_uf", type text},
        {"bairro", type text},
        {"cidade", type text},
        {"uf", type text},
        {"regiao", type text},
        {"latitude", type number},
        {"longitude", type number}}, "en-US")
in
    Tipos
