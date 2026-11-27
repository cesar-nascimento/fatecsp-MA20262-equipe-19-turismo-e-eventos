// dim_hospedagem -- view dim_hospedagem do banco (= dHospedagem da Etapa 3)
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT hospedagem_sk, hospedagem, tipo_acomodacao, capacidade_uhs,
                capacidade_leitos
         FROM dim_hospedagem"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"hospedagem_sk", Int64.Type},
        {"hospedagem", type text},
        {"tipo_acomodacao", type text},
        {"capacidade_uhs", Int64.Type},
        {"capacidade_leitos", Int64.Type}}, "en-US")
in
    Tipos
