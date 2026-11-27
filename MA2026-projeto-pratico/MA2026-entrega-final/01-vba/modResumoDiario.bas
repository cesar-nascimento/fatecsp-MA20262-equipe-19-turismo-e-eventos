Attribute VB_Name = "modResumoDiario"
Option Explicit
'==============================================================================
' Projeto Evolutivo de Dados - Equipe 19 - Turismo e Eventos
' Microinformática Aplicada (ILP590) - FATEC SP - Prof. Veríssimo
' Etapa VBA: macro GerarResumoDiario
'
' O QUE FAZ
'   1. Pede uma data (InputBox) e valida se existem registros de ocupação nela.
'   2. Cria (ou recria) a aba Resumo_dd-mm-aaaa.
'   3. Escreve os indicadores do dia: quartos, taxa de ocupação, eventos, nota,
'      tipo do dia (feriado, fim de semana ou dia útil) e estação do ano.
'   4. Lista o top 3 de cidades por taxa de ocupação no dia.
'   5. Lista os eventos do dia (nome, cidade, público confirmado).
'   6. Lista todas as cidades do dia e pinta de vermelho as que estão abaixo
'      de 90% da própria taxa histórica (2024-2025).
'   7. Opcional: exporta a aba em PDF na pasta relatorios\ ao lado do arquivo.
'
' ONDE RODAR
'   No arquivo Turismo_04_VBA.xlsm (cópia do Turismo_03_PowerPivot.xlsx salva
'   como "Pasta de Trabalho Habilitada para Macro"). As abas fOcupacao, fEventos,
'   fAvaliacoes, dDestino, dEvento e dCalendario precisam existir com os nomes originais.
'   Funciona no Excel para Windows (usa Scripting.Dictionary).
'
' COMO USAR
'   Alt+F11 > Arquivo > Importar Arquivo > modResumoDiario.bas
'   Rode CriarPainel uma vez (cria a aba Painel com o botão) e clique no botão.
'==============================================================================

Private Const LIMITE_ALERTA As Double = 0.9        ' 90% da taxa histórica da cidade
Private Const PASTA_RELATORIOS As String = "relatorios"
Private Const DATA_MIN As Date = #1/1/2024#
Private Const DATA_MAX As Date = #12/31/2025#

'------------------------------------------------------------------------------
' Cria a aba Painel com o botão que chama a macro principal
'------------------------------------------------------------------------------
Public Sub CriarPainel()
    Dim ws As Worksheet, btn As Object
    On Error Resume Next
    Set ws = ThisWorkbook.Worksheets("Painel")
    On Error GoTo 0
    If ws Is Nothing Then
        Set ws = ThisWorkbook.Worksheets.Add(Before:=ThisWorkbook.Worksheets(1))
        ws.Name = "Painel"
    End If
    ws.Cells.Clear
    ws.Range("B2").Value = "Turismo e Eventos - Painel de automação"
    ws.Range("B2").Font.Bold = True
    ws.Range("B2").Font.Size = 16
    ws.Range("B3").Value = "Clique no botão para gerar o resumo de um dia (aba Resumo_dd-mm-aaaa e PDF em relatorios\)."
    Do While ws.Buttons.Count > 0
        ws.Buttons(1).Delete
    Loop
    Set btn = ws.Buttons.Add(ws.Range("B5").Left, ws.Range("B5").Top, 220, 36)
    btn.Caption = "Gerar resumo diário"
    btn.OnAction = "GerarResumoDiario"
    ws.Activate
End Sub

