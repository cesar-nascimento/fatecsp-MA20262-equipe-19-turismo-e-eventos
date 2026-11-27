// =============================================================
// ALTERNATIVA SEM ODBC (Seção 3.6 do guia do Power BI)
// Use SOMENTE se não for possível instalar o SQLite3 ODBC Driver.
// Lê as tabelas tratadas da Etapa 2 (Turismo_02_PowerQuery.xlsx) e
// devolve as MESMAS colunas das views do banco, para que o modelo,
// as medidas e os visuais funcionem sem alteração.
// Preço: as regras das views (taxa do registro, tipo do dia, situação
// e porte do evento, região) são repetidas aqui. Registre a escolha
// no README.md. A conferência continua valendo: os totais têm de bater
// com a K4/K5 do banco e com a Etapa 3.
//
// Como usar: crie o parâmetro pArquivoEtapa2 (Texto) com o caminho
// completo de Turismo_02_PowerQuery.xlsx e substitua o código de cada
// consulta pelo bloco de mesmo nome abaixo (Editor Avançado).
// =============================================================

// ===== pArquivoEtapa2 =====
"C:\caminho\MA2026-entrega-parcial\02-powerquery\Turismo_02_PowerQuery.xlsx" meta [IsParameterQuery = true, Type = "Text", IsParameterQueryRequired = true]

// ===== cad_Etapa2 (função auxiliar: lê uma tabela da pasta de trabalho; desmarcar Habilitar carga) =====
(nome as text) as table =>
let
    Pasta = Excel.Workbook(File.Contents(pArquivoEtapa2), null, true),
    Tabela = Pasta{[Item = nome, Kind = "Table"]}[Data]
in
    Tabela

// ===== dim_destino =====
let
    Fonte = cad_Etapa2("dDestino"),
    Tipos = Table.TransformColumnTypes(Fonte, {{"destino_sk", Int64.Type}, {"latitude", type number},
        {"longitude", type number}}),
    Nomes = Table.RenameColumns(Tipos, {{"estado", "uf"}, {"regiao_geografica", "regiao"}}),
    ComCidadeUF = Table.AddColumn(Nomes, "cidade_uf", each [cidade] & "/" & [uf], type text),
    ComDestino = Table.AddColumn(ComCidadeUF, "destino",
        each [cidade_uf] & " - " & (if [bairro] = null then "(sem bairro)" else [bairro]), type text),
    Final = Table.SelectColumns(ComDestino, {"destino_sk", "destino", "cidade_uf", "bairro", "cidade",
        "uf", "regiao", "latitude", "longitude"})
in
    Final

// ===== dim_hospedagem =====
let
    Fonte = cad_Etapa2("dHospedagem"),
    Nomes = Table.RenameColumns(Fonte, {{"nome_estabelecimento", "hospedagem"},
        {"capacidade_total_uhs", "capacidade_uhs"}, {"capacidade_total_leitos", "capacidade_leitos"}}),
    Tipos = Table.TransformColumnTypes(Nomes, {{"hospedagem_sk", Int64.Type},
        {"capacidade_uhs", Int64.Type}, {"capacidade_leitos", Int64.Type}})
in
    Tipos

// ===== dim_evento =====
let
    Fonte = cad_Etapa2("dEvento"),
    Nomes = Table.RenameColumns(Fonte, {{"nome_evento", "evento"}, {"porte_evento", "porte"}}),
    Porte = Table.TransformColumns(Nomes, {{"porte", each if _ = null then "Não informado" else _, type text}}),
    Ordem = Table.AddColumn(Porte, "ordem_porte", each
        if [porte] = "Pequeno" then 1 else if [porte] = "Médio" then 2
        else if [porte] = "Grande" then 3 else if [porte] = "Mega" then 4 else 5, Int64.Type),
    Tipos = Table.TransformColumnTypes(Ordem, {{"evento_sk", Int64.Type}})
in
    Tipos

// ===== dim_tempo =====
let
    Fonte = cad_Etapa2("dCalendario"),
    Tipos = Table.TransformColumnTypes(Fonte, {{"data", type date}}),
    Nomes = Table.RenameColumns(Tipos, {{"nome_dia_semana", "nome_dia"}, {"estacao_ano", "estacao"}}),
    Tri = Table.TransformColumns(Nomes, {{"trimestre", each "T" & Text.From(_), type text}}),
    AnoMes = Table.AddColumn(Tri, "ano_mes", each Date.ToText([data], [Format = "yyyy-MM", Culture = "en-US"]), type text),
    MesIni = Table.AddColumn(AnoMes, "mes_inicio", each Date.StartOfMonth([data]), type date),
    FimSem = Table.AddColumn(MesIni, "fim_de_semana", each if [flag_fim_de_semana] then "Sim" else "Não", type text),
    Feriado = Table.AddColumn(FimSem, "feriado", each if [flag_feriado] then "Sim" else "Não", type text),
    TipoDia = Table.AddColumn(Feriado, "tipo_dia", each
        if [feriado] = "Sim" then "Feriado" else if [fim_de_semana] = "Sim" then "Fim de semana" else "Dia útil", type text),
    Final = Table.SelectColumns(TipoDia, {"data", "ano", "trimestre", "mes", "nome_mes", "ano_mes", "mes_inicio",
        "dia", "dia_semana", "nome_dia", "fim_de_semana", "feriado", "estacao", "tipo_dia"}),
    Inteiros = Table.TransformColumnTypes(Final, {{"ano", Int64.Type}, {"mes", Int64.Type}, {"dia", Int64.Type},
        {"dia_semana", Int64.Type}})
