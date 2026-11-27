// fato_evento -- view fato_evento do banco (= fEventos da Etapa 3)
// Grão: um evento em um dia.
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT id, data, destino_sk, evento_sk, publico
         FROM fato_evento"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"id", Int64.Type},
        {"data", type date},
        {"destino_sk", Int64.Type},
        {"evento_sk", Int64.Type},
        {"publico", Int64.Type}}, "en-US")
in
    Tipos