'------------------------------------------------------------------------------
' Macro principal
'------------------------------------------------------------------------------
Public Sub GerarResumoDiario()
    Dim texto As String, dataRef As Date, nomeAba As String
    Dim vO As Variant, vE As Variant, vA As Variant, vD As Variant, vV As Variant
    Dim cOData As Long, cODest As Long, cODisp As Long, cOOcup As Long
    Dim cEData As Long, cEDest As Long, cEEvt As Long, cEPub As Long
    Dim cAData As Long, cANota As Long
    Dim cDSk As Long, cDCid As Long, cDUf As Long, cVSk As Long, cVNome As Long
    Dim vC As Variant, cCData As Long, cCFer As Long, cCFds As Long, cCEst As Long
    Dim tipoDia As String, estacao As String
    Dim mapDest As Object, mapEvt As Object
    Dim hOc As Object, hDi As Object, dOc As Object, dDi As Object, dEvCid As Object
    Dim i As Long, k As String, serie As Long
    Dim totOc As Double, totDi As Double, totHistOc As Double, totHistDi As Double
    Dim somaNota As Double, qtdNota As Long, qtdEv As Long, pubEv As Double
    Dim ws As Worksheet, achou As Boolean

    On Error GoTo Falha

    texto = InputBox("Digite a data do resumo (dd/mm/aaaa)." & vbCrLf & _
                     "Período disponível: 01/01/2024 a 31/12/2025.", _
                     "Resumo diário de turismo", "01/03/2025")
    If Len(Trim$(texto)) = 0 Then Exit Sub
    If Not IsDate(texto) Then
        MsgBox "Data inválida: " & texto & vbCrLf & "Use o formato dd/mm/aaaa.", vbExclamation, "Resumo diário"
        Exit Sub
    End If
    dataRef = CDate(texto)
    If dataRef < DATA_MIN Or dataRef > DATA_MAX Then
        MsgBox "A base cobre apenas 01/01/2024 a 31/12/2025.", vbExclamation, "Resumo diário"
        Exit Sub
    End If
    serie = CLng(dataRef)

    Application.ScreenUpdating = False
    Application.StatusBar = "Lendo as tabelas..."

    vO = LerAba("fOcupacao"):  vE = LerAba("fEventos"):  vA = LerAba("fAvaliacoes")
    vD = LerAba("dDestino"):   vV = LerAba("dEvento"):   vC = LerAba("dCalendario")

    cOData = ColunaPorNome(vO, "data"):               cODest = ColunaPorNome(vO, "destino_sk")
    cODisp = ColunaPorNome(vO, "quartos_disponiveis"): cOOcup = ColunaPorNome(vO, "quartos_ocupados")
    cEData = ColunaPorNome(vE, "data"):               cEDest = ColunaPorNome(vE, "destino_sk")
    cEEvt = ColunaPorNome(vE, "evento_sk"):           cEPub = ColunaPorNome(vE, "publico_real_confirmado")
    cAData = ColunaPorNome(vA, "data"):               cANota = ColunaPorNome(vA, "nota_geral")
    cDSk = ColunaPorNome(vD, "destino_sk"):           cDCid = ColunaPorNome(vD, "cidade"):  cDUf = ColunaPorNome(vD, "estado")
    cVSk = ColunaPorNome(vV, "evento_sk"):            cVNome = ColunaPorNome(vV, "nome_evento")
    cCData = ColunaPorNome(vC, "data"):               cCFer = ColunaPorNome(vC, "flag_feriado")
    cCFds = ColunaPorNome(vC, "flag_fim_de_semana"):  cCEst = ColunaPorNome(vC, "estacao_ano")

    Set mapDest = CreateObject("Scripting.Dictionary")
    Set mapEvt = CreateObject("Scripting.Dictionary")
    Set hOc = CreateObject("Scripting.Dictionary"): Set hDi = CreateObject("Scripting.Dictionary")
    Set dOc = CreateObject("Scripting.Dictionary"): Set dDi = CreateObject("Scripting.Dictionary")
    Set dEvCid = CreateObject("Scripting.Dictionary")

    For i = 2 To UBound(vD, 1)
        mapDest(CStr(CLng(Num(vD(i, cDSk))))) = Trim$(CStr(vD(i, cDCid))) & " / " & Trim$(CStr(vD(i, cDUf)))
    Next i
    For i = 2 To UBound(vV, 1)
        mapEvt(CStr(CLng(Num(vV(i, cVSk))))) = Trim$(CStr(vV(i, cVNome)))
    Next i

    ' --- ocupação: histórico por cidade e valores do dia -----------------------
    Application.StatusBar = "Calculando a ocupação..."
    For i = 2 To UBound(vO, 1)
        k = NomeCidade(mapDest, vO(i, cODest))
        Somar hOc, k, Num(vO(i, cOOcup))
        Somar hDi, k, Num(vO(i, cODisp))
        totHistOc = totHistOc + Num(vO(i, cOOcup))
        totHistDi = totHistDi + Num(vO(i, cODisp))
        If SerieData(vO(i, cOData)) = serie Then
            achou = True
            Somar dOc, k, Num(vO(i, cOOcup))
            Somar dDi, k, Num(vO(i, cODisp))
            totOc = totOc + Num(vO(i, cOOcup))
            totDi = totDi + Num(vO(i, cODisp))
        End If
    Next i

    If Not achou Or totDi <= 0 Then
        Application.StatusBar = False
        Application.ScreenUpdating = True
        MsgBox "Não há registros de ocupação em " & Format(dataRef, "dd/mm/yyyy") & ".", vbInformation, "Resumo diário"
        Exit Sub
    End If

    ' --- tipo do dia e estação (dCalendario) -----------------------------------
    tipoDia = "(data fora do calendário)": estacao = "-"
    For i = 2 To UBound(vC, 1)
        If SerieData(vC(i, cCData)) = serie Then
            If Verdadeiro(vC(i, cCFer)) Then
                tipoDia = "Feriado"
            ElseIf Verdadeiro(vC(i, cCFds)) Then
                tipoDia = "Fim de semana"
            Else
                tipoDia = "Dia útil"
            End If
            estacao = Trim$(CStr(vC(i, cCEst)))
            Exit For
        End If
    Next i

    ' --- avaliações do dia (ignora nota 0, inválida na origem) -----------------
    For i = 2 To UBound(vA, 1)
        If SerieData(vA(i, cAData)) = serie Then
            If Num(vA(i, cANota)) > 0 Then
                somaNota = somaNota + Num(vA(i, cANota))
                qtdNota = qtdNota + 1
            End If
        End If
    Next i

    ' --- eventos do dia ---------------------------------------------------------
    Dim evNome() As String, evCid() As String, evPub() As Double
    ReDim evNome(1 To 1): ReDim evCid(1 To 1): ReDim evPub(1 To 1)
    For i = 2 To UBound(vE, 1)
        If SerieData(vE(i, cEData)) = serie Then
            qtdEv = qtdEv + 1
            ReDim Preserve evNome(1 To qtdEv): ReDim Preserve evCid(1 To qtdEv): ReDim Preserve evPub(1 To qtdEv)
            evNome(qtdEv) = NomeEvento(mapEvt, vE(i, cEEvt))
            evCid(qtdEv) = NomeCidade(mapDest, vE(i, cEDest))
            evPub(qtdEv) = Num(vE(i, cEPub))
            pubEv = pubEv + evPub(qtdEv)
            If dEvCid.Exists(evCid(qtdEv)) Then
                dEvCid(evCid(qtdEv)) = dEvCid(evCid(qtdEv)) & "; " & evNome(qtdEv)
            Else
                dEvCid.Add evCid(qtdEv), evNome(qtdEv)
            End If
        End If
    Next i

    ' --- ordenar cidades do dia por taxa (decrescente) --------------------------
    Dim chaves As Variant, n As Long, j As Long
    Dim cid() As String, tx() As Double
    chaves = dDi.Keys
    n = dDi.Count
    ReDim cid(1 To n): ReDim tx(1 To n)
    For i = 1 To n
        cid(i) = CStr(chaves(i - 1))
        If dDi(cid(i)) > 0 Then tx(i) = dOc(cid(i)) / dDi(cid(i)) Else tx(i) = 0
    Next i
    Dim tmpC As String, tmpT As Double
    For i = 2 To n
        tmpC = cid(i): tmpT = tx(i): j = i - 1
        Do While j >= 1
            If tx(j) >= tmpT Then Exit Do
            cid(j + 1) = cid(j): tx(j + 1) = tx(j): j = j - 1
        Loop
        cid(j + 1) = tmpC: tx(j + 1) = tmpT
    Next i

    ' --- criar a aba -------------------------------------------------------------
    nomeAba = "Resumo_" & Format(dataRef, "dd-mm-yyyy")
    Application.DisplayAlerts = False
    On Error Resume Next
    ThisWorkbook.Worksheets(nomeAba).Delete
    On Error GoTo Falha
    Application.DisplayAlerts = True
    Set ws = ThisWorkbook.Worksheets.Add(After:=ThisWorkbook.Worksheets(ThisWorkbook.Worksheets.Count))
    ws.Name = nomeAba
    ActiveWindow.DisplayGridlines = False

    Dim r As Long, taxaDia As Double, taxaHist As Double
    taxaDia = totOc / totDi
    If totHistDi > 0 Then taxaHist = totHistOc / totHistDi

    ws.Range("A1").Value = "Resumo diário de turismo - " & Format(dataRef, "dd/mm/yyyy")
    ws.Range("A1").Font.Bold = True: ws.Range("A1").Font.Size = 16
    ws.Range("A2").Value = "Equipe 19 - Turismo e Eventos | Fonte: fOcupacao, fEventos, fAvaliacoes (dados tratados no Power Query)"
    ws.Range("A2").Font.Italic = True

    r = 4
    ws.Cells(r, 1).Value = "Indicadores do dia": EstiloTitulo ws.Range(ws.Cells(r, 1), ws.Cells(r, 2))
    r = r + 1: ws.Cells(r, 1).Value = "Quartos disponíveis":        ws.Cells(r, 2).Value = totDi
    r = r + 1: ws.Cells(r, 1).Value = "Quartos ocupados":           ws.Cells(r, 2).Value = totOc
    r = r + 1: ws.Cells(r, 1).Value = "Taxa de ocupação do dia":    ws.Cells(r, 2).Value = taxaDia
    ws.Cells(r, 2).NumberFormat = "0.0%"
    r = r + 1: ws.Cells(r, 1).Value = "Taxa histórica (2024-2025)": ws.Cells(r, 2).Value = taxaHist
    ws.Cells(r, 2).NumberFormat = "0.0%"
    r = r + 1: ws.Cells(r, 1).Value = "Cidades com registro no dia": ws.Cells(r, 2).Value = n
    r = r + 1: ws.Cells(r, 1).Value = "Eventos no dia":             ws.Cells(r, 2).Value = qtdEv
    r = r + 1: ws.Cells(r, 1).Value = "Público confirmado dos eventos": ws.Cells(r, 2).Value = pubEv
    r = r + 1: ws.Cells(r, 1).Value = "Nota média das avaliações do dia"
    If qtdNota > 0 Then
        ws.Cells(r, 2).Value = somaNota / qtdNota: ws.Cells(r, 2).NumberFormat = "0.00"
    Else
        ws.Cells(r, 2).Value = "sem avaliações"
    End If
    r = r + 1: ws.Cells(r, 1).Value = "Tipo do dia":                ws.Cells(r, 2).Value = tipoDia
    r = r + 1: ws.Cells(r, 1).Value = "Estação do ano":             ws.Cells(r, 2).Value = estacao
    ws.Range(ws.Cells(5, 2), ws.Cells(r, 2)).HorizontalAlignment = xlRight
    ws.Range(ws.Cells(5, 2), ws.Cells(r, 2)).Font.Bold = True
    ws.Range("B5:B6,B9:B11").NumberFormat = "#,##0"

    ' top 3
    r = r + 2
    ws.Cells(r, 1).Value = "Top 3 cidades por ocupação no dia": EstiloTitulo ws.Range(ws.Cells(r, 1), ws.Cells(r, 4))
    r = r + 1
    ws.Cells(r, 1).Value = "Posição": ws.Cells(r, 2).Value = "Cidade / UF": ws.Cells(r, 3).Value = "Taxa do dia": ws.Cells(r, 4).Value = "Quartos ocupados"
    EstiloCabecalho ws.Range(ws.Cells(r, 1), ws.Cells(r, 4))
    For i = 1 To 3
        If i <= n Then
            r = r + 1
            ws.Cells(r, 1).Value = i & "º": ws.Cells(r, 2).Value = cid(i)
            ws.Cells(r, 3).Value = tx(i): ws.Cells(r, 3).NumberFormat = "0.0%"
            ws.Cells(r, 4).Value = dOc(cid(i)): ws.Cells(r, 4).NumberFormat = "#,##0"
        End If
    Next i

    ' eventos
    r = r + 2
    ws.Cells(r, 1).Value = "Eventos do dia": EstiloTitulo ws.Range(ws.Cells(r, 1), ws.Cells(r, 4))
    If qtdEv = 0 Then
        r = r + 1: ws.Cells(r, 1).Value = "Nenhum evento registrado nesta data."
    Else
        r = r + 1
        ws.Cells(r, 1).Value = "Evento": ws.Cells(r, 2).Value = "Cidade / UF": ws.Cells(r, 3).Value = "Público confirmado"
        EstiloCabecalho ws.Range(ws.Cells(r, 1), ws.Cells(r, 3))
        For i = 1 To qtdEv
            r = r + 1
            ws.Cells(r, 1).Value = evNome(i): ws.Cells(r, 2).Value = evCid(i)
            ws.Cells(r, 3).Value = evPub(i): ws.Cells(r, 3).NumberFormat = "#,##0"
        Next i
    End If

    ' cidades
    r = r + 2
    ws.Cells(r, 1).Value = "Ocupação por cidade (vermelho = abaixo de 90% da taxa histórica da cidade)"
    EstiloTitulo ws.Range(ws.Cells(r, 1), ws.Cells(r, 7))
    r = r + 1
    ws.Cells(r, 1).Value = "Cidade / UF": ws.Cells(r, 2).Value = "Quartos disponíveis": ws.Cells(r, 3).Value = "Quartos ocupados"
    ws.Cells(r, 4).Value = "Taxa do dia": ws.Cells(r, 5).Value = "Taxa histórica": ws.Cells(r, 6).Value = "Dia / histórica"
    ws.Cells(r, 7).Value = "Eventos no dia"
    EstiloCabecalho ws.Range(ws.Cells(r, 1), ws.Cells(r, 7))
    Dim hist As Double, qtdAlerta As Long
    For i = 1 To n
        r = r + 1
        If hDi(cid(i)) > 0 Then hist = hOc(cid(i)) / hDi(cid(i)) Else hist = 0
        ws.Cells(r, 1).Value = cid(i)
        ws.Cells(r, 2).Value = dDi(cid(i)): ws.Cells(r, 2).NumberFormat = "#,##0"
        ws.Cells(r, 3).Value = dOc(cid(i)): ws.Cells(r, 3).NumberFormat = "#,##0"
        ws.Cells(r, 4).Value = tx(i): ws.Cells(r, 4).NumberFormat = "0.0%"
        ws.Cells(r, 5).Value = hist: ws.Cells(r, 5).NumberFormat = "0.0%"
        If hist > 0 Then ws.Cells(r, 6).Value = tx(i) / hist
        ws.Cells(r, 6).NumberFormat = "0%"
        If dEvCid.Exists(cid(i)) Then ws.Cells(r, 7).Value = dEvCid(cid(i))
        If hist > 0 And tx(i) < LIMITE_ALERTA * hist Then
            ws.Range(ws.Cells(r, 1), ws.Cells(r, 7)).Interior.Color = RGB(255, 199, 206)
            ws.Range(ws.Cells(r, 1), ws.Cells(r, 7)).Font.Color = RGB(156, 0, 6)
            qtdAlerta = qtdAlerta + 1
        End If
    Next i
    r = r + 2
    ws.Cells(r, 1).Value = qtdAlerta & " de " & n & " cidades abaixo de 90% da taxa histórica."
    ws.Cells(r, 1).Font.Italic = True

    ws.Columns("A").ColumnWidth = 42: ws.Columns("B").ColumnWidth = 24
    ws.Columns("C:F").ColumnWidth = 18: ws.Columns("G").ColumnWidth = 48
    ws.Range("A1").Select

    ' --- PDF opcional --------------------------------------------------------------
    Application.StatusBar = False
    Application.ScreenUpdating = True
    If MsgBox("Resumo criado na aba " & nomeAba & "." & vbCrLf & "Exportar também em PDF para a pasta " & PASTA_RELATORIOS & "?", _
              vbYesNo + vbQuestion, "Resumo diário") = vbYes Then
        ExportarPdf ws, nomeAba
    End If
    Exit Sub

