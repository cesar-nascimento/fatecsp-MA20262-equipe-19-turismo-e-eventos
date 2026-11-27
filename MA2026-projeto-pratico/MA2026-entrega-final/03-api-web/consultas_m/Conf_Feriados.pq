// Conf_Feriados (opcional) -- compara os dias marcados como feriado em dCalendario com os da BrasilAPI.
let
    NoCalendario = Table.SelectRows(dCalendario, each [flag_feriado] = true),
    DatasCal = List.Buffer(NoCalendario[data]),
    DatasApi = List.Buffer(lst_FeriadosAPI[date]),
    Resumo = #table(type table [Indicador = text, Valor = Int64.Type], {
        {"Feriados marcados em dCalendario", List.Count(List.Distinct(DatasCal))},
        {"Feriados nacionais na BrasilAPI", List.Count(List.Distinct(DatasApi))},
        {"Marcados em dCalendario e fora da API", List.Count(List.Difference(List.Distinct(DatasCal), DatasApi))},
        {"Na API e não marcados em dCalendario", List.Count(List.Difference(List.Distinct(DatasApi), DatasCal))}})
in
    Resumo
