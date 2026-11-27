// dim_tempo -- view dim_tempo do banco (= dCalendario da Etapa 3)
let
    Fonte = Odbc.Query(pConexaoODBC,
        "SELECT data, ano, trimestre, mes, nome_mes, ano_mes, mes_inicio, dia,
                dia_semana, nome_dia, fim_de_semana, feriado, estacao, tipo_dia
         FROM dim_tempo"),
    Tipos = Table.TransformColumnTypes(Fonte, {
        {"data", type date},
        {"ano", Int64.Type},
        {"trimestre", type text},
        {"mes", Int64.Type},
        {"nome_mes", type text},
        {"ano_mes", type text},
        {"mes_inicio", type date},
        {"dia", Int64.Type},
        {"dia_semana", Int64.Type},
        {"nome_dia", type text},
        {"fim_de_semana", type text},
        {"feriado", type text},
        {"estacao", type text},
        {"tipo_dia", type text}}, "en-US")
in
    Tipos
