// Conf_Clima -- conferência da API de clima (lê a aba dClima, não chama a API). Esperado: 108 cidades, 731 dias cada, Status OK.
let
    PorCidade = Table.Group(tb_dClima, {"cidade", "estado"},
        {{"Dias", each Table.RowCount(_), Int64.Type},
         {"SemTemperatura", each List.Count(List.Select([TempMax], each _ = null)), Int64.Type}}),
    Cidades = Table.SelectRows(dCidade, each [latitude] <> null and [longitude] <> null),
    // cidades sem linha em tb_dClima aparecem como "SEM CLIMA (API falhou)"
    Juncao = Table.NestedJoin(Cidades, {"cidade", "estado"}, PorCidade, {"cidade", "estado"}, "C", JoinKind.LeftOuter),
    Expandida = Table.ExpandTableColumn(Juncao, "C", {"Dias", "SemTemperatura"}),
    Resultado = Table.AddColumn(Table.SelectColumns(Expandida, {"cidade", "estado", "Dias", "SemTemperatura"}), "Status", each
        if [Dias] = null then "SEM CLIMA (API falhou)"
        else if [Dias] <> Duration.Days(pDataFim - pDataInicio) + 1 then "Incompleto"
        else "OK", type text)
in
    Resultado
