// dCidade -- uma linha por cidade (108), com a média das coordenadas dos destinos/bairros dela.
// É a lista que alimenta a API de clima. Carregar como "Somente conexão".
let
    Fonte = dDestino,
    Validos = Table.SelectRows(Fonte, each [cidade] <> null and [estado] <> null),
    Agrupada = Table.Group(Validos, {"cidade", "estado"},
        {{"latitude",  each List.Average(List.RemoveNulls([latitude])),  type nullable number},
         {"longitude", each List.Average(List.RemoveNulls([longitude])), type nullable number},
         {"qtd_destinos", each Table.RowCount(_), Int64.Type}}),
    ComChave = Table.AddColumn(Agrupada, "ChaveCidade", each [cidade] & "|" & [estado], type text)
in
    ComChave