in
    Inteiros

// ===== fato_evento =====
let
    Fonte = cad_Etapa2("fEventos"),
    Nomes = Table.RenameColumns(Fonte, {{"publico_real_confirmado", "publico"}}),
    Sel = Table.SelectColumns(Nomes, {"id", "data", "destino_sk", "evento_sk", "publico"}),
    Tipos = Table.TransformColumnTypes(Sel, {{"id", Int64.Type}, {"data", type date}, {"destino_sk", Int64.Type},
        {"evento_sk", Int64.Type}, {"publico", Int64.Type}})
in
    Tipos

// ===== fato_avaliacao =====
let
    Fonte = cad_Etapa2("fAvaliacoes"),
    Nomes = Table.RenameColumns(Fonte, {{"nota_geral", "nota"}}),
    Sel = Table.SelectColumns(Nomes, {"id", "data", "destino_sk", "hospedagem_sk", "nota"}),
    Tipos = Table.TransformColumnTypes(Sel, {{"id", Int64.Type}, {"data", type date}, {"destino_sk", Int64.Type},
        {"hospedagem_sk", Int64.Type}, {"nota", type number}})
in
    Tipos

// ===== fato_ocupacao =====
let
    Fonte = cad_Etapa2("fOcupacao"),
    Nomes = Table.RenameColumns(Fonte, {{"total_hospedes_checkin", "hospedes_checkin"}}),
    Tipos = Table.TransformColumnTypes(Nomes, {{"id", Int64.Type}, {"data", type date}, {"destino_sk", Int64.Type},
        {"hospedagem_sk", Int64.Type}, {"quartos_disponiveis", Int64.Type}, {"quartos_ocupados", Int64.Type},
        {"hospedes_checkin", Int64.Type}}),
    // regra que, no caminho oficial, vem pronta da view: taxa do registro
    Taxa = Table.AddColumn(Tipos, "taxa_ocupacao",
        each Number.Round([quartos_ocupados] / [quartos_disponiveis], 4), type number),
    // agenda: maior porte de evento por destino e dia (mesma regra da view fato_ocupacao)
    Eventos = Table.NestedJoin(fato_evento, {"evento_sk"}, dim_evento, {"evento_sk"}, "E", JoinKind.LeftOuter),
    ComPorte = Table.ExpandTableColumn(Eventos, "E", {"porte"}),
    Nivel = Table.AddColumn(ComPorte, "nivel", each
        if [porte] = "Pequeno" then 1 else if [porte] = "Médio" then 2
        else if [porte] = "Grande" then 3 else if [porte] = "Mega" then 4 else 0, Int64.Type),
    Agenda = Table.Group(Nivel, {"destino_sk", "data"}, {{"nivel", each List.Max([nivel]), Int64.Type}}),
    ComAgenda = Table.NestedJoin(Taxa, {"destino_sk", "data"}, Agenda, {"destino_sk", "data"}, "A", JoinKind.LeftOuter),
    Expandido = Table.ExpandTableColumn(ComAgenda, "A", {"nivel"}),
    Situacao = Table.AddColumn(Expandido, "situacao_evento",
        each if [nivel] = null then "Sem evento" else "Com evento", type text),
    Porte = Table.AddColumn(Situacao, "porte_evento_dia", each
        if [nivel] = null then "Sem evento" else if [nivel] = 4 then "Mega" else if [nivel] = 3 then "Grande"
        else if [nivel] = 2 then "Médio" else if [nivel] = 1 then "Pequeno" else "Não informado", type text),
    Ordem = Table.AddColumn(Porte, "ordem_porte_dia", each
        if [nivel] = null then 0 else if [nivel] = 0 then 5 else [nivel], Int64.Type),
    Final = Table.SelectColumns(Ordem, {"id", "data", "destino_sk", "hospedagem_sk", "quartos_disponiveis",
        "quartos_ocupados", "hospedes_checkin", "taxa_ocupacao", "situacao_evento", "porte_evento_dia",
        "ordem_porte_dia"})
in
    Final
