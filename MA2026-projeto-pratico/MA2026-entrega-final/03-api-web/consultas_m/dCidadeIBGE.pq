// dCidadeIBGE -- dCidade + código IBGE. Padroniza o município (ignora acento, caixa e hífen) e confere com a UF.
// A coluna Situacao mostra "Encontrado" ou "Não encontrado no IBGE" (nada é descartado).
let
    Ibge = Table.AddColumn(dMunicipioIBGE, "ChaveIbge", each fnChave([municipio]) & "|" & [uf], type text),
    IbgeUnico = Table.Distinct(Ibge, {"ChaveIbge"}),
    Cidades = Table.AddColumn(dCidade, "ChaveIbge", each fnChave([cidade]) & "|" & [estado], type text),
    Juncao = Table.NestedJoin(Cidades, {"ChaveIbge"}, IbgeUnico, {"ChaveIbge"}, "IBGE", JoinKind.LeftOuter),
    Expandida = Table.ExpandTableColumn(Juncao, "IBGE", {"codigo_ibge", "municipio"}, {"codigo_ibge", "municipio_ibge"}),
    Situacao = Table.AddColumn(Expandida, "Situacao", each if [codigo_ibge] = null then "Não encontrado no IBGE" else "Encontrado", type text),
    Final = Table.RemoveColumns(Situacao, {"ChaveIbge"})
in
    Final
