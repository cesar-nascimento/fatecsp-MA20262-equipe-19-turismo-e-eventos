# 🏖️ Turismo e Eventos: Ocupação, Sazonalidade e Avaliações

![Status](https://img.shields.io/badge/Status-Em%20Desenvolvimento-blue)
![Instituição](https://img.shields.io/badge/Institui%C3%A7%C3%A3o-FATEC%20SP-red)
![Disciplina](https://img.shields.io/badge/Disciplina-Microinform%C3%A1tica%20Aplicada-orange)

Este repositório contém o **Projeto Evolutivo de Microinformática Aplicada (ILP590)**, desenvolvido para analisar dados relacionados ao turismo, eventos e ocupação. O objetivo central é compreender como a sazonalidade, a realização de eventos e as avaliações dos visitantes influenciam a movimentação turística e a ocupação dos destinos.

---

## 🏛️ Contexto Acadêmico
- **Centro Paula Souza - FATEC SP**
- **Curso:** Tecnologia em Análise e Desenvolvimento de Sistemas (ADS)
- **Disciplina:** Microinformática Aplicada (ILP590)
- **Docente:** Prof. Veríssimo
- **Semestre:** 2º/2026

## 👥 Equipe 19

| RA | Nome Completo | Papel / Função Principal |
| :--- | :--- | :--- |
| 0020482521048 | Vicente O. Fresillo | Engenharia de Dados / Excel |
| 22106311 | Victoria Oliveira de Souza | Modelagem Power Query / DAX |
| 22106759 | Amanda Pires Cardoso | Automação VBA & APIs |
| 0020482421030 | MARINA G F B BUENO | Banco de Dados SQL / Power BI |
| 0020482313040 | César Rocha Nascimento | Programador API |
| 0020482313026 | RENAN SILVA DE MELO | Gerente do Projeto |
| 0020482313097 | PEDRO HENRIQUE OLIVEIRA DE FARIAS | QA |

---

## 🎯 Problema de Negócio e Objetivo

A ausência de uma visão consolidada sobre os dados de turismo dificulta a identificação dos fatores que influenciam a movimentação turística. 

**Pergunta Central:** *Como a sazonalidade, os eventos e as avaliações influenciam o turismo e a ocupação dos destinos?*

**Solução Proposta:** Uma plataforma de inteligência de dados que integra informações brutas, trata, padroniza e relaciona tudo em um dashboard interativo no Power BI para apoiar a tomada de decisão no setor de turismo e eventos.

---

## 🚀 Tecnologias e Ferramentas Utilizadas

O pipeline de dados do projeto segue o fluxo de evolução técnica exigido pela disciplina:

1. 📗 **Excel Avançado:** Estruturação, padronização e auditoria da base bruta.
2. ⚙️ **Power Query (Linguagem M):** ETL (Extração, Transformação e Carga) para limpeza e consolidação de dados.
3. 🧮 **Power Pivot & DAX:** Modelagem dimensional (Star Schema) e criação de KPIs analíticos.
4. 🤖 **VBA:** Automação de rotinas operacionais através de macros personalizadas.
5. 🗄️ **Banco de Dados Relacional (SQL):** Banco SQLite `turismo.db` com DDL, carga a partir da Etapa 2, consultas analíticas e views em estrela.
6. 📊 **Power BI:** Dashboard final conectado ao banco via ODBC, com navegação interativa, filtros, dica de ferramenta e detalhamento.

O fator externo analisado junto à ocupação é a **realização de eventos** no mesmo destino e dia.

---

## 🗂️ Modelagem de Dados (Star Schema)

O banco `turismo.db` expõe ao Power BI uma camada em estrela (views), usada também no Power Pivot:

* **Tabelas Fato:**
  * `fato_ocupacao` (quartos disponíveis e ocupados, check-ins e taxa de ocupação por hospedagem e dia)
  * `fato_evento` (realizações de eventos e público por destino e dia)
  * `fato_avaliacao` (notas por hospedagem e dia)
* **Tabelas Dimensão:**
  * `dim_tempo`
  * `dim_destino`
  * `dim_hospedagem`
  * `dim_evento`

---

## 📁 Estrutura do Repositório

```
MA2026-projeto-pratico/
├── MA2026-entrega-parcial/
│   ├── 01-excel/             # Base bruta e planilha da Etapa 1
│   ├── 02-powerquery/        # ETL em Power Query (Etapa 2) e dados limpos
│   ├── 03-powerpivot/        # Modelo estrela e medidas DAX (Etapa 3)
│   └── 04-documentacao/      # Proposta técnica
└── MA2026-entrega-final/
    ├── 01-vba/               # Macro GerarResumoDiario (.bas) e relatório de exemplo
    ├── 02-bancodedados-sql/  # turismo.db, scripts DDL, carga, consultas, views e conferência
    ├── 03-api-web/           # Scripts de extração de APIs (fora do fluxo do banco e do painel)
    └── 04-powerbi-dashboard/ # Turismo_Dashboard.pbix, PDF, medidas DAX e evidências
```
