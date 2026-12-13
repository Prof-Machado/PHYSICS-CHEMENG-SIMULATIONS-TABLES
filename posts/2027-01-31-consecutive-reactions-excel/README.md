# Consecutive reactions A → B → C

*[LinkedIn](https://www.linkedin.com/in/profmachado/) post · 2027-01-31 · Excel*

Consecutive reactions calculation in Excel. The formula 'E2+(kA*D2-kB*E2)*h' steps the intermediate B by Euler's method, and the table summarizes its peak against the exact result.

![animacao](animacao.gif)

![tabela](tabela.png)

Results table as data: [tabela.csv](tabela.csv)

## How to run

Open `consecutive_reactions.xlsx` in Excel. Every formula is also listed in [formulas.tsv](formulas.tsv); [build.ps1](build.ps1) rebuilds the workbook from it on Windows.

## Code

![code](codigo.png)

Source: [consecutive_reactions.xlsx](consecutive_reactions.xlsx)
