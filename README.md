# The Understory

A quiet horror 2D platformer I made in Godot 4.

![The Understory main menu](screenshots/main_menu.png)

There's a stone at the mouth of a cave with every warden's name on it. You're the ninth, sent down to keep the lamps lit.

The catch: moss only grows where someone has died. Your lamp makes it grow, and your sword cuts it for oil. The game quietly counts your cuts, and that decides if your name stays on the stone.

## What's in it

- 40 rooms in 3 acts (The Green Stair, The Shelves, The Reading Room), plus 6 secret rooms in The Margins
- A lamp you carry around. Hold `S` to dim it and save fuel
- Moss that grows tile by tile in 5 stages. Wet moss bounces light, some moss bounces *you*, some breaks under your feet, and cuts stay cut
- 3 slimes (Pruner, Bloater, Spore) and 3 bosses (The Pruner, The Choir, The First Warden)
- 2 endings: one if you cut under 40%, one if you cut 40% or more
- Story boxes that change based on how much you've cut
- A room editor on `F1` with seed codes you can paste
- Also Readings Mode, Photo Mode, 3 save slots, a speedrun timer, key and controller remapping, and accessibility options

## Controls

| Key | Does |
| :--- | :--- |
| `A` / `D` or Arrows | Move |
| `Space` | Jump / wall jump |
| `J` | Attack (3-hit combo) |
| `K` | Block |
| `L` | Roll (you can't be hit mid-roll) |
| `E` | Interact / light lamp / next text |
| `S` (hold) | Lower and dim the lamp |
| `F` | Photo mode |
| `F1` | Room editor and seed generator |
| `Esc` | Pause, settings, remap controls |

## How to run it

Open `main/project.godot` in Godot 4.7 and press F5.

## Credits

All the art, audio and fonts are free packs made by real people, not AI. Full credits and licences are in [CREDITS.md](CREDITS.md).

## Did I use AI?

Yep, some. It helped me fix bugs and broken Godot scenes, set up the mossy cave assets, parallax and the procedural room generator for the 46 rooms, and clean up code.
