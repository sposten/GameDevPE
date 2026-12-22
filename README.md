# GameDevPE — The "Pro Enough" Guide to Game Development

A friendly, practical, zero-gatekeeping guide to making and finishing a small game: loops and timesteps, input, state machines, physics, game feel, levels, enemies, sound, saves, accessibility, testing and shipping. It includes a complete small game, built in Godot.

## Files in This Repository

- **[`pro-enough-game-development-guide.md`](pro-enough-game-development-guide.md)** — Full Markdown source (with Mermaid diagrams, tables, and exercises).
- **[`pro-enough-game-development-guide.html`](pro-enough-game-development-guide.html)** — Standalone, offline, print-ready HTML handout.
- **[`pro-enough-game-development-guide.pdf`](pro-enough-game-development-guide.pdf)** — Ready-to-share PDF version.
- **[`code/wick/`](code/wick/)** — *Wick and the Rising Tide*, the finished Godot 4 game from Part 4, with its tests and a robot player.
- **[`code/lab/`](code/lab/)** — Small experiments that run without a window: timesteps, tunneling, steering, pathfinding, behavior trees and shuffle bags.
- **[`figures/`](figures/)** — Figures, and `make_figures.py`, the script that regenerates the SVGs.

## What's Inside

1. **Part 1: What Games Are, and How They Get Finished** — Goals and loops, scope, choosing an engine, and setting up Godot.
2. **Part 2: The Machine Under the Game** — The game loop, fixed timesteps and interpolation, input, scenes and signals, state machines, 2D and 3D spaces, jump math, physics and tunneling, cameras.
3. **Part 3: Making It Good** — Game feel, levels and difficulty curves, enemy AI, procedural generation, animation, audio, menus, versioned saves, accessibility.
4. **Part 4: Wick and the Rising Tide** — One small game from a one-page design (with its cut list) to a web build: logic, player, generated towers, tide and crabs, sound and options, tests, tuning.
5. **Part 5: Out in the Real World** — Performance, version control, multiplayer in outline, playtesting, stores, ratings and children's privacy, money and ethics, licenses and postmortems, and "My Game Is Broken (or No Fun), Now What?"
6. **Appendix A:** Cheat sheet. **Appendix B:** A–Z glossary. **Appendix C:** Where to learn more. **Appendix D:** Answers.

## Run the Game

Open `code/wick/` as a project in Godot 4.7 or later and run it. (It was tested on 4.7.2.) To run the tests from a terminal:

```bash
cd code/wick && ./test.sh
```

## Build

```bash
~/Claude/pe-guides-kit/.venv/bin/python ~/Claude/pe-guides-kit/build_guide.py pro-enough-game-development-guide.md
```

Regenerate the SVG figures with `uv run --no-project --with numpy --with matplotlib python figures/make_figures.py`.

## Read It Online

The latest edition of every guide in the series is at **[proenough.com/guides](https://proenough.com/guides/)**.

## Suggest a Change

Corrections and improvements are welcome. [Open an issue](../../issues/new/choose) to flag a mistake, or send a pull request that edits `pro-enough-game-development-guide.md` (the HTML and PDF are rebuilt after merging). See [`CONTRIBUTING.md`](CONTRIBUTING.md) for the details.

## License

© 2026 Sam Posten, ProEnough LLC. Licensed under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) (see [`LICENSE`](LICENSE)). You're free to read, print, share, and adapt it, including for classes and workshops, as long as you credit "Sam Posten, ProEnough LLC (proenough.com)" and share adapted versions under the same license.
