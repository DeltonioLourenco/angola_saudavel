# Angola Saudável? O que dizem 30 anos de dados

Projeto de análise de dados sobre a saúde em Angola, feito com **Excel, SQL e Power BI** a partir de dados abertos do Banco Mundial. Nasceu como projeto prático de preparação para a certificação Microsoft PL-300 (Power BI Data Analyst Associate).

> **Pergunta central:** Angola está mais saudável hoje do que há décadas, e o que mudou depois do fim da guerra civil (2002)?

![Página 1](images/pagina1.png)

## Principais descobertas

| Indicador         |                    Resultado                           |
|-------------------|--------------------------------------------------------|
| Esperança de vida | 37,9 anos (1960) → 64,8 anos (2024), cerca de +27 anos |
| Mortalidade de menores de 5 anos | 232,8 (1980) → 49,0 por 1000 nascimentos (2024) |
| Antes e depois de 2002 (médias) | Mortalidade de menores de 5 anos: −62%. Mortalidade infantil: −58%. Esperança de vida: +35% |
| Anos de maior queda da mortalidade de menores de 5 anos | 2003 a 2007, com o máximo em 2005 (−12,2 por 1000) |
| Malária | Incidência desceu até um mínimo de 153 e voltou a subir para 259 em 2024 |
| Vacinação DPT | Pico de 67%, 64% em 2024. Queda brusca de 47% para 21% entre 1998 e 1999 |
| Prevalência de VIH | 0,5% (1990) → 1,6% (2024)                             |

**A conclusão não é só boa notícia.** A queda da mortalidade já vinha a acelerar desde meados dos anos 1990, por isso o fim da guerra, sozinho, não explica a melhoria. A malária e o VIH foram na direção contrária.

## Limitações dos dados (importante)

- Muitos valores do Banco Mundial para Angola são **estimativas modeladas**, e não contagens diretas.
- **Médicos por 1000 habitantes** tem apenas 11 anos de dados em 63, por isso não permite tendência.
- Os indicadores começam em anos diferentes (esperança de vida em 1960, mortalidade em 1980, VIH em 1990, malária e despesa em saúde em 2000). As médias antes e depois de 2002 têm por isso janelas de tamanhos diferentes e mostram a **direção**, e não a ordem de grandeza.
- A coincidência no tempo não prova causa: o fim da guerra coincide com a melhoria, mas não a explica sozinho.
- A previsão do Power BI é uma extensão da tendência histórica, e não uma previsão de políticas de saúde.
- A prevalência de VIH não separa novas infeções de pessoas que vivem mais tempo com o vírus.

## O que foi feito

1. **Excel:** importação do CSV bruto (8554 linhas), filtro dos 8 indicadores com `PROCV`, perfil dos dados com tabelas dinâmicas (anos disponíveis, mínimos e máximos) e deteção de um problema de importação que cortava as casas decimais.
2. **SQL (MySQL):** tabela `saude_8` (292 linhas), validação das contagens e queries analíticas com `LAG`, `RANK`, CTEs e médias móveis. Ver [`sql/analise.sql`](sql/analise.sql).
3. **Power BI:**
   - Power Query para limpeza e tipagem
   - Modelo em estrela: `Fact_Saude`, `Dim_Indicador` e `Dim_Ano` (criada em DAX)
   - Medidas DAX: `Valor Médio`, `Último Valor`, `Primeiro Valor`, `Variação desde o Início %`, médias antes e depois de 2002, entre outras
   - Previsão a 10 anos e formatação condicional
   - 3 páginas de relatório
   - **RLS** com 3 funções (Mortalidade, Doenças, Prevenção e Sistema), testado com "Ver como" no Power BI Desktop

### As 3 páginas
1. **Angola está mais saudável hoje do que há décadas?** Cartões, evolução do indicador selecionado e previsão.
2. **O que mudou depois do fim da guerra (2002)?** Comparação antes e depois, e os anos de maior queda.
3. **Onde o progresso parou, e onde faltam dados?** Malária, vacinação e completude dos dados.

![Página 2](images/pagina2.png)
![Página 3](images/pagina3.png)

## Estrutura do repositório

```
angola-saudavel/
├── README.md
├── data/
│   ├── health_ago_bruto.csv     # ficheiro original (8554 linhas)
│   └── saude_8.csv              # 8 indicadores selecionados (292 linhas)
├── sql/
│   └── analise.sql
├── powerbi/
│   └── Angola_Saudavel.pbix
├── images/
└── docs/
    └── Angola_Saudavel.pdf
```

## Como abrir o relatório

1. Abre `powerbi/Angola_Saudavel.pbix` no Power BI Desktop.
2. O relatório lê um CSV local. Em **Transformar dados → Saude_Bruto → Fonte**, aponta o caminho para `data/saude_8.csv` no teu computador.
3. O CSV usa `;` como separador e codificação UTF-8.

## Fonte dos dados

Banco Mundial, World Development Indicators, através do Humanitarian Data Exchange (HDX): *Angola - Health Indicators*. Indicadores usados: `SP.DYN.LE00.IN`, `SP.DYN.IMRT.IN`, `SH.DYN.MORT`, `SH.MLR.INCD.P3`, `SH.IMM.IDPT`, `SH.XPD.CHEX.PC.CD`, `SH.MED.PHYS.ZS` e `SH.DYN.AIDS.ZS`.

## Autor

Deltónio Lourenço · Engenharia Informática, ISPTEC · www.linkedin.com/in/deltónio-lourenço-445711373
