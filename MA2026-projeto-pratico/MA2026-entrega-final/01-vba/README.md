# 01-vba — Automação VBA (Equipe 19 · Turismo e Eventos)

Macro **GerarResumoDiario**: o gerente informa uma data e a macro monta, sozinha, o resumo do dia
(o mesmo trabalho que hoje seria feito à mão). Segue o desenho da macro do Projeto Modelo CaféData,
com as regras do nosso tema.

| Arquivo | Para quê |
|---|---|
| `modResumoDiario.bas` | Módulo VBA pronto para importar (macros `CriarPainel` e `GerarResumoDiario`) |
| `relatorios/Resumo_01-03-2025_EXEMPLO.pdf` | Relatório de exemplo (gabarito) calculado do `turismo.db` |

## O que a macro faz
1. Pede a data (`InputBox`) e valida o formato e o período (01/01/2024 a 31/12/2025).
2. Confere se há registros de ocupação nela. Se não houver, avisa e para.
3. Cria (ou recria) a aba `Resumo_dd-mm-aaaa`.
4. Escreve os indicadores: quartos disponíveis e ocupados, taxa do dia, taxa histórica, cidades, eventos, público, nota média, tipo do dia (feriado, fim de semana ou dia útil) e estação do ano.
5. Lista o **top 3 de cidades** por taxa de ocupação no dia.
6. Lista os **eventos do dia** (nome, cidade, público confirmado).
7. Lista todas as cidades e **pinta de vermelho** as que ficaram abaixo de **90% da própria taxa histórica** (2024–2025).
8. Opcional: exporta a aba em PDF para a pasta `relatorios\`, ao lado do arquivo.

Equivalências com o CaféData: top 3 produtos → top 3 cidades; % bebidas frias → tipo do dia e eventos (o fator externo do nosso tema).
Regra do vermelho (equivale à "meta diária" do CaféData, porque nossa base não tem metas): taxa do dia da cidade < 0,9 × taxa histórica da mesma cidade.
A taxa é sempre `SUM(ocupados) / SUM(disponíveis)`, nunca a média das taxas.
Notas 0,00 são ignoradas (inválidas na origem, como na medida `Nota Média Válida`).

## Passo a passo (Excel para Windows)
1. Abra `MA2026-entrega-parcial/03-powerpivot/Turismo_03_PowerPivot.xlsx` e use **Arquivo > Salvar como** com o nome
   `Turismo_04_VBA.xlsm`, tipo **Pasta de Trabalho Habilitada para Macro**, dentro da pasta `01-vba`.
2. `Alt + F11` para abrir o editor VBA.
3. **Arquivo > Importar Arquivo...** e escolha `modResumoDiario.bas`.
4. No editor, **Executar > Executar Sub** e rode `CriarPainel` (cria a aba `Painel` com o botão **Gerar resumo diário**).
5. Volte ao Excel, clique no botão, digite `01/03/2025` e responda **Sim** para exportar o PDF.
6. Compare com `relatorios/Resumo_01-03-2025_EXEMPLO.pdf`. Devem bater:

| Indicador (01/03/2025) | Valor esperado |
|---|---|
| Quartos disponíveis / ocupados | 7.786 / 4.790 |
| Taxa de ocupação do dia | 61,5% |
| Cidades com registro | 56 |
| Eventos / público confirmado | 4 / 2.727.961 |
| Nota média do dia | 3,89 (14 avaliações) |
| Tipo do dia / estação | Fim de semana / Verão |
| Cidades em vermelho | 22 de 56 |

## Se algo der errado
| Mensagem | Causa e solução |
|---|---|
| "A aba 'fOcupacao' não foi encontrada" | O arquivo não é o Power Pivot da equipe. Use a cópia do `Turismo_03_PowerPivot.xlsx`. |
| "Coluna '...' não encontrada" | Alguém renomeou uma coluna. Os nomes usados estão no cabeçalho do módulo. |
| Macro bloqueada | Em **Arquivo > Opções > Central de Confiabilidade**, habilite macros ou salve numa pasta confiável. |
| `Scripting.Dictionary` não funciona | Só roda no Excel para Windows (não no Mac nem no Excel online). |

> Aviso: a macro foi escrita e revisada, mas **não foi executada no Excel** durante a produção deste pacote.
> Rode uma vez e confira com o relatório de exemplo antes da entrega.