Falha:
    Application.DisplayAlerts = True
    Application.StatusBar = False
    Application.ScreenUpdating = True
    MsgBox "Não foi possível gerar o resumo." & vbCrLf & Err.Description, vbCritical, "Resumo diário"
End Sub

'------------------------------------------------------------------------------
' Exporta a aba em PDF para <pasta do arquivo>\relatorios\
'------------------------------------------------------------------------------
Private Sub ExportarPdf(ws As Worksheet, nomeAba As String)
    Dim pasta As String, arq As String
    If Len(ThisWorkbook.Path) = 0 Then
        MsgBox "Salve o arquivo antes de exportar o PDF.", vbExclamation, "Resumo diário"
        Exit Sub
    End If
    pasta = ThisWorkbook.Path & "\" & PASTA_RELATORIOS
    If Len(Dir(pasta, vbDirectory)) = 0 Then MkDir pasta
    arq = pasta & "\" & nomeAba & ".pdf"
    On Error Resume Next
    With ws.PageSetup
        .Orientation = xlLandscape
        .Zoom = False
        .FitToPagesWide = 1
        .FitToPagesTall = False
    End With
    On Error GoTo 0
    ws.ExportAsFixedFormat Type:=xlTypePDF, Filename:=arq, Quality:=xlQualityStandard, _
        IncludeDocProperties:=True, IgnorePrintAreas:=False, OpenAfterPublish:=False
    MsgBox "PDF salvo em:" & vbCrLf & arq, vbInformation, "Resumo diário"
