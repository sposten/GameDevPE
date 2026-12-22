# The "Pro Enough" Guide to Game Development

**By Sam Posten, ProEnough LLC** · [proenough.com](https://proenough.com) · Edition 1.0 (December 2026) · Free under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/)

Welcome! If you've ever played a game and thought "I'd have done that differently," you already have the most important qualification. The rest is craft, and craft can be learned. Games are also the best excuse ever invented for learning everything else: programming, math, art, sound, psychology, writing, testing, and the difficult discipline of deciding what *not* to build.

You don't need to write an engine, draw like a professional or quit your job. You need to be **Pro Enough**: able to pick a small idea, turn it into something a stranger can play without you standing next to them, find out why it isn't fun yet, fix that, and put it in front of the world with the paperwork done. Plenty of people can prototype a jump. Far fewer have finished a game, however tiny. By the end of this guide you'll know what stands between the two.

The guide has five parts. **Part 1** covers what games are, why first projects die, and which engine to use. **Part 2** opens the machine: the game loop, input, scenes, state machines, jump math, collision and cameras. **Part 3** is about making it good: feel, levels, enemies, procedural generation, sound, menus, saves and accessibility. **Part 4** builds one small original game from a one-page design to a finished web build: *Wick and the Rising Tide*, about a little lamplighter robot climbing a flooding lighthouse. The whole project is in the `code/wick/` folder, tests included, with every drawing made by code and every sound made from sine waves and noise. **Part 5** is the outside world: performance, version control, multiplayer, playtesting, stores, ratings, money, licenses, and a playbook for when your game is broken, or works perfectly and is no fun.

**What you need:** a computer from the last several years, and a little programming in any language. If you've never written a function, start with *The "Pro Enough" Guide to Python*; the hands-on language here, GDScript, will look familiar. No math beyond high-school algebra.

**What was and wasn't tested.** Everything in `code/` was run on Godot 4.7.2 on an Apple silicon Mac: the game's tests, a robot player that finishes all three towers, and the web build, which was loaded and played with a keyboard in a headless Chromium browser. Godot 4.8 came out on December 10, 2026, just before this edition, and the code has **not** been run on it. Gamepad input, phones, Windows, Linux and the store upload steps weren't tested either; the store steps come from each store's own documentation. And no human playtesters have tried the game yet, a gap we'll be honest about when it matters.

*Last updated: December 2026. Engine versions, license terms, store fees and age-rating rules change often, sometimes with little notice. Treat every price and policy here as a starting point and check the linked owner's page before you commit to anything.*

---

## Part 1: What Games Are, and How They Get Finished

<style>p:has(> img:only-child) { break-after: avoid; } .mermaid-figure:has(+ p > em:first-child) { break-after: avoid; }</style>

### 1. Why Make Games? (And the 90-Second History Lesson)

#### Why You'll Actually Enjoy It

A game is one of the few programs where the user *wants* to be there. That changes everything about how it feels to build. You get to see somebody grin, lean toward the screen, or say "one more go." It's also a demanding teacher. A game has to do all of its work in about 17 thousandths of a second, over and over, while responding to an unpredictable human. Skills you build here (performance, state management, interface design, testing with real people) carry over to almost any software job.

And the entry price has never been lower. The tools are free, the distribution is free or close to it, and one person can reach players on every continent from a laptop.

#### The 90-Second Origin Story

1. **1958: a science fair for grown-ups.** At Brookhaven National Laboratory in New York, physicist William Higinbotham wired an analog computer to an oscilloscope to liven up visitors' day. The result, *Tennis for Two*, had a net, a ball and a line of people waiting to play. It was one of the first computer games made purely for fun.
2. **1962: *Spacewar!*** Steve Russell and friends at MIT wrote a two-player space duel for the brand-new PDP-1 minicomputer. It spread from lab to lab, which makes it an early example of a game people shared.
3. **1972: *Pong*.** Atari put a table-tennis game in a bar in Sunnyvale, California, and an industry followed.
4. **The early 1980s: boom and bust.** The North American home console market filled with rushed games and collapsed around 1983. The lesson that quantity isn't quality has been relearned every decade since.
5. **The 1990s: engines.** Developers noticed that the code that draws rooms and plays sounds could be separated from the game itself and reused or sold. The *game engine* became a product.
6. **The 2000s and 2010s: everybody's in.** Affordable engines, digital stores and phones let tiny teams reach huge audiences. Godot, the engine we'll use, was released as open source in February 2014 and reached version 1.0 that December.

Today the hard part isn't getting access to the tools. It's finishing, and then being noticed. This guide is mostly about the first, with an honest section on the second.

#### What the Jobs Are

A big studio splits the work across dozens of roles. When you work alone, you hold all of them, so it helps to know which hat you're wearing:

| Hat | The question it answers |
| :--- | :--- |
| **Designer** | What does the player do, and why is it interesting? |
| **Programmer** | How does the machine do that, reliably? |
| **Artist and animator** | What does it look like, and can you read it at a glance? |
| **Audio** | What does it sound like, and does it get annoying? |
| **Tester** | What happens when somebody does it wrong? |
| **Producer** | What are we *not* going to do? |

The last hat is the one beginners forget to buy.

> **Try It Yourself (5 mins):** Pick a game you know well. For each hat in the table, write one sentence about a decision that person must have made. Then name one feature the game *doesn't* have that players might have asked for. Why might the producer have said no?

### 2. What a Game Is: Goals, Loops and Feedback

People have argued for decades about the definition of "game." You don't need to win that argument. You need a working model that helps you fix things, and this one does: **a player wants something, does something about it, sees what happened, and wants something else.**

#### The Four Pieces

- **A goal.** Reach the top, survive, make the garden pretty. The game can hand it over, or the player can invent it. If neither happens, the player puts the controller down.
- **Actions (verbs).** Jump, aim, trade, plant. A useful exercise is to describe your game using only verbs. If the list is long, your game is big. If the verbs are dull, no amount of story saves them.
- **Rules and obstacles** that make the goal take some doing. A game with no resistance is a slideshow.
- **Feedback.** The game answers every action, right away, in a way the player can see, hear or feel. Without feedback the player can't learn, and learning is a large part of what fun is.

#### Loops Inside Loops

Those pieces form a **core loop**, the thing the player does over and over. Good games usually stack several loops of different lengths. Here are the ones in the game we'll build:

```mermaid
flowchart TD
    A["Seconds: spot a ledge, jump, land"] --> B["Half a minute: reach a lamp, the tide holds still, breathe"]
    B --> C["Two minutes: finish a tower or drown trying"]
    C --> D["Ten minutes: unlock the next tower, beat your best time"]
    D -- "one more go" --> A
```

*Figure 1. Nested loops. The innermost one has to be pleasant on its own, because the player will repeat it hundreds of times.*

If you remember one thing from this section, make it this: **build and polish the innermost loop first.** If jumping isn't enjoyable in an empty gray room, a skill tree won't rescue it.

#### Interesting Decisions

A decision is interesting when the options are different, the consequences matter, and the answer isn't obvious. "Take the red potion or the blue one?" with no information is a coin toss. "Take the short jump past the crab, or the long way around with the water rising?" is a decision, because you know the trade-off and have to judge yourself.

When a playtester says "it got boring," look for the place where the decisions ran out. When a tester says "it's unfair," look for a place where the consequence arrived without the information.

#### Different Players Want Different Things

Some people want mastery, some want a story, some want to be with friends, some want to decorate a house in peace. None of them is wrong. Decide who your game is for, and write that down, because it settles arguments later. "It's for people who like short, tense climbs and have ten minutes" rules out a surprising number of features.

> **Try It Yourself (8 mins):** Take tic-tac-toe. (a) Write its goal, verbs, obstacles and feedback in one line each. (b) Two careful adults always draw. Which of the pieces has run out? (c) Change *one* rule to bring interesting decisions back, and play it with somebody.

### 3. Scope: Why First Games Die

Almost every first game dies the same way. It isn't killed by a bug. It's killed by a plan: the open-world survival crafting game with multiplayer, from a team of one, with evenings free.

#### The Arithmetic of Too Much

Say you want 10 enemy types, 8 weapons and 6 worlds. That isn't 24 things. Each enemy has to work with each weapon in each world: $10 \times 8 \times 6 = 480$ combinations that can look wrong, sound wrong or break. Content adds up; **interactions multiply.** That's why "just one more weapon" is never just one.

And the build itself is only part of the job. Menus, options, saving, pausing, sound, controller support, testing, store pages and trailers show up in every game, whatever its size. A very small game still needs all of them, which is exactly why your first game should be very small.

#### What "Small" Means

A good first project:

- has **one core verb** and one twist on it;
- can be **played start to finish in a few minutes**;
- fits its whole design on **one page** (you'll see one in Section 24);
- uses art you can make yourself, or simple shapes;
- could be finished in a few weekends, if your estimate were right. It won't be. Double it, and check it still sounds bearable.

Classics are ideal practice precisely because the design is already solved: a brick breaker, a snake, a one-screen shooter. Clone one privately to learn, then change a rule to make it yours. (In US law, copyright doesn't cover a game's idea or its method of play, but it does cover art, music, code and characters, and names are often trademarks. So don't publish an exercise clone wearing somebody else's branding.)

#### The Vertical Slice and the Horizontal Trap

There are two ways to build 20% of a game. The *horizontal* way finishes all the menus, then all the enemies, then all the levels; for most of the project nothing is playable. The *vertical* way makes one short stretch complete: one level, one enemy, real sound, real ending. That's a **vertical slice**. It's playable early, it shows whether the idea works, and if life gets in the way you can stop there and ship something.

```mermaid
flowchart LR
    A["Idea"] --> B["Ugly prototype (days)"]
    B --> C{"Fun with gray boxes?"}
    C -- "no" --> A
    C -- "yes" --> D["Vertical slice"]
    D --> E["Content, one piece at a time"]
    E --> F["Feature freeze: only fixes"]
    F --> G["Ship"]
```

*Figure 2. The path that finishes. Throwing away a prototype is a success: you spent days instead of months finding out.*

#### Three Tools That Keep You Honest

1. **The cut list.** Every time you have a great idea, write it on a list called "Later." You aren't killing it, so it doesn't hurt. Most entries will look unnecessary a week on.
2. **A feature freeze date.** After it, you only fix and polish. No exceptions for "quick" things.
3. **A game jam.** A jam is an event where everyone makes a game in a fixed time, often a weekend, usually around a theme. The deadline does the cutting for you. itch.io lists many at any given moment, and the results are expected to be rough.

> [!TIP]
> **Can't decide what to make?** Write down five ideas in ten minutes, then pick the one you could explain to a stranger in a single sentence. Save the epic for game number six.

> **Try It Yourself (10 mins):** Take your dream game. (a) Count its enemies, items and places, and multiply them. (b) Now cut until the design has one verb, one obstacle and one place. (c) Write the one-sentence version. Is there still something in it you'd want to play? If so, that's your first game.

### 4. Choosing an Engine

An **engine** is the reusable part of a game: drawing, sound, input, physics, asset loading, an editor, and buttons that export to different devices. You could write your own, and it's a wonderful way to learn how engines work. It's also a well-known way to never finish a game. If the goal is a game, use an engine.

#### The Contenders, Fairly

| Engine | Language | Good at | Money and license (December 2026) |
| :--- | :--- | :--- | :--- |
| **Godot** 4.8 | GDScript, C#, C++ | 2D of any size, small to mid-size 3D, learning, quick iteration | Free and open source under the MIT license. No royalties, no revenue limit. |
| **Unity** 6.7 LTS | C# | Mobile, 2D and 3D, a huge asset store, many job listings | *Personal* is free below \$200,000 in revenue and funding over the last 12 months. *Pro* is about \$2,310 per seat per year. |
| **Unreal** 5.8 | C++, Blueprint (visual) | High-end 3D, film-like lighting, large teams | Free to start. 5% royalty on a game's lifetime gross revenue above \$1 million, with a reduced 3.5% rate for qualifying games that also launch on the Epic Games Store. |
| **GameMaker** | GML, visual | 2D, beginners, fast results | Free for non-commercial use. About \$100 once for a commercial license. Consoles need a subscription. |
| **Phaser** 4 | JavaScript, TypeScript | 2D games that live on a web page | Free and open source. A code library, not an editor. |

*(Terms are simplified and change often. Unity announced, then in 2024 cancelled, a per-install "runtime fee," which is a good reminder to read the current terms on the owner's site before you build a business on them.)*

Others deserve a mention: **Defold**, **Construct**, **RPG Maker**, **Ren'Py** for visual novels, **Bevy** for Rust fans, **three.js** for 3D on the web, and **LÖVE** and **raylib** if you prefer a library to an editor. *The "Pro Enough" Guide to JavaScript* is a good base for the web route, and *The "Pro Enough" Guide to Rust* for Bevy.

#### How to Choose Without a Holy War

- **Making a first game, or a 2D game?** Godot. It's a small download, it opens fast, and nobody can change the terms under a version you already have.
- **Want to work at a studio?** Look at the job listings where you want to live. Many ask for Unity or Unreal by name. Skills transfer, but a portfolio in the right engine opens doors.
- **Making a realistic 3D game with a team?** Unreal is hard to beat.
- **Aiming at a console?** Any route involves being approved by the platform owner and signing a confidentiality agreement. Unity, Unreal and GameMaker offer console exports to approved developers. Godot's console tools can't be published openly, so they have come through third-party companies; in December 2026 one of them, W4 Games, donated its PlayStation 5 and Xbox Series tools to the Godot Foundation, which plans to offer them free to approved developers sometime in 2027.
- **Already know one?** Use that one. Finishing beats switching.

The honest secret is that the ideas in this guide (loops, state machines, coyote time, playtesting) are the same in all of them. Engines are cars. Learn to drive.

#### Where Does AI Fit?

AI assistants can write a lot of game code, and image, sound and 3D generators can fill a scene. They're useful, and *The "Pro Enough" Guide to Creating with AI* covers the asset side, licenses and disclosure included. Two cautions belong here. First, assistants often mix up Godot 3 and Godot 4, whose code looks alike but isn't compatible, so check every answer against the docs for your version. Second, no assistant can tell you whether your game is fun. That takes a person and a chair.

> **Try It Yourself (10 mins):** Write down your one-sentence game from Section 3 and answer: 2D or 3D? Where will people play it? Will you sell it? Do you know a language already? Use the table to choose an engine, and write one line saying why. Stick with it until something is finished.

### 5. Setting Up Your Game Dev Lab

Let's get to something moving on screen. This takes about 15 minutes, most of it downloading.

#### Install Godot

Download the **standard** version (not .NET) from [godotengine.org](https://godotengine.org/download) for your system. There's no installer to speak of: on Windows and Linux it's a single program you unzip and run, and on a Mac you drag the app to Applications. Steam and package managers such as Homebrew carry it too.

The .NET version adds C#. Skip it for now: as of version 4.8, C# projects made with Godot 4 still can't be exported to the web, and most tutorials use **GDScript**, a language built for the engine that reads a lot like Python.

To run the commands in this guide, your terminal has to find the program. If typing `godot --version` doesn't work, use the full path to it, or set up an alias (*The "Pro Enough" New User's Guide to Linux* shows how). On a Mac the program inside the app is `/Applications/Godot.app/Contents/MacOS/Godot`.

#### Your First Moving Thing

Open Godot, create a new project in an empty folder, and choose the **Compatibility** renderer, which runs on the most devices and is the only one that works on the web. Make a new scene whose root is a **Node2D**, attach a new script to it, and replace the script's contents with this:

```gdscript
extends Node2D

@export var speed := 300.0


func _process(delta: float) -> void:
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	position += direction * speed * delta


func _draw() -> void:
	draw_rect(Rect2(100, 100, 48, 48), Color("ea580c"))
```

Save the scene, run it, and push the arrow keys. An orange square slides around. That's a game with no goal, no obstacles and no feedback, but the player is already in charge.

Read it from the top. `extends Node2D` says this script *is* a 2D thing with a position. `@export` puts `speed` in the editor's Inspector, so you can tune it without touching code. The engine calls `_process` once for every frame it draws, and `delta` is how many seconds went by since the last one. `_draw` paints the square. Section 6 explains why `delta` is there, and what goes wrong without it.

#### GDScript in One Minute

If you know Python, you know most of it. The main differences:

| You want | GDScript |
| :--- | :--- |
| A variable whose type is worked out for you | `var lives := 3` |
| A variable with a stated type | `var target: Node2D` |
| A constant | `const GRAVITY := 980.0` |
| A function | `func jump(height: float) -> void:` |
| A list and a dictionary | `[1, 2, 3]` and `{"key": 5}` |
| Reach a child node | `$Sprite` or `get_node("Sprite")` |
| Give a script a name others can use | `class_name Player` |
| Indentation | tabs, by convention |

Write types wherever you can. The editor catches more mistakes, the autocomplete gets better, and typed code runs somewhat faster.

#### Running Without a Window

Godot can run with no window at all, which makes automated tests possible. The `code/lab/` folder has several small experiments that work this way. From that folder:

```bash
godot --headless --path . -s bag.gd
```

```text
pure random: longest wait 28 draws
shuffle bag: longest wait 7 draws
```

(Section 18 explains what that one is measuring.) To play the finished game from this guide instead, open the `code/wick/` folder as a project in the editor and run it.

> [!NOTE]
> **Import first.** The first time a project is opened, Godot converts its images and sounds and notes which scripts have a `class_name`. If you run a freshly downloaded project from the command line and see a wall of "not declared in the current scope" errors, it hasn't been imported yet. Fix it with `godot --headless --path . --import`, then try again.

> **Try It Yourself (15 mins):** With the moving square running: (a) change `speed` in the Inspector, not in the code. (b) Delete `* delta` from the movement line and run it. What happens, and why? Put it back. (c) Predict how far the square moves in half a second at the default speed, then work out how many frames that is at 60 frames per second.

## Part 2: The Machine Under the Game

### 6. The Game Loop and Delta Time

Most programs wait. A word processor sits still until you press a key. A game never waits: even when you do nothing, the water rises, the music plays and the enemy walks its patrol. Underneath is one of the oldest patterns in the business, the **game loop**.

```mermaid
flowchart LR
    I["Read input"] --> U["Update the world"]
    U --> D["Draw it"]
    D --> W["Wait for the screen"]
    W --> I
```

*Figure 3. One lap is one frame. At 60 frames per second a lap lasts 16.7 milliseconds, and everything has to fit.*

Your engine owns this loop. You don't write it; you fill in functions that it calls. In Godot, `_process(delta)` runs once per drawn frame and `_physics_process(delta)` runs at a steady rate, 60 times per second unless you change it.

#### Why `delta` Exists

Suppose you move a character 5 pixels every frame. On a 60 Hz screen that's 300 pixels per second. On a 144 Hz screen the same code gives 720, and the game is suddenly unplayable for the person with the *better* computer. Old PC games really did run too fast on newer machines for reasons like this.

The cure is to state speeds in units per *second* and multiply by the time that has passed:

$$\text{distance} = \text{speed} \times \Delta t$$

At 300 pixels per second, a 60 Hz frame moves $300 \times \frac{1}{60} = 5$ pixels and a 144 Hz frame moves about 2.08. Different steps, same second.

A quick test for whether something needs `delta`: does it describe a **rate** (per second), or a **one-time event**? Movement, timers and fuel burn are rates. A jump's launch speed, a 10-point hit and a sound effect happen once, so multiplying them by `delta` is a bug.

#### The Trap: `lerp` Every Frame

A very common line for smooth following looks like this:

```gdscript
camera_x = lerpf(camera_x, player_x, 0.1)  # frame-rate dependent!
```

"Go 10% of the way each frame" sounds harmless, but more frames per second means more helpings of 10%. The fix is a formula that knows about time:

```gdscript
camera_x = lerpf(camera_x, player_x, 1.0 - exp(-6.0 * delta))
```

The number 6 is how eager the motion is, and higher is snappier. `code/lab/feel.gd` runs both for half a second toward a target 100 units away:

```text
 30 fps  lerp(a, b, 0.1): 79.4   with exp(-6 dt): 95.0
 60 fps  lerp(a, b, 0.1): 95.8   with exp(-6 dt): 95.0
144 fps  lerp(a, b, 0.1): 99.9   with exp(-6 dt): 95.0
```

![Two plots of distance covered against time. With a fixed 0.1 per frame, the 144 fps curve rises much faster than the 30 fps curve. With the exponential formula, the two curves lie on top of each other.](figures/smoothing.svg)

*Figure 4. The same smoothing at 30 and 144 frames per second. On the right, both machines get the same game.*

Why does it work? Shrinking the remaining distance by a factor $e^{-6\Delta t}$ each frame multiplies nicely: two half-steps give $e^{-3\Delta t}\cdot e^{-3\Delta t} = e^{-6\Delta t}$, exactly one full step. If that rings a bell, it's exponential decay, straight out of *The "Pro Enough" Guide to Differential Equations*.

> **Try It Yourself (5 mins):** (a) A fuel tank burns 12 units per second. How much burns in one frame at 60 fps, and at 144 fps? (b) Which of these need `delta`: a countdown timer, adding 50 points for a coin, drifting clouds, setting `velocity.y` at the start of a jump? (c) In `feel.gd`, change 6 to 12 and predict whether the last column goes up or down before you run it.

### 7. Fixed Timestep and Interpolation, Worked

Multiplying by `delta` makes speeds agree. It doesn't make *everything* agree, and this section is about the leftovers.

#### The Problem: Step Size Changes the Answer

A computer moves a jump in small straight steps, and the size of the steps changes the shape of the curve. Here is one jump, designed to rise 150 pixels, simulated with a single step per drawn frame (`code/lab/loop.gd`):

```text
Same jump, one step per drawn frame:
    20 fps  peak 130.9 px
    30 fps  peak 137.1 px
    60 fps  peak 143.5 px
   144 fps  peak 147.3 px
  1000 fps  peak 149.6 px
```

The code multiplies by `delta` perfectly and still, a player at 30 fps can't reach a ledge at 145 pixels while a player at 144 fps can. Physics engines suffer more: a stack of crates can sit quietly at one step size and explode at another.

#### The Fix: Rules at a Steady Beat

Don't let the drawing rate choose the step. Keep a pool of time that hasn't been simulated yet. Each frame, pour in the time that passed, then take out fixed-size steps until less than one is left:

```gdscript
const STEP := 1.0 / 60.0
pool += minf(frame_time, 0.25)
while pool >= STEP:
	previous = current
	current = simulate(current, STEP)
	pool -= STEP
```

The `minf` matters. If the computer freezes for three seconds, the loop would owe 180 steps, which take time to run, which makes the next frame late, which adds more steps. That's nicknamed the *spiral of death*. Capping the debt means the game slows down briefly instead of locking up.

![A timeline. Blue squares show rule ticks every 16.7 milliseconds. Orange diamonds show drawn frames at uneven times. Arrows show which ticks each frame ran: 1, 1, 1, 2 and 1.](figures/timestep.svg)

*Figure 5. Rules tick like a metronome. Frames arrive when they arrive, and run however many ticks are due.*

#### The Leftover, and Interpolation

Frames and ticks don't line up, so some time is usually left in the pool. If you just draw `current`, an object moves by one tick on some frames and two on others, and the eye reads that as stutter. **Interpolation** draws a blend between the last two ticks, using the leftover as the mix:

$$\text{drawn} = \text{previous} + (\text{current} - \text{previous}) \times \frac{\text{leftover}}{\text{step}}$$

Work one through. An object moves 300 pixels per second, 5 per tick. The first frame takes 21 ms: one tick runs (16.7 ms), so previous is 0 and current is 5, with 4.3 ms left over. The blend is $4.3 / 16.7 = 0.26$, so we draw it at $0 + 5 \times 0.26 = 1.3$. Here's the rest, from the same script:

```text
  frame 21 ms  steps 1  leftover  4.3 ms  draw at   1.3 px
  frame 25 ms  steps 1  leftover 12.7 ms  draw at   8.8 px
  frame 19 ms  steps 1  leftover 15.0 ms  draw at  14.5 px
  frame 34 ms  steps 2  leftover 15.7 ms  draw at  24.7 px
  frame 16 ms  steps 1  leftover 15.0 ms  draw at  29.5 px
```

Check the second line: 25 ms passed and the object moved $8.8 - 1.3 = 7.5$ pixels, exactly 300 per second. The picture is smooth again. The price is that you always see the world about one tick late (up to 16.7 ms), a trade most games accept.

#### You Get This for Free

Godot already does all of this. Put game rules in `_physics_process`, turn on **Physics Interpolation** in the project settings (it's off by default), and drawn positions are blended for you. Unity's `FixedUpdate` and Unreal's physics substepping settings address the same problem. Two habits go with it:

- **When you teleport something**, call `reset_physics_interpolation()` on it, or it will visibly streak across the screen for one tick.
- **Don't move physics objects in `_process`.** Rules in the physics function, decoration in the frame function.

> **Try It Yourself (8 mins):** (a) With 60 Hz ticks, the pool holds 5 ms and a 40 ms frame arrives. How many ticks run, and how much is left? (b) Previous is 90, current is 96, leftover is 8.35 ms. Where do you draw? (c) If `minf(frame, 0.25)` weren't there, how many ticks would a two-second freeze owe?

### 8. Input: Actions, Dead Zones and Good Manners

Input is where the player touches your game. If it's late, wrong or picky, nothing else you do will feel right.

#### Name Actions, Not Keys

Never ask "is the Space key down?" in gameplay code. Ask "is **jump** down?" and keep a table elsewhere that says which keys and buttons mean jump. In Godot that table is the **Input Map**. You get controller support and remapping almost for free, and the code reads like the design.

```gdscript
var wish := Input.get_axis("move_left", "move_right")   # -1, 0 or 1, or between on a stick
if Input.is_action_just_pressed("jump"):
	start_jump()
```

Three questions you can ask about a button: is it *held*, was it *just pressed*, was it *just released*? Mixing up the first two is the classic bug where holding a key fires sixty times a second.

For letter keys, bind **physical** positions, not printed letters. The four keys labeled W, A, S, D on a US keyboard sit in the same place on a French one, but say Z, Q, S, D. Our project uses `physical_keycode` for that reason.

#### Dead Zones

An analog stick at rest rarely reports exactly zero. It wobbles, and older sticks lean. Read it raw and your character drifts off a ledge while the player is getting a drink. A **dead zone** ignores small readings. There's a right way and a common way:

![Left: a stick's circle with a hatched circular dead zone in the center and a dashed cross showing the per-axis version. Right: a plot of game input against stick tilt. The cut-only line jumps from 0 to 0.2, while the rescaled line starts smoothly at 0.](figures/deadzone.svg)

*Figure 6. A per-axis dead zone (dashed cross) makes nearly straight pushes snap to straight, and cutting without rescaling makes slow movement impossible.*

The better one measures the *length* of the stick's push, and then stretches what's left so motion starts from zero:

```gdscript
static func radial(raw: Vector2, inner := 0.2, outer := 0.95) -> Vector2:
	var size := raw.length()
	if size <= inner:
		return Vector2.ZERO
	var scaled := clampf((size - inner) / (outer - inner), 0.0, 1.0)
	return raw / size * scaled
```

The outer limit is there because some worn sticks can't reach a full 1.0. Work one example: a push of 0.5 becomes $(0.5 - 0.2)/(0.95 - 0.2) = 0.4$. Godot's `Input.get_vector` does a radial dead zone for you when you use actions. We write our own here so you can see it, and so it can be tested. (A side-scroller that only uses left and right can fairly prefer a per-axis zone, because small vertical wobble doesn't matter to it.)

#### Forgive the Player

People don't press buttons on the exact frame they mean to. Two tiny kindnesses fix most of it:

- **Coyote time:** for a moment after walking off a ledge, you can still jump. It's named after the cartoon character who doesn't fall until he looks down.
- **Jump buffering:** if you press jump slightly *before* landing, the game remembers and jumps when you touch down.

Neither is noticed when it's there. Both are felt when missing, as "the game ate my jump." They're just two stopwatches:

```gdscript
## Call once per physics tick. Returns true on the tick a jump should start.
func tick(delta: float, on_floor: bool, pressed: bool) -> bool:
	_since_ground = 0.0 if on_floor else _since_ground + delta
	_since_press = 0.0 if pressed else _since_press + delta
	if _since_press <= buffer_time and _since_ground <= coyote_time:
		_since_press = INF
		_since_ground = INF
		return true
	return false
```

Setting both clocks to `INF` after a jump is what stops an accidental double jump. Our game uses 0.10 seconds of coyote time and 0.12 of buffer. Around a tenth of a second is a sensible start: long enough to help, short enough that nobody sees the character hanging in the air. The designers of *Celeste* wrote a short public article about these and other forgiving tricks; it's in Appendix C.

> **Try It Yourself (8 mins):** (a) Using `radial`, what do pushes of 0.15, 0.575 and 1.0 become? (b) At 60 ticks per second, how many ticks is 0.10 seconds of coyote time? (c) In `code/wick/logic/jump_assist.gd`, set both times to 0, play a tower, and describe the difference in words a player would use.

### 9. Scenes, Nodes and Signals

A game holds hundreds of things that each do a bit. How you arrange them decides whether month three is pleasant.

#### Everything Is a Tree

In Godot, the smallest building block is a **node**: a sprite, a sound, a timer, a collision shape. Nodes nest inside nodes, and a saved branch is a **scene**. Scenes can hold other scenes, so a "crab" scene is made once and placed a dozen times.

```mermaid
flowchart TD
    M["Main (the flow of the game)"] --> W["World (one climb)"]
    M --> H["Hud"]
    M --> E["Menu"]
    W --> P["Player"]
    W --> L["Lamp x 3"]
    W --> C["Crab x 2"]
    W --> K["Camera"]
    P --> S["Collision shape"]
```

*Figure 7. The tree for the first tower of our game. A child moves when its parent moves, and disappears when its parent is freed.*

Unity calls the pieces GameObjects and components, and Unreal calls them actors and components. The idea is the same: **build big things from small parts** instead of from deep family trees of classes. A door that can burn is a door *with* a "burnable" part, not a `BurnableDoor` that inherits from `Door` that inherits from `Thing`.

#### The Life of a Node

The engine calls these at the right moments, if you write them:

| Function | When | Use it for |
| :--- | :--- | :--- |
| `_ready()` | once, after its children are ready | setup, connecting signals |
| `_process(delta)` | every drawn frame | animation, reading state for display |
| `_physics_process(delta)` | every fixed tick | movement and rules |
| `_unhandled_input(event)` | when input arrives that no menu used | pause, one-off keys |
| `queue_free()` | you call it | remove safely at the end of the frame |

#### Signals: Shout, Don't Reach

When a lamp is lit, the tide should pause, a sound should play, a counter should tick up, and a caption should appear. The clumsy approach has the lamp find each of those and poke it. Now the lamp can't exist without a tide, a HUD and a sound system, and it can't be tested alone.

The better way: the lamp announces what happened, and whoever cares is listening. Godot calls this a **signal**; elsewhere it's an *event* or the *observer pattern*.

```gdscript
# In lamp.gd
signal lit(lamp: Lamp)

func _on_body_entered(body: Node2D) -> void:
	if body is Player and not is_lit:
		is_lit = true
		queue_redraw()
		lit.emit(self)
```

```gdscript
# In world.gd, where lamps are created
lamp.lit.connect(_on_lamp_lit)
```

A handy rule: **call down, signal up.** A parent may call functions on its children, because it made them and knows they're there. A child tells the outside world things by signal, because it shouldn't assume who's out there.

#### Autoloads: Global on Purpose

A few things belong to the whole game: settings, sound, the save file. Godot can load a script or scene at startup and keep it alive under a global name, called an **autoload**. Our game has exactly two, `Settings` and `Sound`. Treat them like hot sauce. When everything is global, anything can change anything, and you'll spend evenings finding out what did.

> **Try It Yourself (6 mins):** For a game where picking up a key opens a door: (a) draw the scene tree. (b) Which node emits a signal, and what is it called? (c) Who connects it to the door? (d) What would break if the key called `get_node("../../Door").open()` and you moved the door into another room?

### 10. State Machines: Ending the `if` Jungle

A crab in our game walks, rests at the end of a ledge, spots the player, raises its claws in warning, then charges. A first attempt usually looks like a pile of flags: `is_walking`, `is_angry`, `is_resting`. Three flags have eight combinations, and most of them make no sense. What does walking-angry-resting mean? Every bug report will be one of the nonsense combinations.

A **finite state machine** says: you're in exactly *one* state at a time, and here are the ways out of it.

```mermaid
stateDiagram-v2
    [*] --> PATROL
    PATROL --> REST: reached the edge
    REST --> PATROL: after 0.5 s
    PATROL --> WARN: sees the player
    WARN --> CHARGE: after 0.45 s
    CHARGE --> REST: edge, or after 0.8 s
```

*Figure 8. The crab's whole mind. If an arrow isn't drawn, it can't happen.*

In code it's an `enum`, a variable, and a `match`:

```gdscript
enum State { PATROL, REST, WARN, CHARGE }

func enter(next: State) -> void:
	state = next
	time_in_state = 0.0
```

```gdscript
match state:
	State.WARN:  # claws up: the player's chance to react
		if time_in_state >= 0.45:
			enter(State.CHARGE)
	State.CHARGE:
		if at_edge or time_in_state >= 0.8:
			direction = -direction
			enter(State.REST)
		else:
			return direction * CHARGE_SPEED
```

Notice `time_in_state`. One clock that resets on every change replaces a drawer full of timers. Notice too that *all* changes go through `enter`, so there's one place to put a `print` when you're hunting a bug.

#### Use Them Everywhere

- **The game itself** is a state machine: title, playing, paused, result. Our `main.gd` has an `enum Screen` for exactly that, so "pause pressed on the title screen" is simply ignored.
- **Animation** systems are state machines with blending.
- **Bosses** are state machines with better music.

State machines get awkward when states multiply, or when two concerns overlap, such as running while reloading. Use two small machines side by side for the second. For the first, Section 17 introduces behavior trees.

> **Try It Yourself (10 mins):** Design a state machine for a traffic light with a pedestrian button. (a) List the states and draw the arrows with their conditions. (b) What happens when the button is pressed during a walk signal? Is there an arrow? (c) How many meaningless combinations would four true/false flags have allowed, if only four states are real?

### 11. Spaces, Screens and Pixels: 2D and 3D Basics

#### Which Way Is Up?

In Godot 2D, and on most screens, the origin is at the **top left**, X grows to the right, and **Y grows downward**. So jumping means a *negative* velocity, and a higher ledge has a smaller Y. It's awkward for about a day. In our game's code you'll see `ledge.center.y - rise` wherever something goes up.

In Godot 3D, Y points up, X right, and "forward" is negative Z. Unity and Unreal each do something different. *The "Pro Enough" Guide to 3D Math & Transformations* has a whole section on the mess, plus the matrices and quaternions behind it.

#### Vectors You'll Use Every Day

Four small tools cover most 2D gameplay:

| You want | Code | Why |
| :--- | :--- | :--- |
| The direction from me to the target | `(target - position).normalized()` | subtract, then make it length 1 |
| How far away it is | `position.distance_to(target)` | Pythagoras |
| Is it in front of me? | `facing.dot(to_target) > 0.0` | positive means the same general way |
| The same speed on diagonals | `Input.get_vector(...)`, or `limit_length(1.0)` | pressing two keys gives length 1.41 |

The last one is a classic bug: without it, running diagonally is 41% faster.

#### Local and Global

A node's `position` is relative to its parent, and `global_position` is relative to the world. A sword's local position might be "30 pixels from the hand" wherever the hand goes. When something appears in a strange place, check whether you mixed these two up. It's nearly always that.

#### Screen Sizes

Players have phones, ultrawide monitors and handhelds. Choose a **base resolution**, design for it, and let the engine scale. In Godot's project settings, our game uses 1280 × 720, stretch mode `canvas_items` (text stays sharp when scaled) and aspect `expand` (wide screens see more at the sides, with no black bars).

- **Pixel art** wants whole-number scaling, so pixels stay square, and *nearest* texture filtering, so they stay crisp.
- **Everything else** wants smooth scaling.
- **Decide whether seeing more is an advantage.** In a competitive game, a wider view is power. In ours, extra width shows only empty sea air.
- Keep important things out of the corners, where phone cameras and rounded screens live.

#### 2D or 3D?

2D isn't "easy mode," but it removes whole categories of work: no lighting setup, no camera getting stuck behind a wall, no rigging. A 3D game can take several times longer to reach the same state of finish. For your first game, choose 2D, or 3D with a fixed camera and simple shapes. When you're ready, *The "Pro Enough" Guide to 3D Modeling* covers making assets, budgets and export settings.

> **Try It Yourself (6 mins):** (a) A player at (200, 500) wants to reach a lamp at (500, 100) in Godot 2D. What's the direction vector, normalized? Is the lamp above or below? (b) What's the length of the input when Right and Down are both held without normalizing? (c) An enemy faces (1, 0), and the player is at offset (−3, 4) from it. Is the player in front?

### 12. Movement and Jumping by Design

Most tutorials hand you a gravity number and tell you to fiddle. You end up nudging two values that both change everything. There's a nicer way: decide how the jump should *feel*, then calculate the physics.

#### From Feel to Physics

A designer can picture two things: how **high** the jump goes, $h$, and how **long** it takes to reach the top, $t$. School physics gives the rest. Speed falls steadily from $v$ to zero, so the average is $v/2$, and height is average speed times time:

$$h = \frac{v\,t}{2} \quad\Rightarrow\quad v = \frac{2h}{t}, \qquad g = \frac{v}{t} = \frac{2h}{t^2}$$

For Wick, $h = 150$ pixels (a bit over three times the robot's height) and $t = 0.38$ seconds:

$$v = \frac{2 \times 150}{0.38} = 789.5\ \text{px/s}, \qquad g = \frac{2 \times 150}{0.38^2} = 2077.6\ \text{px/s}^2$$

Now "higher" and "floatier" are two separate knobs. If those formulas feel like magic, *The "Pro Enough" Guide to Physics* derives them slowly.

#### Three Tweaks That Make It Feel Good

![Three jump arcs plotted as height against distance. The solid blue arc has stronger gravity on the way down and lands at about 225 pixels. The dotted gray arc is symmetrical and lands at 250. The dashed orange arc is shorter because the button was released early.](figures/jump.svg)

*Figure 9. Wick's jump at a full run. The shape comes from three design choices, not from realism.*

1. **Fall faster than you rise.** Multiplying gravity by 1.6 on the way down removes the balloon feeling. Real objects don't do this, and players don't care.
2. **Let go to stop short.** If the button is released while rising, cut the upward speed (we keep 45%). One button now gives a range of jumps.
3. **Cap the falling speed.** It keeps long falls readable, and it helps with the tunneling problem in the next section.

Here's the heart of the player script:

```gdscript
var gravity := JumpMath.gravity(jump_height, time_to_apex)
if velocity.y > 0.0:
	gravity *= fall_multiplier
velocity.y = minf(velocity.y + gravity * delta, max_fall_speed)

if assist.tick(delta, is_on_floor(), Input.is_action_just_pressed("jump")) and _stun <= 0.0:
	velocity.y = -JumpMath.launch_speed(jump_height, time_to_apex)
if Input.is_action_just_released("jump") and velocity.y < 0.0:
	velocity.y *= jump_cut
```

#### Horizontal Motion

Setting the speed instantly feels robotic. Easing toward the target speed feels like a creature with weight:

```gdscript
var accel := ground_accel if is_on_floor() else air_accel
velocity.x = move_toward(velocity.x, wish * run_speed, accel * delta)
```

With 3,000 px/s² on the ground and a top speed of 330 px/s, full speed takes $330/3000 = 0.11$ seconds: quick, but not instant. The air value is lower, so a jump is a small commitment.

#### How Far Can I Jump?

Level design needs this number. Time in the air is the rise plus the fall. Landing on a ledge $r$ pixels higher than the takeoff shortens the fall:

$$T = t + \sqrt{\frac{2(h - r)}{1.6\,g}}$$

For flat ground, $T = 0.38 + 0.30 = 0.68$ seconds, and at 330 px/s that crosses about 225 pixels. For a ledge 100 pixels up, it's 0.55 seconds and about 183 pixels. The tower generator in Section 27 uses exactly this function to promise that every jump is possible.

> [!NOTE]
> **Theory and practice differ a little.** Measured in the running game, Wick's jump peaks at 156.7 pixels, not 150, because the engine moves in steps and the first one uses the full launch speed. The error is about half a tick of launch speed, $789.5 / 120 = 6.6$ pixels, and always the same, thanks to the fixed timestep. Know it's there, and leave margins in your levels.

> **Try It Yourself (8 mins):** (a) You want a floaty moon jump: 200 pixels high, 0.8 seconds to the top. Find $v$ and $g$. (b) At what horizontal distance does it reach the top, with a run speed of 250? (c) Change `jump_height` and `time_to_apex` on the Player in the editor and play a tower. Which changed the feel more?

### 13. Physics and Collision (and Why Bullets Go Through Walls)

#### Four Kinds of Body

| Godot node | Who moves it | Use it for |
| :--- | :--- | :--- |
| **StaticBody2D** | nobody | floors and walls |
| **CharacterBody2D** | your code | players and most enemies |
| **RigidBody2D** | the physics engine | crates, debris, balls |
| **Area2D** | anything; it only *detects* | pickups, hurt zones, triggers |

Beginners often build the player from a rigid body because it sounds more physical. Then they fight it for weeks: it slides, tips over and bounces. Players want an obedient character, not a realistic one. Use a character body and write the movement you want.

#### Shapes, Layers and Masks

Collision shapes should be **simpler than the art**: a box or capsule around the body, ignoring the hat. Be generous in the player's favor. Make hazards a little *smaller* than they look and pickups a little *bigger*. Nobody has ever complained that a spike missed them.

**Layers** say what I am, and **masks** say what I look for. In our game the world is layer 1, the player layer 2 and things (lamps and crabs) layer 3. A crab's mask contains only the player, so crabs ignore each other, and the engine skips a lot of pointless checks. When a collision mysteriously doesn't happen, check these two first.

**One-way platforms** collide only when you come from above. Our ledges use them, so you can jump up through a ledge and land on it.

#### Tunneling

A wall is 10 pixels thick. A bullet moves 3,000 pixels per second, which is 50 pixels per tick. On one tick it's in front of the wall, and on the next it's behind. At no tick was it *in* the wall, so as far as a simple check is concerned, nothing happened.

![Top: dots at 0, 50 and 100 pixels and a cross at 150, past a thin hatched wall at 120. Bottom: the whole path is shaded and the last dot stops against the wall.](figures/tunnel.svg)

*Figure 10. Checking only where things land misses thin walls. Checking the path between doesn't.*

`code/lab/tunnel.gd` fires real bodies at a real wall in Godot:

```text
rigid body     500 px/s  8 px per tick  ccd off    stopped at the wall
rigid body    3000 px/s  50 px per tick  ccd off    went THROUGH
rigid body    3000 px/s  50 px per tick  ccd ray    stopped at the wall
rigid body    3000 px/s  50 px per tick  ccd shape  went THROUGH
character     3000 px/s  move_and_collide          stopped at the wall
```

*(Some lines trimmed; the 6,000 px/s results match the 3,000 ones.)* Your choices, roughly in order:

1. **Move by sweeping.** `move_and_slide` and `move_and_collide` check the whole path, so character bodies are safe.
2. **For bullets, don't use a body at all.** Cast a ray from the old position to the new one and see what it hits.
3. **Turn on continuous collision detection (CCD)** for fast rigid bodies. Then test it. In this experiment on 4.7.2, the *cast ray* mode worked and the *cast shape* mode did not, which the setting's name would never have told you.
4. **Thicken the walls or cap the speed.** Boring and effective.

Whether a bullet tunnels depends on where its steps happen to land. With the wall moved to 1,000 pixels, the 50-pixel steps landed exactly in it and everything was stopped. That's why this bug "only happens sometimes."

> **Try It Yourself (8 mins):** (a) At 60 ticks per second, how fast can an 8-pixel bullet go and still be certain to touch a 10-pixel wall on some tick? (The bullet and wall overlap for a stretch of 18 pixels.) (b) Which body type fits a rolling boulder, a coin, a locked gate, a ghost that walks through walls? (c) Run `tunnel.gd` with the wall's X changed to 1005. What changes?

### 14. Cameras

The camera decides what the player knows. A good one is never mentioned in a review.

#### Follow, but Not Too Closely

Gluing the camera to the player transmits every twitch to the whole screen, which is tiring at best and nauseating at worst. Three tools soften it:

- **Smoothing:** move part of the way each tick, with the frame-rate-safe formula from Section 6.
- **A camera dead zone (or window):** the camera stays put while the player moves inside a box in the middle. Useful when small hops shouldn't move the view.
- **Look-ahead:** shift toward where the player is going, because what's coming matters more than what's behind.

Our whole camera is three lines, plus shake:

```gdscript
var goal := minf(player.position.y - 90.0, -160.0)
_camera.position.y = lerpf(_camera.position.y, goal, 1.0 - exp(-6.0 * delta))
```

The `- 90.0` looks up the tower, where the next ledge is. The `minf` stops the camera from sinking below the ground floor. X never changes, because the tower fits the screen, and a camera that doesn't need to move shouldn't.

#### Show What Matters

Players can't react to what they can't see. Work out the numbers: if an enemy moves 400 px/s and people need roughly half a second to notice and respond, it must appear at least 200 pixels away. If your camera can't show that much, slow the enemy, zoom out, or give a warning sound first.

In our game there's a deliberate gap: when you're far ahead, the tide is off the bottom of the screen. So the HUD shows its distance in words, a second music layer fades in as it gets close, and a caption announces it. Three channels, none of which is color.

#### Shake, With Care

Screen shake adds punch, and it's a common trigger for motion sickness. A well-behaved approach stores **trauma** between 0 and 1, adds to it on impact, drains it over time, and shakes by trauma *squared*, so small hits barely register and big ones land:

```gdscript
_trauma = maxf(0.0, _trauma - 1.8 * delta)
var shake := 0.0 if Settings.data["reduced_motion"] else _trauma * _trauma
_camera.offset = Vector2(randf_range(-14.0, 14.0), randf_range(-14.0, 14.0)) * shake
```

It must have an off switch. Ours is part of *Reduced motion*.

3D cameras add new troubles: walls between you and the hero, corners, and players who want to steer the view. Begin with a fixed or overhead camera, and use your engine's spring arm (a stick that shortens when something is in the way) for third person.

> **Try It Yourself (6 mins):** (a) A hit adds 0.5 trauma. What fraction of full shake is that? How long until it's gone at 1.8 per second? (b) A boulder falls at 600 px/s, and you want to give players 0.7 seconds of warning. How far away must it become visible? (c) Turn the 6.0 in the camera line into 2.0 and then 20.0 and play. Which is worse, and for whom?

## Part 3: Making It Good

### 15. Game Feel: Making a Button Press Satisfying

Two games can have identical rules, and one feels like pushing a shopping cart while the other feels like flying. The difference is **game feel**: how quickly, clearly and pleasantly the game answers your hands.

#### Respond First, Decorate Second

Start with delay. The time from pressing a button to seeing a result includes the controller, your code, the drawing and the display itself. You control only some of it, so don't waste any: act on the very tick the press arrives, and never make the player wait for a wind-up animation unless the wind-up *is* the design. A character that jumps now and stretches while rising feels quick. One that crouches politely for a fifth of a second first feels broken.

#### The Juice Menu

"Juice" is extra feedback per action. Here's a menu, roughly from cheapest up:

| Trick | What it is | In our game |
| :--- | :--- | :--- |
| Sound | a small noise for every action | jump, land, lamp, hurt, surge, splash |
| Squash and stretch | the body deforms with motion | tall when jumping, flat when landing |
| Particles | dust, sparks, splinters | cut (see Section 24) |
| Screen shake | the camera jolts on impact | hard landings and crab hits |
| Hit pause | the world freezes for a few hundredths of a second | cut |
| Easing | menus and pickups glide, not snap | squash recovery, camera |
| Rumble | the controller shakes | cut; needs an off switch if added |

Squash is only a few lines. When something happens, set a scale; every frame, ease back to normal:

```gdscript
_squash = Vector2(1.25, 0.75)                                    # on landing
_squash = _squash.lerp(Vector2.ONE, 1.0 - exp(-14.0 * delta))    # in _process
```

Wide *and* short, or tall *and* thin: keeping the area about the same is what makes it look like a body rather than a glitch. And scale around the **feet**, or the character will sink into the floor.

#### Say One Thing at a Time

Juice is seasoning. If every footstep shakes the screen, the boss's landing means nothing. Rank your events by importance and give the biggest reaction to the rarest. Then ask, for each effect: does it tell the player something? The stretch says "you jumped." The caption says "the tide is close." An explosion of confetti on a menu button says nothing.

#### Tune Like a Scientist

1. Expose the numbers (`@export` in Godot) so you can change them while the game runs.
2. Change **one** at a time.
3. Make big moves first. Double it, then halve it. If you can't feel the difference between 300 and 310, stop editing the last digit.
4. Let someone else hold the controller. Your hands have learned to forgive your game.

> **Try It Yourself (12 mins):** In `code/wick/`, (a) comment out both `_squash =` assignments that react to jumping and landing and play. (b) Put them back and mute the sound effects instead. (c) Which removal hurt more? (d) Set the landing shake to trigger at `impact > 100.0`. How long before it annoys you?

### 16. Levels and Difficulty Curves

A level is an argument. It says, "here's something you can do; now here's a situation where it matters."

#### Teach Without a Textbook

Players skip instructions. A sturdier approach has four beats:

1. **Introduce** the idea somewhere safe. A gap with a floor under it.
2. **Practice** it with a small penalty. The same gap, with a climb back up.
3. **Twist** it. The gap, plus a crab.
4. **Test** it for real. Then rest.

The best tutorials are rooms where the only way out is to discover the thing. In *Wick*, the first two ledges are wide and low, the tide starts well below the floor, and there's nothing dangerous until the sixth ledge.

#### The Channel Between Boredom and Panic

Psychologist Mihaly Csikszentmihalyi's idea of **flow** is a useful picture: people get absorbed when a challenge is close to their skill. Too easy is dull, and too hard is stressful. Since skill grows as people play, the challenge has to grow too, but not in a straight line:

![A sawtooth line of challenge rises across a shaded diagonal band. It drops after each peak. Labels mark safe places for new ideas, and peaks that combine and test them. Above the band is frustrating, below is boring.](figures/difficulty.svg)

*Figure 11. Climb, then release. After each test the pressure drops, so the player can feel how much stronger they've become. The curve is an illustration, not a measurement.*

#### Metrics First, Art Last

Before you draw a level, write down your character's numbers. For Wick: jump height 150, flat distance 225, distance onto a ledge 100 higher 183. Then make rules of thumb:

- **Comfortable** jumps use up to about 65% of the maximum.
- **Hard** ones use up to 85%.
- **Never** require 100%. That's a coin flip, not a skill.

Build it in gray boxes (a **graybox** or blockout), play it, and move things. Moving a gray box takes seconds. Moving a finished, decorated cathedral takes an afternoon, so you'll be tempted to leave it wrong.

Then guide the eye. Light, contrast, lines and pickups all say "this way." In our tower, each lamp hangs over a ledge you need anyway, so the reward and the route agree.

#### You're the Worst Judge of Difficulty

By the time a level is finished, you've played it 200 times. It *will* be too hard. Aim for what feels slightly too easy to you, then watch new players. And let people change the difficulty while playing, without mocking them for it. An option named "Easy (for babies)" is a joke that costs you a customer.

> **Try It Yourself (15 mins):** On graph paper, use a grid where a jump reaches 3 squares high and 4 across. (a) Design a strip with the four beats above for one idea. (b) Mark every jump with the percentage of the maximum it uses. (c) Give it to a friend with a coin to push along as the "player" and stay silent. Where did they hesitate?

### 17. Enemy Brains: Steering, Pathfinding and Behavior Trees

Game AI isn't about being smart. It's about being **interesting and readable**. A guard who always finds you is realistic, and no fun. A guard who says "What was that noise?" out loud, walks to the wrong spot and gives you three seconds is terrific design.

#### Layer 1: Steering

Steering answers "which way do I push right now?" The simplest rule is *seek*: want to go straight at the target at full speed, and push toward that wish. It has a flaw. It arrives at full speed, overshoots, and swings back again and again. *Arrive* lowers the wanted speed inside a slowing radius:

```gdscript
static func arrive(position: Vector2, velocity: Vector2, target: Vector2, slow_radius := 120.0) -> Vector2:
	var offset := target - position
	var speed := MAX_SPEED * minf(1.0, offset.length() / slow_radius)
	return (offset.normalized() * speed - velocity).limit_length(MAX_FORCE * DT)
```

```text
seek    farthest x 450, after 6 s at x 363 moving 100 px/s
arrive  farthest x 400, after 6 s at x 400 moving 0 px/s
```

![Position against time. The dashed orange seek line swings above and below the target at 400. The solid blue arrive line eases onto it.](figures/steering.svg)

*Figure 12. Two steering rules with the same top speed and the same strength.*

Add rules together for richer motion: seek the player *plus* push away from neighbors gives a swarm that doesn't clump into one blob. Craig Reynolds described this family of behaviors, and his "boids" flocking model from the 1980s is still in use.

#### Layer 2: Pathfinding

Steering alone walks into the first dead end. **Pathfinding** plans around walls. The standard tool is **A\*** ("A star"), which explores outward from the start but prefers squares that seem closer to the goal. It ranks each square by the cost so far plus a guess of what remains. If the guess never exceeds the truth, the path found is the shortest. Godot has it built in, and `code/lab/grid_path.gd` uses it on a small map:

```gdscript
var grid := AStarGrid2D.new()
grid.region = Rect2i(0, 0, MAP[0].length(), MAP.size())
grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
grid.update()  # call this before marking walls: it clears them
```

```text
Sooo#....
.##o#.##.
.#oo#.#..
.#o##.#.#
.#ooooooG
14 steps
```

`#` is a wall and `o` is the route. For open worlds that aren't grids, engines use a **navigation mesh**: a simplified floor plan of walkable areas (Godot's `NavigationRegion2D` and `3D`). *The "Pro Enough" Guide to Algorithms & Data Structures* takes A\* apart properly.

Don't re-plan every frame for every enemy. A few times per second is plenty, and staggering them spreads out the cost.

#### Layer 3: Decisions

The state machine from Section 10 carries you a long way. When a character has many behaviors with priorities, a **behavior tree** is tidier. Two kinds of branch do most of the work:

- A **selector** tries its children in order until one doesn't fail. Read it as "or else."
- A **sequence** runs its children in order until one doesn't succeed. Read it as "and then."

```mermaid
flowchart TD
    R["Selector: first that works"] --> A["Sequence"]
    R --> B["Sequence"]
    R --> C["Sequence"]
    R --> D["Patrol"]
    A --> A1["Hurt?"]
    A --> A2["Retreat"]
    B --> B1["Sees player?"]
    B --> B2["Chase"]
    C --> C1["Heard a noise?"]
    C --> C2["Investigate"]
```

*Figure 13. A guard's brain, read left to right by priority. Adding a behavior means adding a branch, not rewiring arrows between states.*

`code/lab/tree.gd` builds this tree in about 40 lines. Given facts for four situations (nothing going on; a noise; a noise and a sighting; all that while hurt), it prints `patrol`, `investigate`, `chase` and `retreat`.

#### Be Fair

- **Telegraph.** Every attack needs a warning you can see or hear. The crab raises its claws and shows an exclamation mark for 0.45 seconds before charging.
- **Give enemies human limits:** a view distance, a reaction delay, some aiming error.
- **Let them fail on purpose.** Many action games quietly limit how many enemies attack at once. Players call it "good AI."

> **Try It Yourself (12 mins):** (a) In the map above, open a gap by changing the wall at row 1, column 4 (counting from 0) to `.`, and predict the new number of steps. Then run it. (b) Add a "low on ammo → reload" branch to the behavior tree. Where in the order should it go, and why? (c) What would the crab feel like with a warning of 0.1 seconds? Try it in `crab_brain.gd`.

### 18. Procedural Generation and Seeds

**Procedural generation** means content made by rules plus randomness. It can give endless variety from a small team. It can also give endless *sameness*: ten thousand caves that are all the same cave. Generation is a multiplier. If one hand-made piece isn't interesting, a million arrangements of it won't be.

#### Seeds: Repeatable Randomness

Computers use **pseudo-random** generators: a formula that produces a list of numbers that look random, starting from a **seed**. Same seed, same list, same level. This one fact gives you:

- **Shareable levels:** "try seed 58."
- **Daily challenges:** use today's date as the seed, and everyone gets the same tower.
- **Tiny saves:** store the seed instead of the map.
- **Bug reports you can reproduce.** This is the best one.

Make your *own* generator object for the level, separate from the one that jiggles the camera:

```gdscript
var rng := RandomNumberGenerator.new()
rng.seed = tower_seed
var rise := rng.randf_range(90.0, 125.0)
```

If the camera shake and the level share a generator, then a player who lands harder gets a different map. That's a maddening bug, and it's why lists should be shuffled with your generator too, because `Array.shuffle()` uses the global one.

> [!CAUTION]
> **A seed is only a promise within one version.** Godot's documentation calls the exact algorithm an implementation detail that you shouldn't depend on, and any change to *your* generator also changes every level it makes. If old seeds have to live forever, save the finished level, or stamp seeds with a generator version.

#### Generate, Then Check

A generator that makes impossible levels 1% of the time ships broken levels to 1% of players. Two defenses:

1. **Build within known limits.** Our tower asks the jump formula how far Wick can go, and never uses more than 65% of it.
2. **Test thousands.** Our test builds 2,000 towers, 56,000 jumps in all, and measures each. The tightest leaves 59 pixels to spare.

When rules can't guarantee success, generate a level, test it with a solver, and throw it away if it fails.

#### Random Isn't Fair

Players have strong opinions about luck. At a 25% chance, ten misses in a row happens to about 1 player in 18 ($0.75^{10} \approx 0.056$), and that player is certain your game is rigged. A **shuffle bag** fixes this: put one of each result in a bag, draw until it's empty, refill. `code/lab/bag.gd` measures the longest wait for one item out of four, over 10,000 draws:

```text
pure random: longest wait 28 draws
shuffle bag: longest wait 7 draws
```

Seven is the worst possible: first out of one bag, last out of the next. *The "Pro Enough" Guide to Statistics & Probability* has more on streaks.

#### Other Useful Tools

- **Noise** (Godot's `FastNoiseLite`) gives smooth randomness for hills, clouds and caves.
- **Hand-made chunks, shuffled:** build 30 good rooms and string them together. This is how a lot of loved games do it, because humans are good at making rooms.
- **Weighted tables:** common, uncommon, rare.

> **Try It Yourself (10 mins):** (a) With a shuffle bag of 6 items, what's the longest possible wait for a particular one? (b) At a 10% drop chance, what fraction of players get nothing in 20 tries? (c) In `world.gd`, change the first tower's seed to your birthday as a number, and play it. Then change it back and confirm the old tower returns.

### 19. Animation

Animation tells the player what's happening before they've finished reading the scene. In a game, clarity beats beauty.

#### Three Ways to Move a Picture

| Way | What it is | In Godot | Good for |
| :--- | :--- | :--- | :--- |
| **Frame by frame** | a series of drawings | `AnimatedSprite2D` | pixel art, small characters |
| **Keyframed** | you set values at moments, and the engine fills in | `AnimationPlayer` | doors, cutscenes, limbs, 3D |
| **By code** | math moves it | `Tween`, or your own | menus, bouncing, anything that reacts |

*Wick* is entirely the third kind. There isn't an image file in the game except its icon; every shape is drawn by a few lines in `_draw()`.

A **tween** ("in-between") glides a property from one value to another:

```gdscript
var tween := create_tween()
tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
tween.tween_property(self, "scale", Vector2.ONE, 0.25).from(Vector2.ZERO)
```

That pops something onto the screen with a small overshoot. `EASE_OUT` starts fast and settles gently, which suits things that arrive. `EASE_IN` starts slowly, which suits things that leave.

#### The Principles That Matter Most

Animators have a famous list of twelve principles, worked out at Disney. For games, four carry most of the weight:

- **Anticipation:** a small motion before the big one. For enemies it's fairness (the warning). For the player, keep it nearly zero, since it feels like lag.
- **Squash and stretch:** weight and life.
- **Follow-through:** hair, capes and antennas arrive late.
- **Timing:** fast is light, slow is heavy.

Then check the **silhouette**. Fill your character in solid black: can you still tell running from jumping? If not, no amount of shading will help.

#### Let Gameplay Lead

Animation should *follow* the game's state, not control it. If "the attack ends when the animation ends" and an artist trims two frames, you've changed the balance by accident. Keep the timing in the rules and have the animation match it. The usual exception is footstep sounds, which should be triggered by animation frames so that they line up.

Engines blend animations for you with state machines (Godot's `AnimationTree`, Unity's Animator). *The "Pro Enough" Guide to 3D Modeling* outlines rigs, and *The "Pro Enough" Guide to 3D Math & Transformations* shows how bones move a mesh.

> **Try It Yourself (10 mins):** (a) Which easing for a dialog box appearing, and which for one leaving? (b) Make the title in `ui/menu.gd` pop in with the tween above. (c) Then make it respect *Reduced motion*. How long did (c) take compared with (b)?

### 20. Audio: Sound, Buses and Music That Doesn't Get Annoying

Mute a good game and it goes flat. Sound arrives faster than sight, works when you're looking elsewhere, and costs very little screen space. It's also where beginners leave the most quality on the table.

#### Buses: a Mixing Desk in Miniature

Never send sounds straight to the output. Route them through **buses**, named channels that you can turn up, down or treat with effects as a group:

```mermaid
flowchart LR
    J["Jump, land, lamp"] --> S["SFX bus"]
    M["Two music layers"] --> U["Music bus"]
    S --> X["Master"]
    U --> X
    X --> O["Speakers"]
```

*Figure 14. Two buses are enough to give players separate volume sliders, which is the minimum. Games with speech need a third.*

Loudness is measured in **decibels (dB)**, a ratio scale. In digital audio, 0 dB is the loudest possible and everything else is negative. Halving the signal is about −6 dB. A slider from 0 to 1 therefore needs converting: `linear_to_db(0.5)` gives −6.02.

#### Sounds You'll Hear 500 Times

- **Vary the pitch** a little on every play. Ours moves by up to 6%, and the machine-gun effect disappears.
- **Use a few voices** in rotation, so a new jump doesn't cut off the last one. We use six.
- **Keep frequent sounds quiet and short.** The jump is 0.16 seconds. Rare events can be bigger.
- **Leave gaps** in the frequency range. If the music and every effect live in the same low rumble, all of it turns to mud. *The "Pro Enough" Guide to Recording, Mixing & Spatial Audio* covers this properly.

#### Music That Doesn't Wear Out

The player will hear your loop far more often than you'd ever put on a song. What helps:

- **Make it longer than you think, or simpler.** A catchy 15-second hook becomes torture. Sparse, slow music lasts.
- **Hide the seam.** Loop on a bar line, with no click, and with nothing dramatic right at the join.
- **Use layers.** Play several synchronized tracks and fade them with the action. Ours are a calm layer (soft chords and plucks) and a tense one (a pulsing bass). Both start together and stay in step; only the volume of the second changes:

```gdscript
func _process(delta: float) -> void:
	var goal := linear_to_db(maxf(_danger, 0.001))
	_tense.volume_db = lerpf(_tense.volume_db, goal, 1.0 - exp(-3.0 * delta))
```

- **Allow silence.** It makes the next sound matter.
- **Always include a music slider that goes to zero.** Many people play with their own music on.

#### Practical Traps

- Browsers block sound until the player clicks or presses a key, so start your music on "Play," not on the title screen.
- Godot's web builds play sounds as *samples* by default, and bus effects such as reverb don't work that way. Test the web build with your ears.
- Phones have a silent switch. A game should normally respect it.

Where do sounds come from? Record your kitchen, use CC0 libraries, or synthesize them. `tools/make_sounds.gd` writes all eight of our files from sine waves and noise, in under a second.

> **Try It Yourself (12 mins):** (a) What's a quarter of full signal in dB? (b) In `tools/make_sounds.gd`, change the jump's slide from 1900 to −600, rerun the tool (then import again), and play. Does the jump still *read* as going up? (c) Set `spread` to 0 in `Sound.play` and jump 30 times.

### 21. Interfaces and Menus

A player meets your menus before your game. Menus are also where most of the "small stuff" from Section 3 hides.

#### The Screens You Need

```mermaid
stateDiagram-v2
    [*] --> Title
    Title --> Playing: choose a tower
    Playing --> Paused: Esc, or window loses focus
    Paused --> Playing: resume
    Playing --> Result: win or lose
    Result --> Playing: again
    Result --> Title: quit
    Paused --> Title: quit
```

*Figure 15. Our game's whole flow. Options opens from both Title and Paused, and returns to whichever sent it.*

Three habits separate good menus from annoying ones:

1. **Get to the fun quickly.** Count the presses from launch to playing. Ours takes one.
2. **Restart instantly.** After a failure, one button and no loading. If trying again is slow, people stop trying.
3. **Pause when the window loses focus.** Someone's phone is ringing.

#### HUD: Show Less

The **heads-up display (HUD)** is what's drawn over the game. For each item ask: does the player need this *now*? Health only matters when it changes. Ours has three facts (lamps, time, distance to the tide) and one line of captions.

The HUD should *read* the world and never change it. That way the game runs without it, which is how our robot tests work.

#### Build for Every Input

Menus must work with a mouse, a keyboard, a controller and a finger. Godot's containers handle layout, and its focus system handles keyboards and pads, but only if something **has** focus when the screen opens. Forgetting to call `grab_focus()` on the first button is why so many PC games ignore a controller on the title screen.

- Always show which item is selected, with an outline or marker as well as color.
- Give every screen a way back.
- On touch screens, make targets large. Apple's guidance is at least 44 × 44 points.
- Ask for confirmation only for things that can't be undone, such as deleting a save.

#### Plan for Other Languages

If you might ever translate the game, put all text in one table from the start, don't build sentences by gluing words together, and leave room: German is often noticeably longer than English. Fonts need the right characters, too.

> **Try It Yourself (8 mins):** (a) Open three games you own and count presses from launch to playing. (b) Unplug your mouse and try to change the volume in each. (c) In our game, what happens if you press Esc on the result screen? Look at `main.gd` and decide whether you'd change it.

### 22. Saves and Versioning

Losing a player's progress is the one bug they'll never forgive. Saving looks trivial, and it's where software meets power cuts, full disks and your own future changes.

#### What to Save

Save **facts, not things.** Don't dump every object in memory. Write down the few facts that let you rebuild: which towers are unlocked, best times, options. For a bigger game: the seed, the player's position, the list of opened chests.

Put it in the folder your operating system intends for it. In Godot that's any path starting with `user://`, which works on every platform, the web included (there it's kept in the browser's storage, so clearing site data clears the save).

```json
{
	"version": 2,
	"best_ms": {"0": 41250},
	"unlocked": 2,
	"reduced_motion": false
}
```

Times are stored as whole milliseconds. Integers compare exactly, and nobody argues about the fourteenth decimal.

#### The Version Number Is the Whole Trick

You *will* change the format after people have saves. Put a `version` in the file on day one, and write one small upgrade step per version:

```mermaid
flowchart LR
    F["File on disk"] --> P{"Parses?"}
    P -- "no" --> N["Use defaults"]
    P -- "yes" --> V["Upgrade 1 to 2, 2 to 3, ..."]
    V --> C["Check types and ranges"]
    C --> G["Play"]
```

*Figure 16. Loading a save. Old files walk up the stairs one step at a time, so you never write a 1-to-7 converter.*

```gdscript
if version < 2:
	# Version 1 kept one best time, in seconds, for tower 0 only.
	if data.has("best_time"):
		data["best_ms"] = {"0": int(round(float(data["best_time"]) * 1000.0))}
		data.erase("best_time")
	version = 2
```

#### Don't Trust, and Don't Half-Write

- **Check everything you read.** Files get damaged, and players edit them. Missing keys take defaults, wrong types are ignored, and numbers are clamped to sensible ranges.
- **Write to a temporary file, then rename it.** If the power fails halfway through, the old save is still there:

```gdscript
var file := FileAccess.open(temporary, FileAccess.WRITE)
var stored := file.store_string(JSON.stringify(data, "\t"))
file.close()
return stored and DirAccess.rename_absolute(temporary, path) == OK
```

- **Save at calm moments**, when a level ends or an option changes, not 60 times a second.
- **Never load saves with anything that can run code.** Godot's resource files and Python's `pickle` can both carry scripts. Plain data formats such as JSON can't.

One surprise: JSON has a single kind of number, so Godot reads `1` back as `1.0`. Our loader treats whole and decimal numbers as the same kind, and converts where it matters.

> **Try It Yourself (10 mins):** (a) Write version 3 of our save: `music` and `sfx` move inside a dictionary called `volume`. Write the upgrade step. (b) Which test in `tests/tests.gd` would you copy to prove it works? (c) What should the game do if a file says version 9, from a newer build?

### 23. Accessibility: More People Can Play

Accessibility isn't a favor to a tiny group. It covers people with permanent disabilities, a broken wrist, a sleeping baby in the room, a sunny window or a thirty-year-old television. Most of it is cheap when planned early and painful when bolted on.

#### Never Color Alone

About 1 in 12 men and 1 in 200 women have some form of color vision deficiency, and red against green is the most common trouble. The rule is simple: **anything color says, something else says too.** A shape, a label, a pattern, a position, a sound.

In our game an unlit lamp is a *hollow* diamond and a lit one is *solid with rays*. The tide has a white crest and dashes, and the HUD says "CLOSE!" in words.

![The game mid-climb. An orange robot jumps between pale ledges on a dark blue tower. A lit lamp below is a solid diamond with rays, and an unlit lamp above is a hollow diamond. A white crab with raised claws waits on a ledge. The caption reads: crab snaps.](figures/wick-climb.png)

*Figure 17. A frame from the web build. Try imagining it in gray: every object still reads.*

Test it: switch your screen to grayscale (every major operating system has the option in its accessibility settings) and play for a minute. Anything you can't tell apart needs a second cue.

#### The Short List

| Feature | Why | In our game |
| :--- | :--- | :--- |
| **Remappable controls** | hands differ, keyboards differ | yes, for moving and jumping |
| **Subtitles and captions** | deaf players, noisy rooms | captions for the sounds that matter |
| **Readable text** | small screens, low vision | base 26 px, up to 200% |
| **Reduced motion** | vestibular disorders, migraines | stops shake and waves |
| **Separate volumes** | hearing aids, focus | music and effects |
| **Adjustable challenge** | reaction time, learning, tiredness | tide at 100, 75, 50 or 0% |
| **No button mashing or long holds** | pain, limited strength | none required |
| **Pause anytime** | life | yes |

For text size, Microsoft's Xbox Accessibility Guidelines are concrete: at 1080p, at least 26 pixels on a console and 18 on a PC, scalable to 200%. For contrast, the web's WCAG standard asks for at least 4.5:1 for normal text.

#### Flashing Can Hurt People

Some people have seizures triggered by flashing light. This one isn't about preference. The widely used WCAG threshold: **nothing should flash more than three times in any one second**, unless the flashing area is small (its limit works out to a quarter of a 10-degree circle of vision) or the change in brightness is slight. Saturated red is especially risky, and has its own, stricter test.

Practical rules: no strobes, ever. Use a single soft pulse for an explosion. Don't show invincibility by blinking the character; that's an old habit worth dropping. Wick gets a steady white ring instead. If you must have intense effects, test them with a photosensitivity analysis tool, add a warning, and add an off switch. A warning alone isn't a fix.

#### Assist Modes Don't Ruin Anything

"But then it's too easy!" For whom? The tide-speed option doesn't change the game of anybody who leaves it alone. State your intended experience, then trust adults to choose. And don't lock endings or insult people for using it.

> [!TIP]
> **Where to look things up:** the free *Game Accessibility Guidelines* site sorts its advice into basic, intermediate and advanced. Do all the basic ones and you're ahead of a lot of commercial games.

> **Try It Yourself (15 mins):** (a) Play our game in grayscale, then with the sound off, then with only one hand. Write down the first thing that goes wrong in each. (b) Set tide speed to 0% and climb. Is there still a game in it for somebody? (c) A warning light blinks on for 0.1 seconds and off for 0.1. How many flashes per second is that, and does it pass?

## Part 4: Wick and the Rising Tide

### 24. The One-Page Design, and What We Cut

Time to build something whole. For the next eight sections we'll make one small game from idea to finished web build. The complete project is in `code/wick/`: roughly 1,100 lines of game code and 440 of tests and tools. Open it in Godot and keep it beside you. The text shows the parts worth talking about, not every line.

#### The Page

Here is the entire design document:

> **Wick and the Rising Tide**
>
> **One sentence:** You're a little lamplighter robot climbing a flooding lighthouse; reach the great lamp before the sea reaches you.
>
> **Who it's for:** people who like short, tense climbs and have ten minutes.
>
> **Core verb:** jump. **Twist:** lighting a lamp holds the water still for 2.5 seconds.
>
> **Loop:** spot a ledge, jump, land; every fourth ledge has a lamp; the top lamp wins.
>
> **Obstacles:** gaps, crabs that charge after a warning, and time.
>
> **Lose:** touch the water. **Restart:** instant.
>
> **Content:** three towers of 12, 20 and 28 ledges, each a little meaner.
>
> **Look:** flat shapes drawn in code. Navy, white, orange, blue. Shape carries meaning.
>
> **Sound:** eight generated files. Calm music, with a tense layer when the water is close.
>
> **Done when:** a stranger can play all three towers in a browser without help.

If your design doesn't fit on a page, it isn't small. Notice the last line. "Done" needs a definition, or it recedes like the tide.

![The web build with the tide close below the robot. The water is solid blue with a white wavy crest. The display reads Tide 7 below, CLOSE! and the caption says water surging just below.](figures/wick-tide.png)

*Figure 18. What the page turned into: the first tower, moments before a bad decision becomes final.*

#### The Cut List

The first list of ideas was much longer. Here's what was dropped, and why. This table is the most useful thing in Part 4, so read it slowly:

| Idea | Verdict | Why |
| :--- | :--- | :--- |
| Double jump | Cut | Doubles the reach, so every gap would need redesigning around it. One verb is enough. |
| Fighting the crabs | Cut | A second verb, plus health, hit effects and enemy defeats. Crabs work better as moving gaps. |
| Coins and a shop | Cut | Nothing worth buying in a ten-minute game. It'd be a chore wearing a costume. |
| A story and talking gulls | Cut | Writing, portraits, a text system and translation. The title tells the story. |
| Four art themes | Cut | Four times the art, and not one new decision for the player. |
| Endless mode | Later | The generator could do it, but it needs its own difficulty curve and a leaderboard to matter. |
| Daily tower | Later | Tempting and nearly free, but it's untested content by definition. |
| Online leaderboard | Cut | A server, cheating, privacy duties and moderation of names. Best times stay on your own device. |
| Touch controls | Cut | Needs its own layout and testing on real phones. So this version is keyboard and gamepad only, and the store page would have to say so. |
| Particles, hit pause, rumble | Cut | Nice, not needed. Squash, shake and sound carry the feel. |
| Reduced motion, captions, remapping, text size | **Kept** | Cheap now, expensive later, and some players can't play without them. |

Two patterns stand out. The cuts are mostly things that *multiply* (Section 3). And the features that sound least exciting, options and accessibility, stayed in, because they decide who can play at all.

> **Try It Yourself (20 mins):** Write the one page for the game you chose in Section 3, using the same headings. Then list ten features you'd love to add and give each a verdict: kept, later or cut, with a reason. If fewer than six are cut or later, look again.

### 25. Logic First: Code Without a Screen

Where do you begin? Not with the title screen. Start with the rules, in plain scripts that know nothing about scenes, pictures or sounds.

```text
code/wick/
  logic/     rules with no nodes: jump_math, jump_assist, stick, tide, tower, crab_brain, save_file
  actors/    player, lamp, crab (scene plus script)
  ui/        hud, menu
  world.gd   one climb            main.gd      the flow of the game
  settings.gd, sound.gd           the two autoloads
  tests/     tests, flow, robot   tools/       make_sounds, dump_towers
```

Each file in `logic/` extends `RefCounted`, Godot's basic "just an object" class. That gives three benefits: tests can create one in a single line with no scene, a rule can't secretly depend on something being on screen, and when the feel is wrong, you know which file to open.

#### An Example: the Tide

The whole antagonist of the game is 15 lines of logic:

```gdscript
func tick(delta: float, player_y: float) -> void:
	if calm_left > 0.0:
		calm_left = maxf(0.0, calm_left - delta)
		return
	level -= speed(player_y) * delta


## Faster when the player is far ahead, so a lead never makes the water boring.
func speed(player_y: float) -> float:
	var gap := level - player_y
	var hurry := remap(clampf(gap, FAR, FAR * 2.0), FAR, FAR * 2.0, 1.0, 2.0)
	return base_speed * hurry * assist
```

`level` is a Y coordinate, so rising means *subtracting*. The `speed` function hides a design decision called **rubber banding**: when you're far ahead, the water rises up to twice as fast, so a strong player still feels chased. It never speeds up when it's close, because losing to an invisible change of the rules feels like cheating. Rubber banding is controversial for that reason, especially in racing games. Used gently, it keeps tension up. Used heavily, it tells good players that skill doesn't matter.

Work one through. Tower 1 has a base speed of 38 px/s, and `FAR` is 620. If you lead by 930, you're halfway between 620 and 1,240, so `hurry` is 1.5 and the tide moves at $38 \times 1.5 = 57$ px/s.

#### And Its Test

```gdscript
func tide_rules() -> void:
	var tide := Tide.new()
	tide.base_speed = 60.0
	tide.tick(1.0, tide.level - 100.0)
	check(is_equal_approx(tide.level, Tide.START - 60.0), "rises at base speed")
	check(is_equal_approx(tide.speed(tide.level - 5000.0), 120.0), "at most double speed")
	tide.calm()
	var before := tide.level
	tide.tick(1.0, 0.0)
	check(tide.level == before, "a lamp holds it still")
```

It simulates a full second in one call and never opens a window. That's the payoff of keeping the rules apart from the drawing.

> **Try It Yourself (10 mins):** (a) At base speed 66 and a lead of 1,240 or more, how fast is the tide? And at a lead of 400? (b) With tide speed set to 50% in the options, what do those become? (c) Write a test that says "the tide never speeds up when the gap is under 620."

### 26. A Player That's Fun to Move

Build the player second, in an empty room, and don't leave the room until moving around is pleasant with nothing else in it.

The scene is as small as it gets: a `CharacterBody2D` with one box, 28 × 44 pixels. The script brings together Part 2, in an order that matters. Every physics tick:

1. **Count down timers** (stunned, protected after a hit).
2. **Read the wish**, from keys plus the stick with its dead zone.
3. **Move the horizontal speed** toward that wish.
4. **Apply gravity**, heavier when falling, up to a limit.
5. **Ask the jump assistant** whether to jump now.
6. **Cut the jump** if the button was just released.
7. **`move_and_slide()`**, which moves and handles collisions.
8. **Notice landing** by comparing with the last tick, for squash and sound.

The dials at the top are exported, so they're sliders in the Inspector:

```gdscript
@export_group("Jump")
@export var jump_height := 150.0
@export var time_to_apex := 0.38
@export var fall_multiplier := 1.6
@export var jump_cut := 0.45
@export var max_fall_speed := 900.0
@export_group("Run")
@export var run_speed := 330.0
```

#### The Player Announces, Others Decorate

The script has no idea that sounds or cameras exist. It emits `jumped`, `landed(impact)` and `hurt`, and `world.gd` turns those into noise, shake and captions:

```gdscript
player.jumped.connect(func() -> void: Sound.play("jump"))
player.landed.connect(_on_landed)
player.hurt.connect(_on_hurt)
```

#### Drawing Without a Sprite

`_draw()` builds Wick from a white outline, an orange box, a visor with two eyes and an antenna. The eyes shift a few pixels toward the direction of travel. It's a tiny touch, and it does two jobs: it shows which way you're facing, and it makes a rectangle look alive.

```gdscript
# Feet stay planted while the body squashes: scale around the bottom edge.
draw_set_transform(Vector2(0.0, HALF.y), 0.0, _squash)
```

Code-drawn art like this is a fine choice for a first game: it's yours, it scales to any size, and it stops you from spending a month on a sprite sheet for a game that might not be fun.

> [!TIP]
> **Build a playground scene.** One floor, a few ledges at 50, 100 and 145 pixels, one wall. Tune movement there, and keep the scene. You'll come back every time something feels off.

> **Try It Yourself (15 mins):** (a) Why does step 5 come *after* step 4? What would happen to the first tick of a jump if gravity were applied after the launch? (b) Set `air_accel` to 200 and play. Describe it in one sentence, then try 20,000. (c) Set `fall_multiplier` to 1.0. Which famous kind of game does it remind you of?

### 27. A Tower from a Seed

Hand-placing 60 ledges is doable. We'll generate them, because it's a good excuse to use seeds, and because a generator makes re-tuning free: change one number and all three towers update.

#### The Recipe

For each new ledge, going up:

1. **Progress** runs from 0 at the bottom to 1 at the top.
2. **Width** shrinks from about 260 to about 150 pixels as progress grows.
3. **Rise** is random, from 90 up to a limit that grows from 100 to 125.
4. **Gap** is the farthest Wick could possibly jump at that rise, times 65%, times a random amount between 20% and 100%.
5. **Side** is a coin flip, unless that would run into a wall.
6. **Extras:** every fourth ledge and the top one get a lamp. From the sixth, every third gets a crab, unless it already has a lamp.

```gdscript
var rise := rng.randf_range(90.0, lerpf(100.0, 125.0, progress))
var gap: float = reach.call(rise) * SAFETY * rng.randf_range(0.2, 1.0)
ledge.center = Vector2(_next_x(rng, ledges[-1], ledge.width, gap), ledges[-1].center.y - rise)
```

`reach` is the player's own function, passed in. If somebody makes the jump shorter next month, the gaps shrink to match, and the towers remain climbable. **Connect your content to your character's numbers and a whole class of bugs can't happen.**

![Three towers drawn to scale. Black bars are ledges, hollow orange diamonds are lamps and blue crosses are crabs. The first tower is about 1,200 pixels tall, the second about 2,050, the third about 2,840.](figures/towers.svg)

*Figure 19. The three shipped towers, plotted from the generator's own output. Hollow diamonds are lamps, crosses are crabs, and the dotted line is the climb.*

The numbers behind Figure 19:

| Tower | Seed | Ledges | Lamps | Crabs | Height | Tide speed | Tide reaches the top in |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| The Stub | 11 | 12 | 3 | 2 | 1,207 px | 38 px/s | 40 s |
| Gull Tower | 27 | 20 | 5 | 4 | 2,046 px | 52 px/s | 45 s |
| The Long Light | 58 | 28 | 7 | 6 | 2,839 px | 66 px/s | 48 s |

*(The last column ignores lamp pauses, which help you, and rubber banding, which doesn't.)*

#### Is It Any Good?

Look at the figure critically. The towers zigzag, always with a jump of similar difficulty, and there are no quiet stretches or signature moments. It's *competent* generation. A hand-made level would have a rhythm: three easy ledges, a scary one, a view. If this game grew, the next step would be hand-designed chunks of five or six ledges, shuffled by seed. That's on the "Later" list, where it can't hurt anybody.

> **Try It Yourself (12 mins):** (a) Wick can cross about 183 pixels at a rise of 100. What's the widest gap the generator will ever make there? (b) Change `SAFETY` to 0.95 and climb. At what point does "hard" become "unfair"? Do the tests still pass? (c) Try ten different seeds for the first tower, choose the most fun one, and explain your choice in one sentence. You've just done curation, which is half the job of procedural design.

### 28. The Tide, the Lamps and the Crabs

Now `world.gd` puts everything together: it asks for a tower, builds bodies for the ledges, places lamps and crabs, and runs the tide.

#### One Tick of the World

```gdscript
func _physics_process(delta: float) -> void:
	if _over:
		return
	elapsed += delta
	tide.tick(delta, player.position.y)
	_follow(delta)
	var gap := tide.level - (player.position.y + Player.HALF.y)
	Sound.set_danger(remap(gap, 450.0, 120.0, 0.0, 1.0))
```

`gap` is the most important number in the game: how far the water is below Wick's feet. It drives the music, the warning, the HUD and the ending. When one number means that much, compute it in one place.

The warning has a small trick worth stealing. It fires when the gap falls below 220, but doesn't *re-arm* until the gap is above 320. With a single threshold, a player hovering around 220 would set it off again and again. Two thresholds with a space between them is called **hysteresis**, and it's how a thermostat avoids clicking all night.

```gdscript
if gap < 220.0 and not _warned:
	_warned = true
	Sound.play("surge", 0.0)
	caption.emit("[water surging just below]")
elif gap > 320.0:
	_warned = false
```

#### Lamps: a Reward You Need Anyway

When the player touches a lamp, it emits `lit`. The world counts it, calls `tide.calm()`, plays a chime and shows a caption. If it's the great lamp at the top, you win.

Why should a lamp pause the water rather than give points? Points are a promise that something matters. Time *actually* matters here. Whenever you can, reward players in the currency the game already runs on.

#### Crabs: Brain and Body Apart

The crab scene has a `CrabBrain` that decides (it's the state machine from Section 10) and an `Area2D` that moves and draws. The brain receives three facts: elapsed time, where the player is relative to the crab, and whether it's at an edge. It returns a speed. That's why the test for "always warns before charging" needs no crab on any screen.

While warning, the crab does three things at once: it stops, raises its claws, and shows an exclamation mark. Stopping matters most. A sudden pause in something that was moving is very noticeable.

A hit doesn't kill you. It knocks you back, stuns you for a fifth of a second and then protects you for a bit over a second. In this game the real cost of a mistake is *time*, because the water is coming. Keeping to one currency again.

> **Try It Yourself (10 mins):** (a) Name something else in daily life that uses hysteresis. (b) Give the first tower's tide a base speed of 80 in `world.gd`. How many seconds until it reaches the top, ignoring pauses? (c) Make lamps hold the tide for 1 second, then for 6. What happens to the tension in each case?

### 29. Sound, HUD and Options

With the climb working, we add the parts that make it a product and not a demo. They took about as much code as the climb itself. That's normal, and it's the part people forget to plan for.

#### Making Eight Sounds from Nothing

`tools/make_sounds.gd` is a script that runs once, on your computer, and writes WAV files. The jump is a rising tone with a quick fade:

```gdscript
_save("jump", 0.16, func(t: float) -> float: return _chirp(t, 320.0, 1900.0) * _fade(t, 0.16) * 0.4)
```

It begins at 320 Hz and climbs by 1,900 Hz per second, so 0.16 seconds later it has reached $320 + 1900 \times 0.16 = 624$ Hz, almost an octave higher. We hear "up," and the character goes up. Landing is a thump at 90 Hz with noise mixed in. The lamp is two bell-like notes, the second entering a moment later. The surge is filtered noise that swells and fades like a wave.

The music is four chords over 32 beats at 90 beats per minute, which comes to $32 \times 60 / 90 = 21.3$ seconds. Each chord swells from silence and back, so there's no click between them or at the loop point. *The "Pro Enough" Guide to Music Theory & Songwriting* explains why those four chords get along.

Generate your files once and ship the results. The players' computers shouldn't have to do it at every launch.

#### A HUD That Only Reads

`hud.gd` has a reference to the world and never changes it. Every frame it writes two short lines. One detail: it says `HOLDING` while a lamp's pause is active, so the rule teaches itself. Text has a dark outline, so it stays legible over pale ledges.

#### Options, Built from Rows

Every options row is a button. Press it and the value moves to its next step. That isn't as fancy as sliders, but it works the same with a mouse, a keyboard and a gamepad, and needs no extra code for any of them:

```gdscript
_cycle("Tide speed", "tide_assist", [0.0, 0.5, 0.75, 1.0])
_cycle("Text size", "text_scale", [1.0, 1.5, 2.0])
_toggle("Reduced motion", "reduced_motion")
```

At 200% text, the list is taller than the screen. So the page sits in a scrolling container that follows the focus. That was found by *looking* at the largest size, not by reasoning about it. Always test the extremes of your own options.

Remapping has two traps, and the code handles both. If you assign a key that's already in use, it refuses and says what the key does. And while it waits for a key, Escape cancels instead of being bound, so nobody can lock themselves in.

> **Try It Yourself (15 mins):** (a) A tone starts at 500 Hz and slides by −1,000 Hz per second. What's its pitch after 0.2 seconds, and what kind of event would it suit? (b) Add an option that turns off the timer on the HUD, for players who find clocks stressful. You'll need a default in `save_file.gd`, a row in `menu.gd` and a line in `hud.gd`. (c) Which existing test tells you that old saves still load?

### 30. Tests, and a Robot That Plays the Game

Games have a reputation for being impossible to test. Fun can't be tested. Almost everything else can, and a solo developer needs it *more*, because there's nobody else to notice that last Tuesday's fix broke the pause menu.

We use three layers, and one command, `./test.sh`, runs them all in about five seconds. (If your Godot isn't on the path, use `GODOT=/path/to/godot ./test.sh`. On Windows, run the four commands inside the script one by one.)

#### Layer 1: Rules

```text
ok    jump_numbers
ok    coyote_and_buffer
ok    dead_zone
ok    tide_rules
      smallest spare distance in 56,000 jumps: 59 px
ok    towers_are_climbable
ok    same_seed_same_tower
ok    crab_warns_before_charging
ok    saves_survive_anything
ok    save_round_trip
ok    every_sound_exists
68 checks, 0 failed
```

#### Layer 2: Menus

`flow.gd` opens the real game and presses its way through: start, pause, options, rebind, resume, win, next tower, restart. It confirms that the clock stops while paused, that a taken key is refused, that a win unlocks the next tower, and that the save file on disk agrees. It uses its own save path, so running the tests never touches your best times.

#### Layer 3: a Robot Player

The most fun one. `robot.gd` starts each tower and plays it through the *same input actions you use*. It walks to the point on its ledge nearest the next one, jumps, steers, and repeats. With `--fixed-fps 60`, Godot doesn't wait for real time, so a 24-second climb is over in a blink.

```text
ok    The Stub        10.23 s  lamps 3/3  crab hits 2
ok    Gull Tower      24.33 s  lamps 5/5  crab hits 5
ok    The Long Light  22.33 s  lamps 7/7  crab hits 3
```

Because the timestep is fixed, those numbers are identical on every run. If a change to the jump turns 10.23 into 14, you'll know that same minute.

#### The Day the Robot Drowned

The robot earned its keep on its first run. It passed the first and third towers and **lost the second**:

```text
FAIL  Gull Tower       0.00 s  lamps 0/5  crab hits 5
```

Printing its position twice a second told the story. Near the top, one crab hit knocked it sideways off a narrow ledge. It fell about 920 pixels, eight ledges, before landing on anything. Then it climbed all the way back up to the *same crab*, which did it again, and by then the water had arrived.

No unit test would have caught that. Each rule was doing its job. It was the *combination* that was cruel: strong knockback, narrow ledges near the top, and nothing below to catch you. Three small changes fixed it:

1. Knockback went from 260 px/s sideways to 160, with a shorter stun, so a hit usually leaves you on the same ledge.
2. Ledges with crabs became 60 pixels wider.
3. The robot learned to aim for the lamps, as a person would.

One warning. The robot proves the game *can* be won. It says nothing about whether it's *fun*, and it doesn't have your reaction time. A green test run is where human testing begins.

> **Try It Yourself (15 mins):** (a) Run `./test.sh`. (b) Break something on purpose: set `CALM_SECONDS` to 0. Which layer notices? (c) Set the knockback back to `Vector2(260.0, -260.0)` and `CRAB_ROOM` to 0 and run the robot again. What does it report now, and why might it differ from the story above?

### 31. Tuning, Building and Calling It Done

#### Tuning with Numbers and Notes

The robot gives us a floor for each tower's time. Compare it with the tide:

| Tower | Robot's climb | Tide to the top | Ratio |
| :--- | :--- | :--- | :--- |
| The Stub | 10.2 s | 40 s | 3.9 |
| Gull Tower | 24.3 s | 45 s | 1.9 |
| The Long Light | 22.3 s | 48 s | 2.1 |

Read the ratio as "how many times slower than the robot you may be." The first tower is forgiving, which is what we want. But the second is slightly *tighter* than the third, mostly because the robot walked into five crabs there. That's a flag for human testing: maybe the order is wrong, or maybe people dodge crabs better than a robot that ignores them.

And here's the honest status: **no strangers have played it yet.** These numbers are a hypothesis. Section 35 describes how to find out, and the "done when" line on our page isn't checked off until somebody does. If you try it, you're the playtest.

#### Exporting

An **export** packs your project with a copy of the engine. In the editor, install the **export templates** for your exact Godot version, add a Web preset in the Export window, and export. From the command line:

```bash
godot --headless --path . --export-release Web build/web/index.html
```

The result is a folder with an `index.html`, the game's data (about 0.5 MB in our case) and the engine as WebAssembly (about 40 MB, or 10 MB once compressed, as a good web server sends it). The engine is by far the largest part, and it's nearly the same size for a tiny game as for a big one.

You can't just double-click that HTML file, since browsers restrict what local files may load. Serve the folder instead:

```bash
cd build/web && python3 -m http.server 8000 --bind 127.0.0.1
```

Then open `http://127.0.0.1:8000`. Things to check in any web build, all of which differ from the editor: Is there sound after the first click? Do saves survive a reload? Does the keyboard work before you click on the game? Does it cope with a small window?

Our preset leaves **threads** off. That's Godot's default for the web, and it means ordinary hosts work without special server headers. It also leaves the tests and tools out of the shipped package.

#### The Finish-Line Checklist

| Check | Done? |
| :--- | :--- |
| Can be won and lost, and restarted in one press | |
| Pauses when the window loses focus | |
| Every menu works with keyboard only, and with a gamepad only | |
| Volume sliders reach zero | |
| Readable in grayscale, and at the largest text size | |
| No flashing | |
| Save survives closing, reloading and a deleted file | |
| Credits and licenses are in the game | |
| Version number is visible somewhere | |
| A build made from a *clean copy* of the repository runs | |
| Someone who isn't you finished it without help | |

The next-to-last catches the classic "works on my machine": a file you forgot to commit.

> **Try It Yourself (20 mins):** (a) Export the game and play it in a browser. (b) Go through the checklist for real. One of the items is *not* satisfied by our project as it stands (besides the last). Find it, and fix it. (c) Give the game to one person, say nothing, and write down the first thing they say out loud.

## Part 5: Out in the Real World

### 32. Performance: Budgets and Profiling

Players don't notice a fast game. They notice a hitch. Your job is to finish every frame on time, on *their* computer, which is older than yours.

#### Think in Milliseconds, Not FPS

At 60 frames per second you have $1000/60 = 16.7$ milliseconds for everything. At 30 fps it's 33.3, and at 120 it's 8.3. Milliseconds add up, while frame rates don't. "This effect costs 2 ms" is a useful sentence. "This effect costs 10 fps" isn't, because going from 60 to 50 fps costs 3.3 ms, but going from 200 to 190 costs a quarter of one.

![A bar divided into rules 2 ms, physics 2.5 ms, drawing 4 ms, audio 1.5 ms and spare 6.7 ms, ending at a deadline of 16.7 ms.](figures/budget.svg)

*Figure 20. An example budget (made-up numbers, not a measurement). The spare part isn't waste. It covers slower computers and bad moments.*

The *worst* frame matters more than the average. A game at 60 fps with a 100 ms freeze every few seconds has a fine average and feels awful.

#### CPU or GPU?

Two processors share the work, and the slower one sets the pace. The **CPU** runs rules, physics and scripts, and prepares lists of things to draw. The **GPU** draws them. A quick test: shrink the window a lot. If the frame rate jumps, the GPU was struggling with pixels. If it doesn't change, look at the CPU. *The "Pro Enough" Guide to Modern GPU Design* and *The "Pro Enough" Guide to Shaders & Real-Time Graphics* go deep on that side.

#### Measure First

Guessing is a great way to optimize the wrong thing for a weekend. Godot's editor has a **Profiler** and **Monitors** in its Debugger panel that show time per function, objects, and draw calls. For one function, a stopwatch is enough:

```gdscript
var start := Time.get_ticks_usec()
for tower_seed in 1000:
	Tower.build(tower_seed, 28, player.reach)
print("%.0f us per tower" % ((Time.get_ticks_usec() - start) / 1000.0))
```

On an Apple M5 Max, the best of five runs was 62 microseconds per tower. A phone might take many times longer, and it would *still* be invisible: we build one tower, once. That's the most valuable outcome of measuring. You learn what you can stop worrying about.

#### The Usual Suspects

| Symptom | Often it's | Try |
| :--- | :--- | :--- |
| Slow with many enemies | each one checking every other | a grid or an area query; spread work over frames |
| A hitch when something first appears | loading or shader compilation | load early, behind a menu |
| Slow only on big screens | too many pixels, layered transparency | lower internal resolution, fewer overlapping effects |
| Slowly gets worse | things created and never freed | watch the object count, use `queue_free()` |
| Many draw calls | hundreds of different textures or materials | share materials, combine images |

And the general order: do less, do it less often, do it with a better algorithm, and only then write cleverer code. For large counts of small things such as bullets, **pooling** (reusing objects instead of creating and freeing them) helps in many engines.

Test on the weakest device you intend to support, and do it early. Laptops also slow down when they're hot, so play for fifteen minutes, not one.

> **Try It Yourself (8 mins):** (a) How many milliseconds does going from 60 to 45 fps cost? From 144 to 129? (b) You have 200 enemies, and each checks its distance to all the others. How many checks per frame? What about 400 enemies? (c) Open the Profiler while playing *Wick*. Which function takes the most time?

### 33. Version Control for Games

Use Git from the first day. *The "Pro Enough" Guide to Git & GitHub* teaches it from scratch. This section covers only what's peculiar to games: they contain big files that Git can't merge.

#### What to Commit

For a Godot project:

- **Commit** `project.godot`, scenes, scripts, source assets, and the small `.import` and `.uid` files that appear beside them. They hold your import settings and the stable IDs that let you move files without breaking links.
- **Ignore** the `.godot/` folder. It's a cache that Godot rebuilds. Ignore your exported builds too.
- **Never commit** signing keys, store passwords or `export_credentials.cfg`.

Our ignore file for the game is really just two lines:

```text
.godot/
build/
```

(Unity projects must ignore `Library/` and commit every `.meta` file. Both mistakes are rites of passage.)

#### Big Files

Git stores every version of every file. Edit a 40 MB texture ten times and everyone who clones the repository downloads hundreds of megabytes. GitHub warns above 50 MiB per file and refuses anything over 100 MiB. **Git LFS** (Large File Storage) keeps big files elsewhere and puts small pointers in the repository:

```bash
git lfs install
git lfs track "*.psd" "*.wav" "*.blend"
git add .gitattributes
```

Turn it on *before* you add the files, and check your host's storage limits. Teams with truly enormous art often use **Perforce** instead, which was designed for that.

#### Scenes Don't Merge Well

Godot's `.tscn` files are text, so Git can merge them in principle. In practice two people editing the same scene will have a bad afternoon. Prevent it: split big scenes into small ones, and tell each other who's working on what. For pictures and sounds, there's no merging at all. Somebody's version wins.

#### Save the Playable Moments

Tag every build that you hand to somebody (`git tag playtest-3`). When a tester reports a bug, you can return to exactly what they played. And keep `main` playable at all times. If you do only one thing from this section, do that.

> **Try It Yourself (8 mins):** (a) Copy our `code/wick/` folder, delete `.godot/` if it exists, and open it. What does Godot do, and what does that tell you about ignoring the folder? (b) You accidentally committed a 300 MB video last week and removed it today. Is your repository small again? Why?

### 34. Multiplayer, in Outline

Read this section before you add multiplayer to your first game. Its main advice is: don't. Not because it's impossible, but because it multiplies the cost of nearly everything else. If you want people to play *together*, consider two players on one keyboard or couch. It's charming, and about a hundredth of the work.

#### The Core Problem

Information takes time to travel. Within a city it might be 10 to 20 milliseconds each way, and across an ocean over 100. So every player sees a slightly different, slightly old world, and the whole art is in hiding that.

```mermaid
sequenceDiagram
    participant A as Player A
    participant S as Server
    participant B as Player B
    A->>A: Jump now (predicted)
    A->>S: "I pressed jump"
    S->>S: Check it, apply the rules
    S->>A: "You are here" (correct if needed)
    S->>B: "A jumped"
    B->>B: Draw A slightly in the past, smoothly
```

*Figure 21. The common shape of a fast online game. Player A never waits for the server, and Player B sees A a moment late.*

- **Who's in charge?** Usually a **server** holds the truth. If each player's own computer decides, cheating is trivial.
- **Client-side prediction:** your own character moves immediately, and the server corrects it if it disagrees.
- **Interpolation:** other players are drawn slightly in the past, blended between updates. It's Section 7's trick again.
- **Rollback:** the game guesses the opponent's input, and if the guess was wrong it rewinds and replays a few ticks. Popular in fighting games. It requires a perfectly repeatable simulation.

#### Choose the Easiest Kind That Works

| Kind | Difficulty | Examples |
| :--- | :--- | :--- |
| Leaderboards, shared daily seed | low | race against a list |
| Turn-based | low to medium | cards, chess |
| Slow and cooperative | medium | farming, building |
| Fast and competitive | very high | shooters, fighters |

Then add everything that isn't code: servers that cost money monthly, players who need somebody to play *with* (an empty lobby kills a small game), cheaters, and **moderation**. Any text or voice chat between strangers brings a duty of care: at the very least mute, block and report. If children may play, see Section 37 before you add chat of any sort.

Godot has high-level multiplayer built in, and *The "Pro Enough" Guide to IP Networking* explains what's under it.

> **Try It Yourself (5 mins):** (a) A signal takes 60 ms each way. Without prediction, how long after pressing jump would you see your character move? How many ticks at 60 Hz is that? (b) Design a "multiplayer" feature for *Wick* that needs no server at all. (c) Why would `randf()` in the game rules break rollback?

### 35. Playtesting: Watching People Suffer, Politely

You can't see your own game any more. You know where every ledge is and what every icon means. A **playtest** borrows somebody else's eyes, and it's the most useful hour in game development.

#### How to Run One

1. **Start embarrassingly early**, with gray boxes. Feedback on a finished game is a list of regrets.
2. **Get people who aren't your friends**, if you can, and at least one who rarely plays games.
3. **Say this:** "I'm testing the game, not you. Please think out loud. I can't answer questions while you play." Then be quiet.
4. **Stay quiet.** This is agony. When they miss the obvious door, write it down. You won't be there to explain when strangers download it.
5. **Watch hands and faces.** Leaning in, sighing, reaching for a phone: that's your data.
6. **Ask afterward**, with open questions: "What was going on there?" "When were you most confused?" "What would you tell a friend this game is?" Avoid "Did you like it?" People are kind, and they'll say yes.

Three to five testers per round is plenty to find the big problems. Fix those, then find *new* people, because you only get one first impression per person.

If you record video or keep names, get permission. If a tester is a child, get a parent's.

#### Reading Feedback

Players are nearly always right that something is wrong, and often wrong about the fix. "Make the jump higher" may really mean "I can't tell which ledges I can reach." Hunt for the problem behind the suggestion.

| They say | It might mean |
| :--- | :--- |
| "It's too hard" | the last failure felt unfair, or restarting is slow |
| "The controls are bad" | input delay, no buffer, or an unclear landing spot |
| "It's boring" | no decisions for the last minute |
| "I didn't know I could do that" | the introduction beat is missing |
| "It's good!" (looking at a phone) | it isn't, yet |

#### A Log You Can Copy

| Tester | Experience | Where they got stuck | What they said | Quit or finished? | Change to try |
| :--- | :--- | :--- | :--- | :--- | :--- |
| P1 | plays daily | | | | |
| P2 | hardly plays | | | | |

For *Wick*, the first questions would be: do people understand that lamps hold the water, without being told? Is Gull Tower really harder than The Long Light, as the robot suggests? Does anyone quit before the second tower?

> **Try It Yourself (30 mins):** Run a real playtest of any small game with one person, following the steps above. Afterward, count how many times you had to stop yourself from speaking. Each one is something that the game should be saying.

### 36. Shipping: the Web, itch.io, Steam and Phones

Shipping is a skill of its own, and the first time is easier when the stakes are small. Release your first game for free on the web. You'll learn the whole pipeline, and people are generous toward a free little game.

```mermaid
flowchart LR
    A["Feature freeze"] --> B["Release build from a clean copy"]
    B --> C["Test the build, not the editor"]
    C --> D["Store page: name, pictures, text"]
    D --> E["Age rating and privacy forms"]
    E --> F["Review and waiting periods"]
    F --> G["Launch"]
    G --> H["Watch, fix, thank people"]
```

*Figure 22. The road to release. Beginners plan for the first box and the last.*

#### What Each Store Wants (December 2026)

| Store | Cost to enter | The store's share | Know before you go |
| :--- | :--- | :--- | :--- |
| **itch.io** | free | you choose; the default is 10%, plus payment processing | Web games: a ZIP with up to 1,000 files and 500 MB unpacked |
| **Steam** | \$100 per game, returned after \$1,000 in adjusted gross revenue | 30%, falling to 25% above \$10 million and 20% above \$50 million | 21 days between paying the fee and releasing, for your first titles; page public as "coming soon" for at least 2 weeks |
| **Epic Games Store** | check their current terms | 0% on a product's first \$1 million per year, then 12% | also relevant to Unreal's reduced royalty |
| **Apple App Store** | \$99 per year | 30%, or 15% in the Small Business Program (under \$1 million a year) | every version is reviewed by people |
| **Google Play** | \$25 once | changing region by region during 2026; the new scheme starts at 10% on the first \$1 million a year | new personal accounts need a closed test with 12 testers for 14 days |

*(Simplified, and from the stores' own pages in December 2026 where possible. Exceptions abound. Read the current terms.)*

#### itch.io, Step by Step in Outline

Export for the web as in Section 31, make sure `index.html` is at the top level of the folder, ZIP the *contents*, create a project, choose the HTML kind, upload, mark the file as playable in the browser, and set the size of the game frame. Keep it as a draft and try it yourself before you make it public.

#### Steam

Start early, because the calendar rules above add up. There's identity, bank and tax paperwork; Valve says tax verification alone can take up to 30 days. The store page is reviewed first, typically in 3 to 5 business days, and they suggest submitting it at least a week before you need it. The game build is reviewed too. You'll also fill in a **content survey**, which asks about mature content and about generative AI used in what players see or hear.

Publish the store page as soon as it looks good, usually months ahead, since **wishlists** collected before launch are how most of your first-week players find out. Also keep in mind that Steam generally refunds games on request within 14 days if they've been played less than two hours. That's relevant if your game is 40 minutes long.

#### Phones

Mobile means touch controls, notches, battery life, interruptions and dozens of screen shapes, so treat it as a redesign, not an export button. Apple rejects apps that crash, contain placeholder content or are little more than a wrapped website. If you have accounts, people must be able to delete theirs in the app. Google requires new apps and updates to target a recent Android version (Android 16, API level 36, since August 31, 2026). *The "Pro Enough" Guide to App Development, from Idea to App Store* walks through both stores.

#### Being Found

Honest news: thousands of games come out every month, and most are seen by nearly nobody. You can't control luck, but you can control this much:

- **The first picture.** Show play, not a logo.
- **The first sentence.** What do I *do* in this game?
- **The first seconds of the trailer.** Start with action. Nobody waits for your logo animation.
- **Talking to people early**, in places where fans of that kind of game already gather, as a person rather than an advertisement.

And measure success sensibly for a first game: finished, public, and ten strangers played it. That's a real achievement.

> **Try It Yourself (20 mins):** (a) Write the first sentence of *Wick*'s store page in at most 20 words, with a verb. (b) You want to launch your first Steam game on June 1. Using the 21-day and two-week rules and a week for reviews, which steps have to happen by when? (c) At \$5 a copy, how many full-price sales is \$1,000 of gross revenue?

### 37. Ratings, Privacy and Players Who Are Kids

> [!IMPORTANT]
> This section is general information, not legal advice. Laws differ between countries and are changing fast in this area. If your game is aimed at children, collects personal data or sells anything random, talk to a lawyer who knows games.

#### Age Ratings

Most countries have a rating system: **ESRB** in North America, **PEGI** in much of Europe, **USK** in Germany, **CERO** in Japan, and others. For digital games, you usually don't have to approach each one. Through the **International Age Rating Coalition (IARC)**, you fill in one questionnaire inside a participating store, such as Google Play or the Microsoft Store, and receive ratings for many regions. It's free to developers. Other stores, such as Apple's, have their own questionnaires. Answer truthfully, and again whenever an update changes the content: a wrong rating can get a game pulled.

Ratings are no longer only about blood. Since June 2026, PEGI also looks at *how a game behaves*: in-game purchases, paid random items, pressure to come back every day, and communication. A new game with paid random items generally receives a PEGI 16.

#### Collect Nothing, and Sleep Well

The simplest privacy policy is the truth that you don't collect anything. *Wick* has no accounts, no analytics and no network code; times are stored on your own device. If you don't need the data, don't take it.

Remember that things you *add* can collect data for you: ad networks, analytics packages, crash reporters, leaderboards. You're responsible for all of it, and the app stores require you to declare it. In Europe, the GDPR requires a legal basis for using personal data. Many US states and other countries have their own laws.

#### Children

In the United States, **COPPA** covers online services directed at children under 13, and those that knowingly collect their personal information. "Personal information" is broad; it includes persistent identifiers used by advertising systems. In general you need a parent's verifiable consent *before* collecting. The rule was updated in 2025, with most changes binding since April 22, 2026, including a separate parental consent before sharing a child's data with third parties for targeted advertising.

"It's a game for everyone" isn't a shield. Bright cartoon characters and simple play may lead regulators to see it as directed at children. Practical steps:

- For a kids' game: no third-party ads or analytics, no chat, no links out without a parental gate. Apple's Kids Category requires most of that already.
- Never ask for more than you need, and never use a child's friends or fears to sell something.
- Chat between strangers is the riskiest feature you can add. Preset phrases are far safer than free text.

> **Try It Yourself (10 mins):** (a) List every piece of data that *Wick* stores and where. (b) Now imagine adding an online leaderboard with nicknames. What new data, risks and duties appear? (c) Design a version of that leaderboard that stores nothing about a person.

### 38. Money and Ethics

Wanting to be paid for your work is fine. *How* you get paid shapes the game itself.

#### The Ways Games Earn

| Model | Works when | The catch |
| :--- | :--- | :--- |
| **Free** | learning, portfolio, joy | none, really |
| **Pay once** | a clear, complete experience | you have to convince people up front |
| **Demo, then pay** | the first ten minutes sell the rest | the demo is one more thing to maintain |
| **Expansions** | people want more | don't cut the ending out and sell it back |
| **Cosmetics** | long-lived multiplayer | needs a large audience |
| **Ads** | short mobile games | privacy duties, and it interrupts the fun |
| **Subscription or live service** | a team that can feed it for years | never-ending work |

For a first commercial game, *pay once* is easiest to build and easiest to feel good about.

Do the sums before you quit anything. A \$5 game on a store that takes 30% leaves \$3.50. A thousand sales is \$3,500, before refunds, taxes and discounts. If it took you 500 hours, that's under \$7 per hour. Many good games never sell a thousand copies. *The "Pro Enough" Guide to Starting a Small Business* covers companies, taxes and contracts.

#### Loot Boxes

A **loot box** sells a random reward: you pay first, then find out what you got. Critics compare it with gambling, and for a small share of players the spending is ruinous. The rules are tightening:

- **Apple** requires apps to show the odds before purchase.
- **PEGI** gives newly rated games with paid random items at least a 16, as a rule.
- **Belgium's** regulator declared paid loot boxes illegal gambling in 2018.
- **Brazil** has prohibited paid loot boxes in games likely to be used by minors since March 2026.
- In the **US**, the Federal Trade Commission announced a \$20 million settlement with the company behind *Genshin Impact* in January 2025. It included a ban on selling loot boxes to under-16s without a parent's consent.

The simple solution is to sell people the thing they want, with a price on it.

#### Dark Patterns

A **dark pattern** is a design that works against the person using it. Learn to recognize them so you don't build one by copying a popular game:

- a "Buy" button where "Continue" was a moment ago;
- several layers of invented coins that hide what something costs in real money;
- countdown offers that restart when they expire;
- punishing people for not playing today;
- making it easy to pay and hard to cancel or get a refund.

This isn't only a matter of taste. In 2022 the FTC announced that Epic Games would pay \$245 million over *Fortnite* designs that led players into unwanted purchases, along with a separate \$275 million penalty over children's privacy.

A test for any mechanic: **would you be comfortable explaining to the player, face to face, exactly how it works and why it's there?** "It's there to bring you back because you'd miss the game" is fine. "It's there because you'd otherwise notice what you've spent" isn't.

#### Look After Yourself, Too

The industry has a history of **crunch**, long stretches of unpaid overtime. Solo developers do it to themselves. Tired people write bugs, and burned-out people don't finish games. Cut scope, not sleep.

> **Try It Yourself (10 mins):** (a) A \$10 game sells 600 copies at full price on a store with a 30% cut. What reaches you before taxes and refunds? If it took 400 hours, what's that per hour? (b) Open a free mobile game and list every dark pattern you find in the first ten minutes. (c) Redesign one so that it still earns money, honestly.

### 39. Licenses, Credits, Postmortems and Your Next Game

#### Using Other People's Work

You don't have to make everything. You do have to have permission. "I found it on the internet" isn't permission, and neither is "I credited them." Common licenses:

| License | May I sell my game with it? | What I owe |
| :--- | :--- | :--- |
| **CC0** (public domain) | yes | nothing, though a thank-you is kind |
| **CC BY** | yes | credit, a link to the license, and a note about changes |
| **CC BY-SA** | yes, with care | credit, and adapted versions must use the same license |
| **CC BY-NC** | no, if there's money involved | avoid it for anything you may ever sell |
| **MIT, BSD, Apache** (code) | yes | include the license text |
| **GPL** (code) | yes, but your game's code may have to be shared under it too | understand it first, and note it can conflict with some stores |
| **Store or marketplace license** | usually | read it; some forbid redistribution or limit the engine |
| **Fonts** | depends | needs to allow *embedding in software*; the SIL Open Font License does |

Good sources include **Kenney** (large packs, all CC0), **OpenGameArt** and **Freesound** (check each item's license) and **Google Fonts**. *The "Pro Enough" Guide to 3D Modeling* and *The "Pro Enough" Guide to Creating with AI* discuss 3D assets and AI-generated ones.

Keep a file from day one, updated at the moment you add something. Three months later you won't remember:

```text
FILE              SOURCE                    AUTHOR     LICENSE    CHANGED?
door_creak.wav    example.com/sounds/123    A. Maker   CC BY 4.0  trimmed
```

Godot itself is under the MIT license, so your game has to include its notice somewhere. A line on the credits screen linking to godotengine.org/license is one of the ways that Godot's documentation accepts. Our credits page does exactly that.

And credit *people*: testers, friends who helped, whoever brought you tea. It costs nothing.

#### The Postmortem

When it's done, or when you stop, spend one hour writing a **postmortem**:

1. What did I set out to make? What did I make?
2. Three things that went well, and why.
3. Three that didn't, and why.
4. How long did I think it would take, and how long did it take? (Write down the ratio. It's your personal multiplier for next time.)
5. What will I do differently?

*Wick*'s own, as far as it can be written before anyone has played it. **Went well:** the rules lived apart from the screen, so testing was easy; the robot found a design flaw, not just a bug; the cut list held. **Went less well:** the generated towers all have the same rhythm; the second tower may be out of order; the version number never made it onto the screen. **Next time:** a stranger should play it before the options menu is built, not after.

#### What Next?

Make another small one. Then another. Three finished tiny games teach more than one abandoned giant. A decent path: a clone with a twist, a jam game, a small original, and only then something you'd charge for. For work in the industry, a portfolio of finished, playable things with a clear note on what *you* did beats a folder of tutorials.

> **Try It Yourself (15 mins):** (a) You want to use a CC BY-NC song in a free game with a "donate" button. Is it safe? What would you do? (b) Write a postmortem for the last project you finished *or* abandoned, games or not. (c) Pick the date of a game jam in the next two months and put it on your calendar.

### 40. My Game Is Broken (or No Fun), Now What?

Something's wrong. Breathe. It's one of two very different problems, and mixing them up wastes days.

```mermaid
flowchart TD
    A["Something is wrong"] --> B{"Does it do what I intended?"}
    B -- "no: broken" --> C["Make it happen again, every time"]
    C --> D["Read the FIRST error"]
    D --> E["Halve the problem until it's tiny"]
    E --> F["Fix it, then add a test"]
    B -- "yes, but no fun" --> G["Watch someone play"]
    G --> H["Where did interest drop?"]
    H --> I["Change one big thing, test again"]
```

*Figure 23. A bug is a difference between intent and behavior. No fun means the intent needs work.*

#### It's Broken

**The method.** (1) Reproduce it. A bug you can trigger is half solved. Fixed seeds and a fixed timestep help enormously. (2) Read the *first* error in the output, not the last. Later ones are often consequences. (3) What changed since it worked? `git diff` knows. (4) Cut the problem in half: disable half the scene, then half of that. (5) Print or draw what you *believe* is true, such as the state, the speed, the target. One belief will be wrong.

| Symptom | Usual cause | First thing to try |
| :--- | :--- | :--- |
| Runs faster on a better computer | missing `delta` | Section 6: is it a rate? |
| Falls through the floor | layers and masks, or no shape | turn on *Visible Collision Shapes* in the Debug menu |
| Passes through thin walls | tunneling | sweep, use rays, thicken the wall (Section 13) |
| Jump sometimes doesn't work | pressing a hair early or late | buffer and coyote time (Section 8) |
| Jitter while moving | rules and drawing out of step, or camera in the wrong function | physics interpolation; move the camera on the physics tick |
| "Invalid access … on a null instance" | the node isn't there *yet*, or any more | check the path; use `_ready`; `is_instance_valid()` |
| "Not declared in the current scope" on a fresh copy | project never imported | `godot --headless --path . --import` |
| Drifts with nobody touching the stick | no dead zone | Section 8 |
| Works in the editor, not in the export | file missing from the export, or upper and lower case in a file name | check the export filter; keep names lowercase |
| Web build is silent | the browser wants a click first | start sound after input |
| Web build shows an error about isolation or shared memory | exported with threads, on a host without the headers | export without threads |
| Pausing doesn't pause everything, or freezes the menu | process mode | menus *Always*, world *Pausable* |
| A hitch the first time something appears | loading in the middle of play | load it before play begins |
| Old saves crash the new version | no version number, no checks | Section 22 |

#### It Works, but It's No Fun

First, strip it down: turn off the art, the music and the upgrades, and play only the core verb. Is *that* pleasant? If not, stop adding and fix it. If yes, work along this list:

1. **Is the goal clear?** Ask a player what they're trying to do.
2. **Does every action get an answer**, right away?
3. **Are there decisions**, or only instructions?
4. **Is something at stake?** No risk, no tension. All risk, no joy.
5. **Is the bad luck or the failure *mine*?** Players accept a loss they understand.
6. **How long from failing to trying again?** Aim for a second or two.
7. **Double it or halve it.** Twice the speed, half the enemies, a third of the length. Extremes reveal what matters.
8. **Take something out.** The fun is often hiding behind a feature you're proud of.

If it still isn't fun after a few honest rounds, you may stop. Write the postmortem, keep the parts, and start the next one. Professionals abandon prototypes all the time. The skill isn't in never being wrong, it's in finding out cheaply.

> [!TIP]
> **The most common fix of all: go for a walk.** The second most common: explain the bug out loud to someone, or to a rubber duck. You'll often hear the mistake in your own sentence.

> **Try It Yourself (10 mins):** Match each report to a likely cause and a first check. (a) "On my friend's 144 Hz monitor the enemies are super quick." (b) "The door sound plays 60 times a second." (c) "It worked on Windows, but the Linux build can't find `Player.PNG`." (d) "I finished it, and I can't say why I'd play again."

## Appendix A: The "Pro Enough" Game Development Cheat Sheet

#### Formulas and Numbers

| You want | Use | Note |
| :--- | :--- | :--- |
| Move at a steady speed | `position += velocity * delta` | rates get `delta`, one-time events don't |
| Smooth following | `lerpf(a, b, 1.0 - exp(-k * delta))` | bigger `k` is snappier; same at any frame rate |
| Launch speed for a jump | $v = 2h/t$ | $h$ height, $t$ time to the top |
| Gravity for a jump | $g = 2h/t^2$ | multiply by 1.5 to 2 when falling |
| Interpolated drawing | previous + (current − previous) × leftover / step | about one tick late, and smooth |
| Dead zone | (length − inner) / (outer − inner), clamped to 0–1 | keep the direction |
| Frame budget | 1000 / fps | 60 fps: 16.7 ms; 30: 33.3; 120: 8.3 |
| Fastest thing that can't tunnel | (object + wall thickness) × ticks per second | only when not sweeping |
| Slider to decibels | `linear_to_db(x)` | half is about −6 dB |
| Longest wait in a shuffle bag of $n$ | $2n - 1$ | 7 for four items |

#### Good Starting Values

| Thing | Start with | Then |
| :--- | :--- | :--- |
| Physics rate | 60 per second | leave it alone unless you have a reason |
| Coyote time, jump buffer | 0.10 s, 0.12 s | feel it with new players |
| Dead zone | 0.2 inner, 0.95 outer | let players adjust it |
| Jump distance used by a level | up to 65% comfortable, 85% hard | never 100% |
| Enemy warning | 0.4 to 0.6 s | shorter as skill grows |
| Pitch variation on repeated sounds | about ±5% | |
| Text at 1080p | 26 px on a TV, 18 px on a PC | scalable to 200% |
| Flashes | at most 3 in any second | none is better |
| Restart after failing | under 2 seconds | |

#### Godot: What to Reach For

| Job | Tool |
| :--- | :--- |
| Player or enemy you control | `CharacterBody2D`, `move_and_slide()` |
| Crates, balls, debris | `RigidBody2D` |
| Pickups, triggers, hurt zones | `Area2D`, the `body_entered` signal |
| Rules and movement | `_physics_process(delta)` |
| Display and decoration | `_process(delta)` |
| Tell others something happened | `signal`, `emit()`, `connect()` |
| Settings and sound for the whole game | an autoload |
| Move something from A to B nicely | `create_tween()` |
| Paths on a grid | `AStarGrid2D` |
| Smooth randomness | `FastNoiseLite` |
| Repeatable randomness | your own `RandomNumberGenerator` with a `seed` |
| Save location | `user://` |
| Tiles | `TileMapLayer` |
| Remove something safely | `queue_free()` |

#### Commands

| Job | Command |
| :--- | :--- |
| Version | `godot --version` |
| Import a fresh copy | `godot --headless --path . --import` |
| Run a script with no window | `godot --headless --path . -s file.gd` |
| Run a test scene as fast as possible | `godot --headless --fixed-fps 60 --path . res://tests/robot.tscn` |
| All of Wick's tests | `./test.sh` |
| Export for the web | `godot --headless --path . --export-release Web build/web/index.html` |
| Try the web build | `python3 -m http.server 8000 --bind 127.0.0.1` in the build folder |

#### Before You Add a Feature

| Ask | If the answer is no |
| :--- | :--- |
| Does it make the core verb better? | put it on the Later list |
| Will it work with everything that exists? | multiply the cost, then decide |
| Could I remove something instead? | try that first |
| Would I notice if it were missing? | you've saved a week |

## Appendix B: The "Pro Enough" Glossary

### A

- **A\* (A star):** a pathfinding method that searches from the start but favors squares that look closer to the goal.
- **Accessibility:** designing so that people with different bodies, senses, minds and situations can play.
- **Actor:** Unreal's name for a thing placed in a level; loosely, any game character or object.
- **Analytics:** data collected about how people play. Brings privacy duties.
- **Anticipation:** a small motion that prepares the eye for a bigger one.
- **Area2D:** the Godot node that detects overlaps without blocking anything.
- **Arrive:** a steering rule that slows down near the target.
- **Asset:** any non-code ingredient: pictures, models, sounds, fonts.
- **Autoload:** a Godot script or scene loaded at startup and reachable everywhere by name.

### B

- **Base resolution:** the screen size you design for, before the engine scales it.
- **Behavior tree:** a decision structure made of selectors, sequences and actions, read by priority.
- **Bevy:** an open-source game engine for the Rust language.
- **Blueprint:** Unreal's visual, node-based programming system.
- **Boids:** Craig Reynolds's flocking model built from simple steering rules.
- **Buffering (jump):** remembering a button pressed slightly too early.
- **Build:** a packaged version of a game that runs without the editor.
- **Bus (audio):** a named channel that groups sounds for volume and effects.

### C

- **CC0, CC BY, CC BY-SA, CC BY-NC:** Creative Commons licenses: no conditions; credit; credit and share alike; credit and non-commercial only.
- **CCD (Continuous Collision Detection):** checking the path of a moving object instead of only its end point.
- **CERO:** Japan's age-rating organization for games.
- **CharacterBody2D:** a Godot body that your code moves directly, with collision handling.
- **Client:** the player's side of an online game.
- **Client-side prediction:** moving your own character at once, before the server confirms.
- **Compatibility renderer:** Godot's most widely supported drawing mode, and the only one for the web.
- **Component:** a reusable part attached to a game object.
- **Construct:** a commercial browser-based 2D engine that needs little code.
- **COPPA (Children's Online Privacy Protection Act):** the US law about collecting data from children under 13.
- **Core loop:** the sequence of actions that a player repeats most.
- **Coyote time:** a short grace period for jumping after leaving a ledge.
- **CPU:** the general-purpose processor that runs rules and scripts.
- **Crunch:** long periods of overtime before a deadline.

### D

- **Dark pattern:** a design that tricks or pressures people against their own interest.
- **Dead zone:** the range of small stick movements that a game ignores; also a region where a camera doesn't move.
- **Decibel (dB):** a ratio scale for loudness. In digital audio, 0 is the maximum.
- **Defold:** a free engine that's strong in 2D and mobile games.
- **Delta (time):** seconds since the last frame or tick.
- **Draw call:** one instruction from the CPU telling the GPU to draw something.

### E

- **Easing:** changing speed over the course of a motion, so it starts or ends gently.
- **Engine:** the reusable foundation of a game: drawing, sound, input, physics, tools.
- **Enum:** a named list of possible values, handy for states.
- **ESRB (Entertainment Software Rating Board):** the age-rating organization for North America.
- **Export:** turning a project into something that runs on its own.
- **Export template:** the prebuilt copy of Godot that gets packed with your game.

### F

- **Feature freeze:** the date after which you only fix and polish.
- **Finite state machine (FSM):** a system that's in exactly one state at a time, with defined ways to change.
- **Fixed timestep:** simulating in equal steps, whatever the drawing rate.
- **Flow:** absorption that comes when challenge and skill are well matched.
- **Frame:** one drawn picture; also one lap of the game loop.
- **FPS (frames per second):** how many frames are drawn each second.
- **FTC (Federal Trade Commission):** the US consumer-protection agency.

### G

- **Game feel:** how responsive and pleasant control is, moment to moment.
- **Game jam:** an event for making a game in a short, fixed time.
- **Game loop:** the endless cycle of input, update and draw.
- **GameMaker:** a commercial engine focused on 2D. Its language is **GML**.
- **GDPR (General Data Protection Regulation):** the European Union's privacy law.
- **GDScript:** Godot's own programming language.
- **Git, Git LFS:** version control, and its extension for large files.
- **Godot:** the free, open-source engine used in this guide.
- **GPL:** a software license that requires derived programs to be shared under the same terms.
- **GPU:** the processor that draws.
- **Graybox:** a level made of plain blocks for testing before any art. Also called a blockout.

### H

- **Hit pause:** a very short freeze on impact to add weight.
- **HUD (heads-up display):** information drawn over the game.
- **Hysteresis:** using different thresholds for switching on and off, to prevent flickering.

### I

- **IARC (International Age Rating Coalition):** one questionnaire that produces ratings for many regions through participating stores.
- **Input Map:** Godot's table that links actions to keys and buttons.
- **Interpolation:** calculating values in between; here, drawing between two ticks.
- **itch.io:** an open store and community popular with small developers and jams.

### J

- **JSON:** a plain-text data format, used here for saves.
- **Juice:** extra feedback that makes actions satisfying.

### K

- **Kenney:** a maker of large CC0 asset packs.
- **Keyframe:** a value set at a moment in time, with the engine filling in the rest.

### L

- **Latency:** delay between a cause and its visible effect.
- **Layer and mask:** what a physics object is, and what it looks for.
- **Lerp (linear interpolation):** moving a fraction of the way from one value to another.
- **Loot box:** a purchase whose contents are random and revealed after payment.
- **LÖVE:** a free library for making 2D games in Lua.
- **LTS (long-term support):** a release that gets fixes for an extended period.

### M

- **MIT license:** a permissive open-source license that asks you to keep its notice.
- **Mix:** the balance of all sounds in a game.
- **Moderation:** handling harmful behavior and content from players.

### N

- **Navigation mesh:** a simplified map of the places where characters can walk.
- **Node:** the basic building block in Godot.
- **Noise:** smooth, natural-looking randomness.
- **Normalize:** make a vector's length 1, keeping its direction.

### O

- **Observer pattern:** objects announce events, and others subscribe. Godot's signals are an example.
- **One-way platform:** a platform that you can jump through from below.
- **OpenGameArt, Freesound:** libraries of shared art and sound, with varying licenses.

### P

- **PEGI (Pan European Game Information):** the age-rating system used in much of Europe.
- **Perforce:** version control common in studios with very large files.
- **Phaser:** a JavaScript library for 2D web games.
- **Photosensitivity:** having seizures or other harm triggered by flashing light or patterns.
- **Physics tick:** one fixed step of the simulation.
- **Playtest:** watching people play in order to learn.
- **Pooling:** reusing objects instead of creating and destroying them.
- **Postmortem:** a short written review after a project ends.
- **Procedural generation:** making content from rules and randomness.
- **Profiler:** a tool that shows where time goes.
- **Prototype:** a quick, rough version made to answer a question.
- **Pseudo-random:** random-looking, but fully determined by a seed.

### R

- **raylib:** a small, free C library for making games.
- **Raycast:** checking what a straight line hits.
- **Ren'Py:** a free engine for visual novels.
- **RigidBody2D:** a Godot body moved by the physics engine.
- **Rollback:** rewinding and replaying the simulation when a guess about an online opponent was wrong.
- **RPG Maker:** a commercial tool for classic role-playing games.
- **Royalty:** a share of revenue paid to a licensor, such as an engine maker.
- **Rubber banding:** quietly adjusting difficulty to keep a contest close.

### S

- **Scene:** a saved branch of nodes in Godot.
- **Scope:** how much you've decided to build.
- **Seed:** the starting number for pseudo-random generation.
- **Seek:** a steering rule that heads for a target at full speed.
- **Selector, sequence:** behavior-tree branches meaning "or else" and "and then."
- **Server:** the computer that holds the official state of an online game.
- **Shuffle bag:** drawing without replacement so that streaks are limited.
- **Signal:** Godot's event system.
- **Silhouette:** a character's outline, which should be readable by itself.
- **SIL Open Font License:** a common license that lets fonts be bundled with software.
- **Spiral of death:** when catching up on missed steps takes so long that more are missed.
- **Squash and stretch:** deforming a body to show weight and speed.
- **StaticBody2D:** a Godot body that doesn't move by itself.
- **Steam, Steamworks:** Valve's PC game store, and its tools for developers.
- **Steering:** moment-to-moment rules for movement.

### T

- **Telegraph:** a warning before an attack.
- **Three.js:** a JavaScript library for 3D on the web.
- **Trauma:** a 0-to-1 value that drives screen shake.
- **Tunneling:** passing through a thin object between two ticks.
- **Tween:** an animation from one value to another over time.

### U

- **UID:** a stable identifier that Godot gives to files, so links survive renaming.
- **Unity:** a widely used commercial engine programmed in C#.
- **Unreal Engine:** Epic's engine, known for high-end 3D.
- **USK:** Germany's age-rating organization for games.

### V

- **Vector:** a direction with a length.
- **Vertical slice:** a small part of a game finished to full quality.

### W

- **WCAG (Web Content Accessibility Guidelines):** the web's accessibility standard, including limits on flashing and contrast.
- **WebAssembly, WebGL:** the technologies that let engines run and draw inside a browser.
- **Wishlist:** a list where Steam users save games they're interested in.

### X

- **Xbox Accessibility Guidelines (XAG):** Microsoft's published advice on accessible games.

## Appendix C: Where to Learn More

### Books

- **Game Programming Patterns** by Robert Nystrom. The clearest book on structuring game code, and free to read on its website.
- **The Art of Game Design: A Book of Lenses** by Jesse Schell. A big toolbox of questions to ask about your design.
- **A Theory of Fun for Game Design** by Raph Koster. Short and illustrated; argues that fun is learning.
- **Designing Games** by Tynan Sylvester (O'Reilly). How mechanics create emotions.
- **Game Feel** by Steve Swink. A whole book about Section 15.
- **Level Up! The Guide to Great Video Game Design** by Scott Rogers. Friendly and practical, strong on levels.
- **Game Engine Architecture** by Jason Gregory. How large engines are put together, for when you want to look underneath.
- **Blood, Sweat, and Pixels** by Jason Schreier. True stories of how hard finishing is, even for professionals.

### Official Docs and References

- **[docs.godotengine.org](https://docs.godotengine.org):** the manual and class reference. Check that the version in the corner matches yours. Do the "Your first 2D game" tutorial.
- **Unity Learn** and **Epic's developer documentation:** free courses and references for the other two big engines.
- **[Steamworks documentation](https://partner.steamgames.com/doc/home)** and **itch.io's creator docs:** the current rules, straight from the source.
- **[Game Accessibility Guidelines](https://gameaccessibilityguidelines.com)** and **Microsoft's Xbox Accessibility Guidelines:** concrete, prioritized advice.

### Articles and Talks

- **"Fix Your Timestep!"** by Glenn Fiedler. The classic explanation of Section 7.
- **[Red Blob Games](https://www.redblobgames.com)** by Amit Patel. Interactive explanations of pathfinding, grids and noise. A treasure.
- **["Celeste & Forgiveness"](https://maddymakesgames.com/articles/celeste_and_forgiveness/)** by Maddy Thorson. Small kindnesses in a famously hard game.
- **"Juice it or lose it"** by Martin Jonasson and Petri Purho, and **"The Art of Screenshake"** by Jan Willem Nijman. Two lively talks about feedback.
- **"Building a Better Jump"** by Kyle Pittman (GDC). The jump formulas, taken further.
- **"Steering Behaviors for Autonomous Characters"** by Craig Reynolds. The original source for Section 17's first layer.

### YouTube and Video

- **Game Maker's Toolkit:** thoughtful videos about design, with a popular yearly jam.
- **GDC:** hundreds of free talks by people who shipped the games you know.
- **GDQuest:** Godot tutorials with good habits.

### Communities and Practice

- **itch.io jams:** there's always one starting soon. Pick a small, friendly one.
- **Global Game Jam:** a yearly in-person event at locations around the world.
- **The Godot forum and Discord,** and general game development forums. Search first, then ask with a small example.
- **Your local library, school or maker space.** The best playtesters are in the room.

### Sibling Guides

- *The "Pro Enough" Guide to 3D Math & Transformations*, *3D Modeling*, *Organic Modeling & Digital Sculpting* and *Shaders & Real-Time Graphics* for the third dimension.
- *The "Pro Enough" Guide to Music Theory & Songwriting* and *Recording, Mixing & Spatial Audio* for sound.
- *The "Pro Enough" Guide to Git & GitHub*, *Python*, *JavaScript* and *Algorithms & Data Structures* for the code.
- *The "Pro Enough" Guide to Creating with AI* for generated assets, and *Starting a Small Business* for the paperwork.

### One Final Rule of Being "Pro Enough"

**A finished small game beats an unfinished masterpiece.** Nobody can play the one in your head. Go make something tiny, show it to one person, and make the next one better.

## Appendix D: Answers to the Try It Yourself Problems

Exercises about your own ideas, games or opinions have no single answer; where that's the case, there's a note on what to look for.

**§1.** Open. A good answer for the producer: the feature would have multiplied testing, or blurred what the game is about.

**§2.** (a) Goal: three in a row. Verb: place a mark. Obstacle: the opponent. Feedback: the mark on the board. (b) Interesting decisions: the best move is always known. (c) Open; one example is that each player may have only three marks at a time and must move the oldest.

**§3.** Open. If (b) still has "and" in it twice, cut again.

**§4.** Open. One reason is enough. "It's the one I know" is a good one.

**§5.** (b) It moves 300 pixels per *frame*, about 18,000 per second at 60 fps, and vanishes off the screen. (c) $300 \times 0.5 = 150$ pixels, in 30 frames.

**§6.** (a) $12/60 = 0.2$ and $12/144 \approx 0.083$. (b) The countdown and the clouds. The coin and the jump's launch speed are one-time events. (c) Up, to about 99.8.

**§7.** (a) The pool holds 45 ms: 2 ticks (33.3 ms), with 11.7 ms left. (b) $8.35/16.7 = 0.5$, so at 93. (c) 120.

**§8.** (a) 0, 0.5 and 1.0. (b) 6. (c) Typical words: "sticky," "it ignores me," "unfair."

**§9.** (b) The key; for example `collected`. (c) Their common parent, usually the level. (d) The path would no longer be right, and the game would report an error on a null instance when the key is picked up.

**§10.** (a) For example: cars go → (button pressed) → cars slow → (3 s) → walk → (10 s) → cars go. (b) With no arrow, it's ignored. That's fine, or you might remember it for later. (c) $2^4 = 16$ combinations, so 12 are meaningless.

**§11.** (a) $(300, -400)/500 = (0.6, -0.8)$; above, because Y is negative. (b) $\sqrt 2 \approx 1.41$. (c) The dot product is $-3$, so the player is behind it.

**§12.** (a) $v = 400/0.8 = 500$ px/s and $g = 400/0.64 = 625$ px/s². (b) $250 \times 0.8 = 200$ pixels.

**§13.** (a) It must move at most 18 pixels per tick: $18 \times 60 = 1{,}080$ px/s. (b) Rigid; area; static; a character body whose mask leaves out the walls. (c) Everything stops at the wall, because 50- and 100-pixel steps now land in it. The bug hasn't gone. It's hiding.

**§14.** (a) $0.5^2 = 25\%$, gone in $0.5/1.8 = 0.28$ s. (b) $600 \times 0.7 = 420$ pixels. (c) At 2 the camera falls behind, and a fast climber can't see the next ledge. At 20 every hop jerks the view, which is worse for people prone to motion sickness.

**§15.** (d) Every ordinary landing now shakes the screen. For most people, that's about a minute.

**§16.** Open. Expect hesitation wherever you skipped the "introduce" beat.

**§17.** (a) 12 steps, down from 14, and that's the minimum for this start and goal. (b) After "hurt" and before "chase": chasing with an empty weapon is pointless, but survival comes first. (c) Like a random punishment: 0.1 seconds is shorter than human reaction time.

**§18.** (a) $2 \times 6 - 1 = 11$ draws. (b) $0.9^{20} \approx 12\%$.

**§19.** (a) Ease out for appearing, ease in for leaving. (c) Usually a couple of minutes: one `if`. That's the point.

**§20.** (a) About −12 dB. (b) No. A falling tone under a rising character feels wrong, although the rules are the same. (c) It starts to sound mechanical.

**§21.** (c) Nothing: `main.gd` reacts to pause only while playing or paused. Returning to the title would be a reasonable change.

**§22.** (a) For example:

```gdscript
if version < 3:
	data["volume"] = {"music": data.get("music", 0.6), "sfx": data.get("sfx", 0.8)}
	data.erase("music")
	data.erase("sfx")
	version = 3
```

You'd also change `VERSION`, `defaults()`, the range checks and the code that reads the volumes. (b) The "version 1 migrates" check in `saves_survive_anything`. (c) Don't overwrite it. Keep a copy, tell the player, and start with defaults. (Our loader doesn't do this yet, which is a fair criticism.)

**§23.** (c) Five per second, so it fails, unless the light is small or the brightness change is slight.

**§24.** Open. If everything was "kept," you've written a wish list.

**§25.** (a) 132 px/s, and 66. (b) 66 and 33. (c) For example: `check(is_equal_approx(tide.speed(tide.level - 600.0), tide.base_speed), "no hurry when close")`.

**§26.** (a) So the jump replaces that tick's gravity. The other way around, the launch would lose one tick of gravity (about 35 px/s), and the jump would peak near 143 pixels rather than 157. (b) At 200 you can hardly steer in the air; at 20,000 you turn on a dime and jumps lose their weight. (c) Floaty moon jumps, as in many early platformers.

**§27.** (a) $183 \times 0.65 \approx 119$ pixels. (b) The tests still pass, because every jump is still *possible*. They check for possible, not pleasant.

**§28.** (a) A thermostat, a toilet's fill valve, a phone's screen brightness. (b) $(300 + 1207)/80 \approx 18.8$ s; the tide starts 300 pixels below the floor. (c) At 1 second lamps hardly matter. At 6 the threat evaporates.

**§29.** (a) $500 - 1000 \times 0.2 = 300$ Hz: falling, so a loss, a fall or a power-down. (c) The "version 1 migrates" check. Your new setting simply takes its default.

**§30.** (b) Only the first: "a lamp holds it still" fails, and so does the check after it. The menus don't care, and the robot is fast enough to win without lamps. (c) Gull Tower fails again, this time with 3 of 5 lamps and 6 crab hits, because this robot aims for lamps and so takes a slightly different route.

**§31.** (b) The version number isn't shown anywhere. `ProjectSettings.get_setting("application/config/version")` gives it to you; add it to the title or credits page.

**§32.** (a) $22.2 - 16.7 = 5.6$ ms; $7.75 - 6.94 = 0.8$ ms. (b) $200 \times 199 = 39{,}800$; $400 \times 399 = 159{,}600$, about four times as many for twice the enemies.

**§33.** (a) It rebuilds the folder by importing everything, so there's no reason to store it. (b) No. The video is still in the history. Removing it means rewriting history, which needs care and agreement from everyone who has a copy.

**§34.** (a) 120 ms, a bit over 7 ticks. (b) For example, a code containing the seed and your time that a friend can try to beat. (c) Each computer would draw different random numbers, and a replay would draw new ones, so the simulations would drift apart.

**§35.** Open. Most people's first count is above ten.

**§36.** (b) Pay the fee by May 11 at the latest. Have the page public as "coming soon" by May 18, which means submitting it by about May 11. Submit the build in time for its review too. Because tax checks can take up to 30 days, start in April. Earlier is better for every item. (c) 200.

**§37.** (a) Best times, unlocked towers, options and key bindings, in one file on the player's own device. (b) Nicknames, scores and network addresses; now you need security, deletion on request, moderation of names, a privacy policy and a plan for children. (c) For example, a code to share by hand, as in §34, or scores under randomly chosen lamp names that are never linked to anyone.

**§38.** (a) 600 × \$10 × 0.7 = \$4,200, or \$10.50 an hour.

**§39.** (a) No. "Non-commercial" is vague enough that a donate button is a risk. Ask the author in writing, or choose CC0 or CC BY music.

**§40.** (a) Missing `delta`; check the movement line. (b) "Held" used in place of "just pressed," or a state that's re-entered every tick; print when the sound fires. (c) Capital letters: Linux treats `Player.PNG` and `player.png` as different files. (d) No interesting decisions, or no reason to return; watch where attention drops, starting from the core loop.
