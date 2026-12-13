import numpy as np
import matplotlib.pyplot as plt
from matplotlib.animation import FuncAnimation, PillowWriter

plt.rcParams["font.size"] = 14
rng = np.random.default_rng(3)


def metropolis(spins, temperature, sweeps):
    i, j = np.indices(spins.shape)
    for _ in range(sweeps):
        for color in (0, 1):
            field = sum(np.roll(spins, s, a) for s in (1, -1) for a in (0, 1))
            boltzmann = np.exp(-2 * spins * field / temperature)
            spins[((i + j) % 2 == color) & (rng.random(i.shape) < boltzmann)] *= -1
    return spins


def onsager(temperature):
    return max(0, 1 - np.sinh(2 / temperature) ** -4) ** 0.125


tc = 2 / np.log(1 + np.sqrt(2))
rows = ["T (J/k),T / Tc,Mean |m|,Onsager m"]
for T in [1.5, 1.8, 2.0, 2.2, 2.3, 2.5, 3.0]:
    spins = metropolis(np.ones((32, 32)), T, 500)
    m = np.mean([abs(metropolis(spins, T, 1).mean()) for _ in range(2000)])
    rows.append(f"{T},{T / tc:.2f},{m:.3f},{onsager(T):.3f}")
open("tabela.csv", "w", encoding="utf-8").write("\n".join(rows) + "\n")

fig, ax = plt.subplots(figsize=(6, 4.5), dpi=100, layout="tight")
spins = rng.choice([-1, 1], size=(64, 64))
image = ax.imshow(spins, cmap="coolwarm", vmin=-1, vmax=1)
ax.set_axis_off()
temperatures = np.linspace(3.5, 1.5, 40)


def draw(k):
    image.set_data(metropolis(spins, temperatures[k], 25))
    ax.set_title(f"T = {temperatures[k]:.2f} J/k,  m = {spins.mean():+.2f}")


FuncAnimation(fig, draw, frames=40).save("animacao.gif", writer=PillowWriter(fps=8))
