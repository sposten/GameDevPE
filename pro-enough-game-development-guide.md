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

Classics are ideal practice precisely because the design is already solved: a brick breaker, a snake, a one-screen shooter. Clone one privately to learn, then change a rule to make it yours. (Game *rules* generally aren't protected by copyright, but names, art, music, code and characters are, so an exercise clone shouldn't be published wearing somebody else's branding.)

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

