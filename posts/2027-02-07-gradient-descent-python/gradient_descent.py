import numpy as np
import matplotlib.pyplot as plt
from matplotlib.animation import FuncAnimation, PillowWriter

plt.rcParams["font.size"] = 14


def rosenbrock(x, y):
    return (1 - x) ** 2 + 100 * (y - x**2) ** 2


def gradient(p):
    x, y = p
    return np.array([-2 * (1 - x) - 400 * x * (y - x**2), 200 * (y - x**2)])


def gradient_descent(start, rate, steps):
    path = [np.array(start, dtype=float)]
    for _ in range(steps):
        path.append(path[-1] - rate * gradient(path[-1]))
    return np.array(path)


path = gradient_descent(start=(-1.2, 1.0), rate=0.001, steps=20000)
rows = ["Iteration,x,y,f,Distance"]
for k in [0, 10, 100, 1000, 5000, 10000, 20000]:
    x, y = path[k]
    distance = np.hypot(x - 1, y - 1)
    rows.append(f"{k},{x:.4f},{y:.4f},{rosenbrock(x, y):.2e},{distance:.2e}")
open("tabela.csv", "w", encoding="utf-8").write("\n".join(rows) + "\n")

fig, ax = plt.subplots(figsize=(6, 4.5), dpi=100, layout="tight")
X, Y = np.meshgrid(np.linspace(-1.6, 1.6, 300), np.linspace(-0.6, 1.8, 300))
ax.contourf(X, Y, np.log10(rosenbrock(X, Y) + 0.01), levels=14, cmap="Blues_r")
ax.plot(1, 1, "*", color="gold", ms=16, mec="k", zorder=3)
trail, = ax.plot([], [], color="tab:red", lw=2)
head, = ax.plot([], [], "o", color="tab:red", ms=8)
ax.set(xlabel="x", ylabel="y")
frames = np.unique(np.geomspace(1, 20000, 45).astype(int))


def draw(k):
    trail.set_data(*path[: frames[k] + 1].T)
    head.set_data(*path[frames[k], :, None])
    ax.set_title(f"Gradient descent, iteration {frames[k]}")


animation = FuncAnimation(fig, draw, frames=len(frames))
animation.save("animacao.gif", writer=PillowWriter(fps=8))
