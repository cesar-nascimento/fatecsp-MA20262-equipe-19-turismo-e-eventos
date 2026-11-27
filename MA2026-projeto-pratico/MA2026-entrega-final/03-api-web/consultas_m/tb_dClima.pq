// tb_dClima -- lê a tabela "dClima" JÁ CARREGADA na aba (não chama a API de novo).
// Use esta consulta como fonte de Conf_Clima e exp_clima_sql.
let
    Fonte = Excel.CurrentWorkbook(){[Name = "dClima"]}[Content],
    Tipos = Table.TransformColumnTypes(Fonte, {{"data", type date}, {"cidade", type text}, {"estado", type text},
                {"TempMax", type number}, {"TempMin", type number}, {"Precipitacao", type number},
                {"FaixaTermica", type text}, {"CondicaoChuva", type text}, {"ChaveClima", type text}})
in
    Tipos