End Sub

'------------------------------------------------------------------------------
' Funções auxiliares
'------------------------------------------------------------------------------
Private Function LerAba(nome As String) As Variant
    Dim ws As Worksheet
    On Error Resume Next
    Set ws = ThisWorkbook.Worksheets(nome)
    On Error GoTo 0
    If ws Is Nothing Then Err.Raise vbObjectError + 513, , "A aba '" & nome & "' não foi encontrada."
    LerAba = ws.Range("A1").CurrentRegion.Value
End Function

Private Function ColunaPorNome(dados As Variant, nome As String) As Long
    Dim c As Long
    For c = 1 To UBound(dados, 2)
        If LCase$(Trim$(CStr(dados(1, c)))) = LCase$(nome) Then
            ColunaPorNome = c
            Exit Function
        End If
    Next c
    Err.Raise vbObjectError + 514, , "Coluna '" & nome & "' não encontrada."
End Function

Private Function Num(x As Variant) As Double
    If IsError(x) Then
        Num = 0
    ElseIf IsNumeric(x) Then
        Num = CDbl(x)
    Else
        Num = 0
    End If
End Function

Private Function Verdadeiro(x As Variant) As Boolean
    If IsError(x) Or IsEmpty(x) Then
        Verdadeiro = False
    ElseIf VarType(x) = vbBoolean Then
        Verdadeiro = x
    ElseIf IsNumeric(x) Then
        Verdadeiro = (CDbl(x) <> 0)
    Else
        Select Case UCase$(Trim$(CStr(x)))
            Case "VERDADEIRO", "TRUE", "SIM", "S"
                Verdadeiro = True
            Case Else
                Verdadeiro = False
        End Select
    End If
