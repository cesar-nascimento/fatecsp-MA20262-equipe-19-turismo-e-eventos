// dim_evento -- view dim_evento do banco (= dEvento da Etapa 3)
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT evento_sk, evento, porte, ordem_porte
         FROM dim_evento"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"evento_sk", Int64.Type},
        {"evento", type text},
        {"porte", type text},
        {"ordem_porte", Int64.Type}}, "en-US")
in
    Tipos
