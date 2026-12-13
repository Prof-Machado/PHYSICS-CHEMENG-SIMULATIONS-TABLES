# Coupled spring–mass chain: normal modes

*[LinkedIn](https://www.linkedin.com/in/profmachado/) post · 2026-12-20 · MATLAB*

Spring-mass chain code in MATLAB. The function 'normalModes(N, k, m)' finds the normal modes of N masses between walls, and the table summarizes the frequencies vs 2ω0 sin(nπ/(2(N+1))).

![animacao](animacao.gif)

![tabela](tabela.png)

Results table as data: [tabela.csv](tabela.csv)

## How to run

```bash
matlab -batch "normal_modes"
```

Or open `normal_modes.m` in MATLAB and press Run. Base MATLAB only, no toolboxes.

## Code

![code](codigo.png)

Source: [normal_modes.m](normal_modes.m)
