"""Rebuild every SVG in this folder.

uv run --no-project --with numpy --with matplotlib python figures/make_figures.py
towers.json comes from code/wick/tools/dump_towers.gd; wick-*.png are captures of the game itself.
"""
import json
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

HERE = Path(__file__).parent
BLUE, ORANGE, INK, GRAY = "#2563eb", "#ea580c", "#0f172a", "#64748b"
plt.rcParams.update({
    "svg.fonttype": "none", "svg.hashsalt": "wick", "font.family": "sans-serif", "font.size": 11,
    "axes.edgecolor": GRAY, "axes.labelcolor": INK, "text.color": INK,
    "xtick.color": INK, "ytick.color": INK, "axes.spines.top": False, "axes.spines.right": False,
})


def save(fig, name):
    fig.savefig(HERE / f"{name}.svg", bbox_inches="tight", metadata={"Date": None})
    plt.close(fig)


def timestep():
    fig, ax = plt.subplots(figsize=(6.8, 2.7))
    step = 1000 / 60
    frames = np.cumsum([21, 25, 19, 34, 16])
    ticks = np.arange(1, 7) * step
    ax.hlines([1, 0], 0, 122, color=GRAY, lw=1)
    ax.plot(ticks, np.ones(6), "s", color=BLUE, ms=11)
    ax.plot(frames, np.zeros(5), "D", mfc="white", mec=ORANGE, mew=2.2, ms=10)
    owner = np.searchsorted(frames, ticks - 1e-9)
    for t, o in zip(ticks, owner):
        ax.annotate("", (frames[o], 0.13), (t, 0.87), arrowprops=dict(arrowstyle="->", color=GRAY, lw=1.1))
    for i, t in enumerate(ticks, 1):
        ax.text(t, 1.2, f"tick {i}", ha="center", fontsize=10)
    for f, n in zip(frames, [1, 1, 1, 2, 1]):
        ax.text(f, -0.38, f"ran {n}", ha="center", fontsize=10)
    ax.text(-2, 1, "Rules (every 16.7 ms)", ha="right", va="center", color=BLUE)
    ax.text(-2, 0, "Drawn frames (uneven)", ha="right", va="center", color=ORANGE)
    ax.set_ylim(-0.6, 1.5); ax.set_xlim(0, 124); ax.set_yticks([])
    ax.spines["left"].set_visible(False); ax.set_xlabel("Time (milliseconds)")
    save(fig, "timestep")


def jump():
    h, t = 150, .38
    g, v = 2 * h / t**2, 2 * h / t
    def arc(mult, cut=None):
        y, vy, out, dt, tt = 0, v, [(0, 0)], 1 / 2000, 0
        while y >= 0:
            if cut and tt >= cut and vy > 0:
                vy *= .45; cut = None
            vy -= (g if vy > 0 else g * mult) * dt; y += vy * dt; tt += dt
            out.append((330 * tt, y))
        return np.array(out)
    fig, ax = plt.subplots(figsize=(6.8, 3.4))
    for a, c, s, label, at in [(arc(1), GRAY, ":", "same gravity both ways", (222, 86)),
                               (arc(1.6), BLUE, "-", "1.6x gravity falling (Wick)", None),
                               (arc(1.6, .12), ORANGE, "--", "button let go early", None)]:
        ax.plot(a[:, 0], a[:, 1], s, color=c, lw=2.4)
    ax.text(236, 60, "same gravity\nboth ways", color=GRAY)
    ax.text(20, 158, "Wick: 1.6x gravity on the way down", color=BLUE)
    ax.text(52, 52, "button let\ngo early", color=ORANGE)
    ax.annotate("", (125.4, 0), (125.4, 150), arrowprops=dict(arrowstyle="<->", color=INK))
    ax.text(129, 118, "height\n150 px", fontsize=10)
    ax.annotate("", (0, -14), (125.4, -14), arrowprops=dict(arrowstyle="<->", color=INK), annotation_clip=False)
    ax.text(62, -31, "0.38 s to the top", ha="center", fontsize=10)
    ax.set_ylim(-36, 175); ax.set_xlim(-5, 315)
    ax.set_xlabel("X: distance at full run (pixels)"); ax.set_ylabel("Y: height (pixels)")
    save(fig, "jump")


