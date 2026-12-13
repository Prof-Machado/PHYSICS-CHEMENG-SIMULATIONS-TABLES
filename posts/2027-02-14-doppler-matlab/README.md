# Doppler effect wavefronts

*[LinkedIn](https://www.linkedin.com/in/profmachado/) post · 2027-02-14 · MATLAB*

Doppler effect code in MATLAB. The function 'wavefronts(c, v, f, t, count)' tracks the wavefronts of a moving source, and the table summarizes the frequencies ahead and behind vs f c/(c∓v).

![animacao](animacao.gif)

![tabela](tabela.png)

Results table as data: [tabela.csv](tabela.csv)

## How to run

```bash
matlab -batch "doppler"
```

Or open `doppler.m` in MATLAB and press Run. Base MATLAB only, no toolboxes.

## Code

![code](codigo.png)

Source: [doppler.m](doppler.m)
