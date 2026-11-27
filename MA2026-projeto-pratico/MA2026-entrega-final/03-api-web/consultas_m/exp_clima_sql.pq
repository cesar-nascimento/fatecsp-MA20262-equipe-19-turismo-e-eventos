// exp_clima_sql -- dClima em texto puro (data ISO, ponto decimal) para exportar em CSV e carregar no SQLite.
// Carregar como tabela numa aba "exp_clima_sql" e salvar essa aba como CSV (veja sql_clima/README_sql_clima.md).
let
    Fonte = tb_dClima,   // lê a aba, não chama a API
    Num = (x as nullable number) as text => if x = null then "" else Number.ToText(x, "0.0", "en-US"),
    Saida = Table.FromRecords(Table.TransformRows(Fonte, (r) =>
        [data = Date.ToText(r[data], [Format = "yyyy-MM-dd"]),
         cidade = r[cidade], estado = r[estado],
         temp_max = Num(r[TempMax]), temp_min = Num(r[TempMin]), precipitacao = Num(r[Precipitacao]),
         faixa_termica = r[FaixaTermica], condicao_chuva = r[CondicaoChuva]]),
        type table [data = text, cidade = text, estado = text, temp_max = text, temp_min = text, precipitacao = text, faixa_termica = text, condicao_chuva = text])
in
    Saida
