// fnClima(lat, lon, cidade, estado) -- chama a API Open-Meteo (histórico, sem chave) e devolve
// uma tabela Data x TempMax x TempMin x Precipitação para a cidade, no período de pDataInicio a pDataFim.
// Se a chamada falhar, devolve tabela vazia com o mesmo formato (a consulta Conf_Clima mostra quais cidades ficaram sem dados).
(lat as number, lon as number, cidade as text, estado as text) as table =>
let
    Esquema = type table [data = date, cidade = text, estado = text, TempMax = nullable number, TempMin = nullable number, Precipitacao = nullable number],
    Vazio = #table(Esquema, {}),
    Url = "https://archive-api.open-meteo.com/v1/archive",
    Resposta = try Json.Document(Web.Contents(Url, [Query = [
                    latitude   = Number.ToText(lat, "0.0000", "en-US"),
                    longitude  = Number.ToText(lon, "0.0000", "en-US"),
                    start_date = Date.ToText(pDataInicio, [Format = "yyyy-MM-dd"]),
                    end_date   = Date.ToText(pDataFim,    [Format = "yyyy-MM-dd"]),
                    daily      = "temperature_2m_max,temperature_2m_min,precipitation_sum",
                    timezone   = "America/Sao_Paulo"]])),
    Resultado =
        if Resposta[HasError] then Vazio
        else
            let
                D = Resposta[Value][daily],
                Tab = Table.FromColumns({D[time], D[temperature_2m_max], D[temperature_2m_min], D[precipitation_sum]},
                                        {"data", "TempMax", "TempMin", "Precipitacao"}),
                Tipada = Table.TransformColumnTypes(Tab, {{"data", type date}, {"TempMax", type number},
                                                          {"TempMin", type number}, {"Precipitacao", type number}}, "en-US"),
                ComCidade = Table.AddColumn(Tipada, "cidade", each cidade, type text),
                ComEstado = Table.AddColumn(ComCidade, "estado", each estado, type text),
                Ordenada = Table.SelectColumns(ComEstado, {"data", "cidade", "estado", "TempMax", "TempMin", "Precipitacao"})
            in
                Ordenada
in
    Resultado