End Function

Private Function SerieData(x As Variant) As Long
    If IsError(x) Then
        SerieData = 0
    ElseIf IsDate(x) Then
        SerieData = CLng(CDate(x))
    ElseIf IsNumeric(x) Then
        SerieData = CLng(x)
    Else
        SerieData = 0
    End If
End Function

Private Function NomeCidade(mapa As Object, sk As Variant) As String
    Dim k As String
    k = CStr(CLng(Num(sk)))
    If mapa.Exists(k) Then NomeCidade = mapa(k) Else NomeCidade = "(destino " & k & " não cadastrado)"
End Function

Private Function NomeEvento(mapa As Object, sk As Variant) As String
    Dim k As String
    k = CStr(CLng(Num(sk)))
    If mapa.Exists(k) Then NomeEvento = mapa(k) Else NomeEvento = "(evento " & k & " não cadastrado)"
End Function

Private Sub Somar(d As Object, chave As String, valor As Double)
    If d.Exists(chave) Then
        d(chave) = d(chave) + valor
    Else
        d.Add chave, valor
    End If
End Sub

Private Sub EstiloTitulo(rng As Range)
    rng.Font.Bold = True
    rng.Font.Size = 12
    rng.Font.Color = RGB(31, 78, 121)
    rng.Borders(xlEdgeBottom).LineStyle = xlContinuous
End Sub

Private Sub EstiloCabecalho(rng As Range)
    rng.Font.Bold = True
    rng.Font.Color = RGB(255, 255, 255)
    rng.Interior.Color = RGB(31, 78, 121)
    rng.HorizontalAlignment = xlCenter
    rng.WrapText = True
End Sub
