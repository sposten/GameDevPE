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
- **Aiming at a console?** Any route involves being approved by the platform owner and signing a confidentiality agreement. Unity, Unreal and GameMaker offer console exports to approved developers. Godot can't ship that code in an open project, so its console ports come through third-party companies.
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

