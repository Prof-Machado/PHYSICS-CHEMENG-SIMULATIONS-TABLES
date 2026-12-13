import numpy as np
import matplotlib.pyplot as plt
from matplotlib.animation import FuncAnimation, PillowWriter

plt.rcParams["font.size"] = 14


def plucked_string(length, speed, pluck, nx, duration):
    x = np.linspace(0, length, nx)
    dt = (x[1] - x[0]) / speed
    u = 0.01 * np.minimum(x / pluck, (length - x) / (length - pluck))
    prev = u.copy()
    prev[1:-1] = (u[2:] + u[:-2]) / 2
    history = []
    for _ in range(round(duration / dt)):
        history.append(u)
        u, prev = np.pad(u[2:] + u[:-2], 1) - prev, u
    return x, np.array(history), dt


def mode(u, x, n):
    shape = np.sin(n * np.pi * x / x[-1])
    return 2 * np.trapezoid(u * shape, x, axis=1)[:, None] * shape


length, speed = 1.0, 100.0
x, u, dt = plucked_string(length, speed, pluck=0.3, nx=101, duration=2.0)
spectrum, freqs = np.abs(np.fft.rfft(u[:, 13])), np.fft.rfftfreq(len(u), dt)
rows = ["Mode,FFT f (Hz),nv/2L (Hz),Error"]
for n in range(1, 6):
    f_theory = n * speed / (2 * length)
    near = abs(freqs - f_theory) < 25
    f_sim = freqs[near][np.argmax(spectrum[near])]
    rows.append(f"{n},{f_sim:.1f},{f_theory:.1f},{abs(f_sim / f_theory - 1):.2%}")
open("tabela.csv", "w", encoding="utf-8").write("\n".join(rows) + "\n")

fig, ax = plt.subplots(figsize=(6, 4.5), dpi=100, layout="tight")
curves = [u] + [mode(u, x, n) for n in (1, 2, 3)]
lines = [ax.plot(x, 100 * c[0], label=f"mode {n}")[0] for n, c in enumerate(curves)]
lines[0].set(color="k", lw=3, label="string")
ax.set(ylim=(-1.1, 1.1), xlabel="Position x (m)", ylabel="Displacement (cm)")
ax.legend(loc="lower left", fontsize=11, ncol=2)
steps = np.linspace(0, 2 * length / speed / dt, 40, endpoint=False).astype(int)


def draw(i):
    for line, c in zip(lines, curves):
        line.set_ydata(100 * c[steps[i]])
    ax.set_title(f"Plucked string, t = {1000 * steps[i] * dt:.1f} ms")


FuncAnimation(fig, draw, frames=40).save("animacao.gif", writer=PillowWriter(fps=12))