def tunnel():
    fig, axes = plt.subplots(2, 1, figsize=(6.8, 2.9), sharex=True)
    for ax, sweep in zip(axes, [False, True]):
        ax.add_patch(plt.Rectangle((120, -1), 10, 2, fc="white", ec=INK, hatch="////", lw=1.5))
        xs = [0, 50, 100, 150] if not sweep else [0, 50, 100, 116]
        ax.plot(xs[:-1], [0] * 3, "o", color=BLUE, ms=12)
        ax.plot(xs[-1:], [0], "X" if not sweep else "o", color=ORANGE if not sweep else BLUE, ms=14 if not sweep else 12)
        if sweep:
            ax.fill_between([0, 116], -.32, .32, color=BLUE, alpha=.18, lw=0)
            ax.text(135, 0, "stops at the wall", va="center")
        else:
            ax.text(158, 0, "already past it", va="center", color=ORANGE)
        ax.text(0, 1.15, "Swept test: check the whole path" if sweep else "Position test: check only where you land each tick", fontsize=11)
        ax.set_ylim(-1, 1.6); ax.set_xlim(-8, 215); ax.set_yticks([]); ax.spines["left"].set_visible(False)
    axes[1].set_xlabel("X: position (pixels), moving 50 per tick; the hatched wall is 10 wide")
    fig.tight_layout(); save(fig, "tunnel")


def deadzone():
    fig, (a, b) = plt.subplots(1, 2, figsize=(6.8, 3.1), gridspec_kw=dict(width_ratios=[1, 1.25]))
    th = np.linspace(0, 2 * np.pi, 200)
    a.plot(np.cos(th), np.sin(th), color=INK, lw=1.5)
    a.fill(.2 * np.cos(th), .2 * np.sin(th), fc="white", ec=BLUE, hatch="////", lw=1.5)
    a.fill_between([-1, 1], -.2, .2, color=ORANGE, alpha=.18, lw=0); a.fill_betweenx([-1, 1], -.2, .2, color=ORANGE, alpha=.18, lw=0)
    a.plot([-1, 1], [.2, .2], "--", color=ORANGE); a.plot([-1, 1], [-.2, -.2], "--", color=ORANGE)
    a.plot([.2, .2], [-1, 1], "--", color=ORANGE); a.plot([-.2, -.2], [-1, 1], "--", color=ORANGE)
    a.set_aspect("equal"); a.set_xticks([-1, 0, 1]); a.set_yticks([-1, 0, 1]); a.set_xlabel("Stick X"); a.set_ylabel("Stick Y")
    a.set_title("Hatched: radial. Dashed: per axis", fontsize=10)
    x = np.linspace(0, 1, 500)
    b.plot(x, np.where(x < .2, 0, x), "--", color=ORANGE, lw=2.2)
    b.plot(x, np.clip((x - .2) / .75, 0, 1), color=BLUE, lw=2.4)
    b.text(.05, .62, "cut only:\njumps to 0.2", color=ORANGE, ha="left"); b.text(.62, .22, "rescaled:\nstarts at 0", color=BLUE)
    b.set_xlabel("Stick tilt"); b.set_ylabel("Game input"); b.set_xlim(0, 1); b.set_ylim(0, 1.05)
    fig.tight_layout(); save(fig, "deadzone")


def smoothing():
    fig, axes = plt.subplots(1, 2, figsize=(6.8, 2.9), sharey=True)
    for ax, fixed in zip(axes, [False, True]):
        for fps, c, s, m in [(30, ORANGE, "--", "o"), (144, BLUE, "-", None)]:
            k = 1 - np.exp(-6 / fps) if fixed else .1
            n = int(fps * .6); y = 100 * (1 - (1 - k) ** np.arange(n + 1))
            ax.plot(np.arange(n + 1) / fps, y, s, color=c, lw=2.2, marker=m, mfc="white", ms=5)
        ax.set_xlabel("Seconds")
        ax.set_title("1 - exp(-6 * dt)" if fixed else "Fixed 0.1 per frame", fontsize=11)
    axes[0].text(.22, 88, "144 fps", color=BLUE, ha="left"); axes[0].text(.30, 48, "30 fps", color=ORANGE)
    axes[1].text(.2, 45, "30 and 144 fps\nland together")
    axes[0].set_ylabel("Distance covered (%)"); fig.tight_layout(); save(fig, "smoothing")


