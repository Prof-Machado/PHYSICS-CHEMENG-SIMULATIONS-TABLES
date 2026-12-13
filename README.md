# physics-chemeng-simulations-tables

Longer worked simulations in physics, math and chemical engineering in Python, MATLAB, Wolfram Language and Excel, each with an animation and a results table. One folder per LinkedIn post.

New posts on Sundays. Each folder has the runnable code, the images it produces and a README with how to run it.

Author: Manuela Yasmin Menezes Machado · [LinkedIn](https://www.linkedin.com/in/profmachado/)

## Posts

<!-- INDEX:START -->
| Date | Post | Tool | Preview |
|---|---|---|---|
| 2027-02-28 | [Batch reactor with Arrhenius kinetics](posts/2027-02-28-batch-reactor-excel/) | Excel | <a href="posts/2027-02-28-batch-reactor-excel/"><img src="posts/2027-02-28-batch-reactor-excel/animacao.gif" width="180" alt="Batch reactor with Arrhenius kinetics"></a> |
| 2027-02-21 | [Catenary vs. parabola](posts/2027-02-21-catenary-wolfram/) | Wolfram Language | <a href="posts/2027-02-21-catenary-wolfram/"><img src="posts/2027-02-21-catenary-wolfram/animacao.gif" width="180" alt="Catenary vs. parabola"></a> |
| 2027-02-14 | [Doppler effect wavefronts](posts/2027-02-14-doppler-matlab/) | MATLAB | <a href="posts/2027-02-14-doppler-matlab/"><img src="posts/2027-02-14-doppler-matlab/animacao.gif" width="180" alt="Doppler effect wavefronts"></a> |
| 2027-02-07 | [Gradient descent on a 2D surface](posts/2027-02-07-gradient-descent-python/) | Python | <a href="posts/2027-02-07-gradient-descent-python/"><img src="posts/2027-02-07-gradient-descent-python/animacao.gif" width="180" alt="Gradient descent on a 2D surface"></a> |
| 2027-01-31 | [Consecutive reactions A → B → C](posts/2027-01-31-consecutive-reactions-excel/) | Excel | <a href="posts/2027-01-31-consecutive-reactions-excel/"><img src="posts/2027-01-31-consecutive-reactions-excel/animacao.gif" width="180" alt="Consecutive reactions A → B → C"></a> |
| 2027-01-24 | [Lissajous figures](posts/2027-01-24-lissajous-wolfram/) | Wolfram Language | <a href="posts/2027-01-24-lissajous-wolfram/"><img src="posts/2027-01-24-lissajous-wolfram/animacao.gif" width="180" alt="Lissajous figures"></a> |
| 2027-01-17 | [Two-source wave interference](posts/2027-01-17-interference-matlab/) | MATLAB | <a href="posts/2027-01-17-interference-matlab/"><img src="posts/2027-01-17-interference-matlab/animacao.gif" width="180" alt="Two-source wave interference"></a> |
| 2027-01-10 | [2D Ising model (Metropolis)](posts/2027-01-10-ising-python/) | Python | <a href="posts/2027-01-10-ising-python/"><img src="posts/2027-01-10-ising-python/animacao.gif" width="180" alt="2D Ising model (Metropolis)"></a> |
| 2027-01-03 | [Elastic collision of two carts](posts/2027-01-03-elastic-collision-excel/) | Excel | <a href="posts/2027-01-03-elastic-collision-excel/"><img src="posts/2027-01-03-elastic-collision-excel/animacao.gif" width="180" alt="Elastic collision of two carts"></a> |
| 2026-12-27 | [Conway's Game of Life](posts/2026-12-27-game-of-life-wolfram/) | Wolfram Language | <a href="posts/2026-12-27-game-of-life-wolfram/"><img src="posts/2026-12-27-game-of-life-wolfram/animacao.gif" width="180" alt="Conway's Game of Life"></a> |
| 2026-12-20 | [Coupled spring–mass chain: normal modes](posts/2026-12-20-normal-modes-matlab/) | MATLAB | <a href="posts/2026-12-20-normal-modes-matlab/"><img src="posts/2026-12-20-normal-modes-matlab/animacao.gif" width="180" alt="Coupled spring–mass chain: normal modes"></a> |
| 2026-12-13 | [Vibrating string: standing waves](posts/2026-12-13-standing-waves-python/) | Python | <a href="posts/2026-12-13-standing-waves-python/"><img src="posts/2026-12-13-standing-waves-python/animacao.gif" width="180" alt="Vibrating string: standing waves"></a> |
<!-- INDEX:END -->

## Requirements

Depends on the post: Python 3.10+ (`pip install -r requirements.txt`), MATLAB R2023b or later (base MATLAB), Wolfram Language (`wolframscript` or Mathematica), or Excel 365.

## Adding a post

Create `posts/YYYY-MM-DD-topic-tool/` with the code, images and a `README.md` whose first line is `# Title`, then run `python tools/build_index.py`.

## License

MIT. See [LICENSE](LICENSE).
