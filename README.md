# The Understory

A quiet-horror 2D side-scrolling platformer made in Godot 4.

![The Understory main menu](screenshots/main_menu.png)

At the mouth of a cave there is a stone with the village's names cut into it. You are the ninth warden sent down to keep the lamps lit. Moss only grows where someone died—your lamp grows it, your sword cuts it for oil, and a hidden cut counter decides whether your name stays on the stone.

## Features
- 40 rooms across 3 acts (*The Green Stair*, *The Shelves*, *The Reading Room*) + 6 secret depth rooms (*The Margins*)
- Carryable lamp with live flame flicker, dimming (`S`), and fuel economy
- 5-stage per-tile moss growth with wet-moss light bouncing, bouncy/crumbling climbing, and permanent cutting
- 3 slime variants (Pruner, Bloater, Spore) & 3 bosses (*The Pruner*, *The Choir*, *The First Warden*)
- Two endings driven by a hidden cut counter (`< 40%` vs `>= 40%` cut)
- Story box echoes that react to how much moss you've cut
- In-game room editor (`F1`) with pasteable seed codes, Readings Mode, Photo Mode (`F`), 3 save slots, speedrun timer, key/controller remapping, and accessibility options

## Controls
| Key | Action |
| :--- | :--- |
| `A` / `D` or Arrows | Move |
| `Space` | Jump / Wall-jump |
| `J` | Attack (3-hit combo) |
| `K` | Block |
| `L` | Roll (i-frames) |
| `E` | Interact / Light lamp / Advance text |
| `S` (hold) | Lower & dim lamp |
| `F` | Photo mode |
| `F1` | Room editor & seed generator |
| `Esc` | Pause, settings & controls remap |

## Running the Game
Open `main/project.godot` in Godot 4.7 and press `F5`.

## Assets & Credits
All art, audio, and font packs are free, human-made assets with no generative AI. See [CREDITS.md](CREDITS.md) for full attribution and licences.

## AI usage
yep, i used some. it helped me fix bugs and broken godot scenes, wire up the mossy cavern assets/parallax and procedural room generator across the 46 rooms, and clean up code.
