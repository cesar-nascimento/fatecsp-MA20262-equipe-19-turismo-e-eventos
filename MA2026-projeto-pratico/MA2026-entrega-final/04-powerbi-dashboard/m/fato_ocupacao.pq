// fato_ocupacao -- view fato_ocupacao do banco (= fOcupacao da Etapa 3)
// Grão: uma hospedagem em um dia. Nenhuma regra de limpeza aqui:
// taxa_ocupacao, situacao_evento e porte_evento_dia já vêm da view.
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT id, data, destino_sk, hospedagem_sk, quartos_disponiveis,
                quartos_ocupados, hospedes_checkin, taxa_ocupacao,
                situacao_evento, porte_evento_dia, ordem_porte_dia
         FROM fato_ocupacao"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"id", Int64.Type},
        {"data", type date},
        {"destino_sk", Int64.Type},
        {"hospedagem_sk", Int64.Type},
        {"quartos_disponiveis", Int64.Type},
        {"quartos_ocupados", Int64.Type},
        {"hospedes_checkin", Int64.Type},
        {"taxa_ocupacao", type number},
        {"situacao_evento", type text},
        {"porte_evento_dia", type text},
        {"ordem_porte_dia", Int64.Type}}, "en-US")
in
    Tipos
