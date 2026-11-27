// dMunicipioIBGE -- todos os municípios do Brasil pela API de Localidades do IBGE (sem chave).
// Devolve codigo_ibge, municipio, uf. Em alguns municípios a microrregião vem nula; nesse caso a UF é lida da região imediata.
let
    Fonte = Json.Document(Web.Contents("https://servicodados.ibge.gov.br/api/v1/localidades/municipios")),
    Tabela = Table.FromList(Fonte, Splitter.SplitByNothing(), {"R"}),
    Campos = Table.AddColumn(Tabela, "Reg", each
        [codigo_ibge = [R][id],
         municipio = [R][nome],
         uf = try [R][microrregiao][mesorregiao][UF][sigla]
              otherwise try [R][#"regiao-imediata"][#"regiao-intermediaria"][UF][sigla]
              otherwise null]),
    Expandida = Table.ExpandRecordColumn(Table.SelectColumns(Campos, {"Reg"}), "Reg", {"codigo_ibge", "municipio", "uf"}),
    Tipos = Table.TransformColumnTypes(Expandida, {{"codigo_ibge", Int64.Type}, {"municipio", type text}, {"uf", type text}})
in
    Tipos
