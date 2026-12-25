# Consecutive reactions A → B → C

*2027-01-31 · Excel*

Consecutive reactions in Excel. The formula `E2+(kA*D2-kB*E2)*h` steps the intermediate B by Euler's method, and the table summarizes its peak against the exact result.

![animacao](animacao.gif)

![tabela](tabela.png)

Results table as data: [tabela.csv](tabela.csv)

## Model

Isothermal, constant-volume batch (well-mixed), both steps first-order and irreversible: dCA/dt = -kA·CA, dCB/dt = kA·CA - kB·CB, dCC/dt = kB·CB. Units: CA0 in mol/L, kA and kB in 1/min, t in min. Exact CB_max = CA0·(kA/kB)^(kB/(kB-kA)) at t_max = ln(kB/kA)/(kB-kA); mass balance CA+CB+CC = CA0 holds at every t.

## How to run

Open `consecutive_reactions.xlsx` in Excel. Every formula is also listed in [formulas.tsv](formulas.tsv); [build.ps1](build.ps1) rebuilds the workbook from it on Windows.

## Code

![code](codigo.png)

Source: [consecutive_reactions.xlsx](consecutive_reactions.xlsx)
