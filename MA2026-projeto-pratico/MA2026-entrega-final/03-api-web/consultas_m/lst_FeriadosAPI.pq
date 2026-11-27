// lst_FeriadosAPI (opcional) -- feriados nacionais pela BrasilAPI, 2024 e 2025. Serve para conferir dCalendario[flag_feriado].
let
    Anos = {Date.Year(pDataInicio) .. Date.Year(pDataFim)},
    Chamadas = List.Transform(Anos, (a) =>
        Json.Document(Web.Contents("https://brasilapi.com.br/api/feriados/v1/" & Number.ToText(a)))),
    Todos = List.Combine(Chamadas),
    Tabela = Table.FromRecords(Todos),
    Tipos = Table.TransformColumnTypes(Tabela, {{"date", type date}, {"name", type text}, {"type", type text}}, "en-US")
in
    Tipos