def difficulty():
    x = np.linspace(0, 10, 1000)
    base = 1.2 + .55 * x
    saw = base + 1.5 * ((x % 2.5) / 2.5) - .9
    fig, ax = plt.subplots(figsize=(6.8, 3))
    ax.fill_between(x, base - 1.7, base + 1.7, color=GRAY, alpha=.16, lw=0)
    ax.plot(x, saw, color=BLUE, lw=2.6)
    ax.text(.3, 5.2, "Above the band: frustrating"); ax.text(6.4, 1.2, "Below the band: boring")
    ax.annotate("new idea,\nsafe place", (2.55, 1.75), (3.2, .35), arrowprops=dict(arrowstyle="->", color=INK), fontsize=10)
    ax.annotate("combine\nand test", (7.45, 5.8), (5.2, 6.6), arrowprops=dict(arrowstyle="->", color=INK), fontsize=10)
    ax.set_xticks([]); ax.set_yticks([]); ax.set_ylim(0, 8.5)
    ax.set_xlabel("Time in the game"); ax.set_ylabel("Challenge"); save(fig, "difficulty")


def steering():
    fig, ax = plt.subplots(figsize=(6.8, 2.8)); dt = 1 / 60
    for slow, c, s in [(False, ORANGE, "--"), (True, BLUE, "-")]:
        x = v = 0.; out = []
        for _ in range(360):
            d = 400 - x; want = np.sign(d) * 200 * (min(1, abs(d) / 120) if slow else 1)
            v += np.clip(want - v, -400 * dt, 400 * dt); x += v * dt; out.append(x)
        ax.plot(np.arange(360) * dt, out, s, color=c, lw=2.4)
    ax.axhline(400, color=GRAY, lw=1, ls=":"); ax.text(.05, 408, "target", color=GRAY)
    ax.text(3.0, 470, "seek: overshoots, again and again", color=ORANGE, ha="left"); ax.text(3.0, 310, "arrive: slows inside 120 px", color=BLUE)
    ax.set_ylim(0, 500); ax.set_xlabel("Seconds"); ax.set_ylabel("X: position (pixels)"); save(fig, "steering")


def towers():
    data = json.loads((HERE / "towers.json").read_text())
    names = {"11": "The Stub", "27": "Gull Tower", "58": "The Long Light"}
    fig, axes = plt.subplots(1, 3, figsize=(6.8, 5.2), sharey=True)
    for ax, (seed, rows) in zip(axes, data.items()):
        pts = np.array([[r[0], r[1]] for r in rows])
        ax.plot(pts[:, 0], pts[:, 1], ":", color=GRAY, lw=1)
        for x, y, w, lamp, crab in rows:
            ax.plot([x - w / 2, x + w / 2], [y, y], color=INK, lw=3, solid_capstyle="butt")
            if lamp: ax.plot(x, y + 45, "D", mfc="white", mec=ORANGE, mew=1.8, ms=6)
            if crab: ax.plot(x, y + 40, "X", color=BLUE, ms=7)
        ax.set_title(f"{names[seed]}\nseed {seed}", fontsize=10); ax.set_xticks([0, 960]); ax.set_xlabel("X (pixels)"); ax.set_xlim(-20, 980)
    axes[0].set_ylabel("Height above the floor (pixels)")
    fig.tight_layout(); save(fig, "towers")


def budget():
    parts = [("Rules", 2.0), ("Physics", 2.5), ("Drawing", 4.0), ("Audio", 1.5), ("Spare", 6.7)]
    fig, ax = plt.subplots(figsize=(6.8, 1.9)); x = 0
    styles = [(BLUE, None), ("white", "////"), (ORANGE, None), ("white", "...."), ("white", None)]
    for (n, w), (c, h) in zip(parts, styles):
        ax.barh(0, w, left=x, color=c, hatch=h, edgecolor=INK, height=.6)
        ax.text(x + w / 2, .48, f"{n}\n{w} ms", ha="center", fontsize=9.5); x += w
    ax.axvline(16.7, color=INK, lw=2.5); ax.text(16.9, 0, "deadline\n16.7 ms", va="center", fontsize=10)
    ax.set_xlim(0, 19.5); ax.set_ylim(-.4, 1.1); ax.set_yticks([]); ax.spines["left"].set_visible(False); ax.set_xlabel("One frame at 60 fps (milliseconds)")
    save(fig, "budget")


for draw in [timestep, jump, tunnel, deadzone, smoothing, difficulty, steering, towers, budget]:
    draw()
