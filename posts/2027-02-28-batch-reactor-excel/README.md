# Batch reactor with Arrhenius kinetics

*2027-02-28 · Excel*

Batch reactor in Excel. The formula `pre*EXP(-Ea/(Rg*D1))` gives the Arrhenius rate constant at each temperature, and the table summarizes k(T), conversion at 30 min and t90.

![animacao](animacao.gif)

![tabela](tabela.png)

Results table as data: [tabela.csv](tabela.csv)

## Model

Isothermal, constant-volume batch (well-mixed), single first-order irreversible reaction A → products: dCA/dt = -k·CA, so X(t) = 1 - exp(-k·t). Rate constant from Arrhenius: k = A·exp(-Ea/(R·T)). Units: A in 1/min, Ea in J/mol, R = 8.314 J/(mol·K), T in K, t in min; k inherits A's units (1/min). t90 (90% conversion) = ln(10)/k.

## How to run

Open `batch_reactor.xlsx` in Excel. Every formula is also listed in [formulas.tsv](formulas.tsv); [build.ps1](build.ps1) rebuilds the workbook from it on Windows.

## Code

![code](codigo.png)

Source: [batch_reactor.xlsx](batch_reactor.xlsx)
