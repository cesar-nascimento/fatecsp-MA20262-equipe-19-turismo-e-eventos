# 03-api-web — APIs externas (Equipe 19 · Turismo e Eventos)

> **Opcional.** O professor retirou a obrigatoriedade das APIs. O banco (`02-bancodedados-sql`) e o painel
> (`04-powerbi-dashboard`) refeitos **não dependem desta pasta**. Ela foi mantida como estava; só os scripts de
> `sql_clima/` foram ajustados aos nomes do banco refeito (`calendario`, `dim_destino.uf`, `dim_evento.evento`).

Enriquece o modelo com **dados externos**, como a Proposta Técnica prometeu (item 3.3):

| API | Para quê | Chave? |
|---|---|---|
| **Open-Meteo** (histórico) | Temperatura máxima/mínima e chuva por cidade e dia: responde "o clima muda a ocupação?" | Não precisa |
| **IBGE Localidades** | Código oficial do município, para padronizar e conferir as 108 cidades da `dDestino` | Não precisa |
| **BrasilAPI Feriados** (opcional) | Feriados nacionais, para conferir `dCalendario[flag_feriado]` | Não precisa |

## Atenção ao limite da Open-Meteo (leia antes de rodar)
O plano gratuito conta **1 chamada a cada 2 semanas de dados por local**. Nosso período tem 731 dias,
então **cada cidade custa cerca de 52 chamadas**, e as 108 cidades custam **cerca de 5.600**.
Os limites são **600 por minuto, 5.000 por hora e 10.000 por dia** (open-meteo.com/en/pricing).

Por isso o código:
- espera **40 segundos** entre uma cidade e outra (`pEsperaSegundos`): a carga completa leva **cerca de 75 minutos**;
- começa com **2 cidades** (`pMaxCidades = 2`) para testar sem gastar a cota;
- carrega o clima **uma vez numa aba** e as conferências leem a aba (`tb_dClima`), sem chamar a API de novo.

Se rodar a carga completa duas vezes no mesmo dia, a API recusa (cota diária). Nesse caso, espere até o dia seguinte.

## Arquivos
| Arquivo | Conteúdo |
|---|---|
| `consultas_m/*.pq` | Uma consulta Power Query (M) por arquivo. `_TODAS_AS_CONSULTAS_API.txt` junta todas, na ordem de criação |
| `dax_clima.dax` | Coluna calculada `ChaveClima`, relacionamento e medidas de clima |
| `sql_clima/` | Tabela `clima_diario` e consultas C8–C10 para levar o clima ao banco SQL |
| `exemplo_formato_open_meteo.json`, `exemplo_formato_ibge.json` | **Só mostram o formato** das respostas. Os valores são ilustrativos, não são dados reais |

## Passo a passo (no `Turismo_03_PowerPivot.xlsx`, que já tem `dDestino`, `fnChave`, `pDataInicio`, `pDataFim`)
1. **Dados > Obter Dados > Iniciar o Editor do Power Query.**
2. **Arquivo > Opções e configurações > Opções de consulta > Segurança de Dados**: marque *Ignorar os níveis de Privacidade* (evita o erro `Formula.Firewall`).
3. Crie as consultas **nesta ordem** (Página Inicial > Nova Fonte > Outras Fontes > Consulta Nula > Editor Avançado; cole o código e dê o nome do arquivo):
   `pEsperaSegundos`, `pMaxCidades`, `dCidade`, `fnClima`, `dClima`, `dMunicipioIBGE`, `dCidadeIBGE`.
4. **Teste com 2 cidades:** com `pMaxCidades = 2`, `dClima` deve mostrar 1.462 linhas (2 × 731).
5. **Carga final:** mude `pMaxCidades` para **108**. Em `dClima`: **Fechar e Carregar Para > Tabela** numa aba nova (a tabela se chamará `dClima`). Aguarde cerca de 75 minutos.
6. Depois de carregar: **Dados > Consultas e Conexões > dClima > Propriedades** e **desmarque** "Atualizar esta conexão em Atualizar Tudo". Assim ninguém gasta a cota sem querer.
7. Crie `tb_dClima`, `Conf_Clima` e (opcional) `lst_FeriadosAPI`, `Conf_Feriados`, `exp_clima_sql`. Carregue `Conf_Clima` numa aba.
8. Selecione a tabela `dClima` da aba e use **Power Pivot > Adicionar ao Modelo de Dados** (o mesmo jeito das outras tabelas deste arquivo).
9. No Power Pivot, crie a coluna `ChaveClima` em `fOcupacao` e o relacionamento `fOcupacao[ChaveClima]` → `dClima[ChaveClima]` (veja `dax_clima.dax`).
10. Crie as medidas de clima e confira a ocupação por `dClima[FaixaTermica]`.

## Conferências esperadas
| Conferência | Esperado |
|---|---|
| `dCidade` | 108 cidades |
| `dClima` (carga final) | 78.948 linhas (108 × 731 dias) |
| `Conf_Clima` | 108 linhas com `Status = OK` |
| Linhas de `fOcupacao` sem clima | 0 (as 64.162 devem achar clima) |
| `dCidadeIBGE` | Cada cidade com `Situacao = Encontrado`. Se alguma ficar "Não encontrado no IBGE", corrija o nome em `DeParaValores` |

## Regras
- **FaixaTermica**: as mesmas da Seção 5.1 do Projeto Modelo, pela temperatura máxima: 1-Fresco (abaixo de 22 °C), 2-Ameno (22 a 25,9 °C), 3-Quente (26 a 29,9 °C), 4-Muito quente (30 °C ou mais).
- **CondicaoChuva** (definida pela equipe): 0 mm sem chuva; menos de 5 mm fraca; 5 a 19,9 mm moderada; 20 mm ou mais forte.
- A coordenada de cada cidade é a **média** das coordenadas dos seus destinos/bairros.
- **Hipótese que o painel vai confirmar ou refutar:** em destinos de praia, dias mais quentes e sem chuva têm ocupação maior. O resultado só existe depois da carga.

## Avisos
- Neste pacote **as APIs não foram chamadas**: o ambiente em que o código foi escrito não tem acesso a elas. A primeira execução no Excel é o teste.
- No Power BI, **não** atualize a consulta `dClima` de novo: importe a tabela já carregada (veja o roteiro do Power BI).
