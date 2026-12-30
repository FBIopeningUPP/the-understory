# The Understory

A quiet-horror 2D side-scrolling platformer, made in Godot 4.
![The Understory main menu](screenshots/main_menu.png)
At the mouth of a cave there's a stone with every warden's name cut into it. You're the ninth, sent down to keep the lamps lit. Moss only grows where someone died. Your lamp grows it, your sword cuts it for oil, and a hidden cut counter decides whether your name stays on the stone.

## Features

- 40 rooms across 3 acts (The Green Stair, The Shelves, The Reading Room), plus 6 secret depth rooms in The Margins
- A carryable lamp with a flickering flame. Hold `S` to dim it and save fuel
- Moss grows tile by tile in 5 stages. Wet moss bounces light back, some of it is bouncy, some crumbles under you, and cuts stay cut
- 3 slime types (Pruner, Bloater, Spore) and 3 bosses (The Pruner, The Choir, The First Warden)
- Two endings, picked by the cut counter: under 40% or 40% and up
- Story box echoes change depending on how much moss you've cut
- Room editor on `F1` with pasteable seed codes, plus Readings Mode, Photo Mode (`F`), 3 save slots, a speedrun timer, key/controller remapping, and accessibility options

## Controls

| Key | Action |
| :--- | :--- |
| `A` / `D` or Arrows | Move |
| `Space` | Jump / Wall-jump |
| `J` | Attack (3-hit combo) |
| `K` | Block |
| `L` | Roll (i-frames) |
| `E` | Interact / Light lamp / Advance text |
| `S` (hold) | Lower and dim the lamp |
| `F` | Photo mode |
| `F1` | Room editor and seed generator |
| `Esc` | Pause, settings, and controls remap |

## Running the game

Open `main/project.godot` in Godot 4.7 and hit F5.

## Assets and credits

Every art, audio, and font pack here is free and made by people, not generated. Full attribution and licences are in [CREDITS.md](CREDITS.md).

## AI usage

Yep, I used some. It helped me fix bugs and broken Godot scenes, wire up the mossy cavern assets and parallax and the procedural room generator across the 46 rooms, and clean up code.
