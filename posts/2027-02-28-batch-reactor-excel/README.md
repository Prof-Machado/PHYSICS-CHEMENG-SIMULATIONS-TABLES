# Batch reactor with Arrhenius kinetics

*[LinkedIn](https://www.linkedin.com/in/profmachado/) post · 2027-02-28 · Excel*

Batch reactor calculation in Excel. The formula 'pre*EXP(-Ea/(Rg*D1))' gives the Arrhenius rate constant at each temperature, and the table summarizes k(T), conversion at 30 min and t90.

![animacao](animacao.gif)

![tabela](tabela.png)

Results table as data: [tabela.csv](tabela.csv)

## How to run

Open `batch_reactor.xlsx` in Excel. Every formula is also listed in [formulas.tsv](formulas.tsv); [build.ps1](build.ps1) rebuilds the workbook from it on Windows.

## Code

![code](codigo.png)

Source: [batch_reactor.xlsx](batch_reactor.xlsx)
