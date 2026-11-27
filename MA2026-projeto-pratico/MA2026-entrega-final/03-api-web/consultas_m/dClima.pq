// dClima -- clima diário (2024-2025) de cada cidade: 108 cidades x 731 dias = 78.948 linhas.
// CARREGAR UMA VEZ SÓ, numa aba (tabela "dClima"), e depois desligar a atualização automática (veja o README):
// cada carga completa gasta ~5.600 das 10.000 chamadas diárias gratuitas da Open-Meteo.
// Antes: Arquivo > Opções e configurações > Opções de consulta > Segurança de Dados > "Ignorar os níveis de Privacidade".
let
    Cidades = Table.Buffer(Table.FirstN(
                  Table.SelectRows(dCidade, each [latitude] <> null and [longitude] <> null), pMaxCidades)),
    // Function.InvokeAfter espera pEsperaSegundos antes de cada chamada, para não estourar o limite por minuto/hora
    Chamadas = Table.AddColumn(Cidades, "Clima", each
                  let lat = [latitude], lon = [longitude], cid = [cidade], uf = [estado] in
                  Function.InvokeAfter(() => fnClima(lat, lon, cid, uf), #duration(0, 0, 0, pEsperaSegundos))),
    Expandida = Table.ExpandTableColumn(Table.SelectColumns(Chamadas, {"Clima"}), "Clima",
                    {"data", "cidade", "estado", "TempMax", "TempMin", "Precipitacao"}),
    // Faixas térmicas da Seção 5.1 do Projeto Modelo (temperatura máxima do dia)
    FaixaTermica = Table.AddColumn(Expandida, "FaixaTermica", each
        if [TempMax] = null then "5-Sem dado"
        else if [TempMax] < 22 then "1-Fresco"
        else if [TempMax] < 26 then "2-Ameno"
        else if [TempMax] < 30 then "3-Quente"
        else "4-Muito quente", type text),
    Chuva = Table.AddColumn(FaixaTermica, "CondicaoChuva", each
        if [Precipitacao] = null then "5-Sem dado"
        else if [Precipitacao] = 0 then "1-Sem chuva"
        else if [Precipitacao] < 5 then "2-Chuva fraca"
        else if [Precipitacao] < 20 then "3-Chuva moderada"
        else "4-Chuva forte", type text),
    // Chave de ligação com fOcupacao: cidade|UF|aaaa-mm-dd
    ChaveClima = Table.AddColumn(Chuva, "ChaveClima", each
        [cidade] & "|" & [estado] & "|" & Date.ToText([data], [Format = "yyyy-MM-dd"]), type text),
    SemDuplicata = Table.Distinct(ChaveClima, {"ChaveClima"}),
    Tipos = Table.TransformColumnTypes(SemDuplicata, {{"data", type date}, {"TempMax", type number},
                {"TempMin", type number}, {"Precipitacao", type number}})
in
    Tipos
