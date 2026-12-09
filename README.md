# Super Mario Engine
**EL2003 – Computer Organization and Assembly Language Semester Project**

A 16-bit platform game written in x86 Assembly using NASM. The game runs in DOSBox and uses VGA Mode 13h graphics.

## 1. Team Members

| Name | Roll Number | Partner | Modules |
|---|---|---|---|
| Zoya Waheed | 25F0014 | Partner B | 9, 10, 11, 12, 13, 15 |
| Aneeqa Eman | 25F0041 | Partner A | 1, 2, 3, 4, 5, 6, 7, 8, 14 |

**Instructor:** Hassan Sami  
**Section:** 3A

## 2. Project Features

- Mario can move left and right, run and jump.
- The game includes Small Mario and Super Mario.
- Goombas and Koopa Troopas have their own behaviours.
- Mario can collect coins and mushrooms and interact with blocks.
- The game includes scoring, lives, health and a countdown timer.
- The level has pits, pipes, bricks, question blocks, coins, stairs and a flag pole.
- The camera scrolls as Mario moves through the level.
- The game includes title, playing, paused, dying, life-lost, level-complete and game-over states.

## 3. Build and Run Instructions

### Requirements
- NASM
- DOSBox 0.74-3 or later
- Windows

### Build
1. Open the project folder in VS Code.
2. Open the terminal in the project folder.
3. Run:

   `build.bat`

4. The terminal should display `BUILD OK`.
5. The program creates `MARIO.COM`.

### Run
Run:

`run.bat`

The project folder is mounted in DOSBox and the game starts.

You can also run the game manually in DOSBox:

```text
mount c C:\path\to\project
c:
MARIO.COM
```

The DOSBox configuration uses `cycles=max` for smoother gameplay.

### Test Programs

The individual test programs can be built using:

```text
build.bat t1_skeleton
build.bat t2_video
build.bat t3_engine
```

For example, to run the engine test:

`run.bat T3_ENGINE.COM`

## 4. Controls

| Key | Action |
|---|---|
| Left Arrow | Move left |
| Right Arrow | Move right |
| Left Shift | Run |
| Space | Jump; holding it gives a higher jump |
| P | Pause or resume |
| Up / Down | Move through the title menu |
| Enter | Select menu option or continue from end screens |
| Esc | Return to title or exit from title |

### Debug Keys

These keys work only while playing:

- **F1:** Sets the remaining time to 5 seconds.
- **F2:** Sets the coin count to 99.
- **F3:** Moves Mario near the flag pole.

## 5. Memory Management

The game is a `.COM` program using one 64 KB segment for its code, data and stack. The program starts at offset `100h`.

The 64,000-byte frame buffer is stored in a separate memory segment. The program first uses DOS interrupt `INT 21h`, function `4Ah`, to resize its memory block to 64 KB. It then uses function `48h` to allocate `0FA0h` paragraphs (64,000 bytes). The allocated segment is stored in `fb_seg`.

The level uses two 60 × 12 byte maps:

- `map_original`: stores the original level and is not changed.
- `map_working`: stores the current level after coins and blocks have been changed.

When a new life starts, `ResetMap` restores the working map using `REP MOVSW`.

## 6. Game States

The game uses a state machine and a jump table in `screens.asm`.

- **TITLE:** Shows the game title, Start Game and Exit options.
- **PLAYING:** Handles movement, enemies, collisions, scoring and the clock.
- **PAUSED:** Freezes the game until the player resumes or returns to the title.
- **DYING:** Plays Mario's death animation.
- **LIFE LOST:** Shows the remaining lives before restarting the level.
- **WIN:** Handles Mario's movement down the flag pole.
- **LEVEL COMPLETE:** Shows the score, remaining time and time bonus.
- **GAME OVER:** Shows the final score after the last life is lost.
- **EXIT:** Restores the keyboard and timer handlers, returns to text mode and exits to DOS.

## 7. Timing

The Programmable Interval Timer is configured to approximately 30 Hz using divisor 39772. The timer interrupt counts the game ticks and chains to the original BIOS timer at its normal rate.

The game loop waits for timer ticks instead of using fixed delay loops. The game clock decreases by one second for every 30 game ticks.

The original timer and keyboard interrupt vectors are restored when the game exits normally.

## 8. File Responsibilities

| File | Purpose | Owner |
|---|---|---|
| `src/mario.asm` | Main program, game loop and clean exit | A |
| `src/constants.inc` | Game constants and settings | A |
| `src/data.inc` | Game variables and data | Shared |
| `src/video.asm` | VGA palette and drawing operations | A |
| `src/text.asm` | Text drawing | A |
| `src/map.asm` | Level map, tile lookup and tile drawing | A |
| `src/sprites.asm` | Sprite artwork and drawing | A |
| `src/framebuf.asm` | Frame buffer allocation and copying | A |
| `src/camera.asm` | Camera movement and scrolling | A |
| `src/keyboard.asm` | Keyboard interrupt handler | A |
| `src/timer.asm` | Timer interrupt handler | A |
| `src/screens.asm` | Game states, screens and HUD | A |
| `src/hero.asm` | Mario's movement, physics and health | B |
| `src/collide.asm` | Tile and rectangle collision detection | B |
| `src/enemies.asm` | Goomba, Koopa and mushroom behaviour | B |
| `src/blocks.asm` | Bricks, question blocks, coins and mushrooms | B |
| `src/score.asm` | Score, coins, lives and clock | B |
| `src/sequences.asm` | Death, winning and restart sequences | B |

## 9. Deviations from the Manual

The following implementation choices differ from the manual or use a simplified approach:

1. **Position representation:** Position is stored as a whole-pixel word plus a fractional part. This allows the game to represent positions across the 960-pixel level. Velocities still use 8.8 fixed point.
2. **Text rendering:** The game reads the BIOS 8 × 8 ROM font and draws the characters using its own drawing code.
3. **Super Mario sprite:** The 16 × 32 sprite is drawn using two 16 × 16 halves. Some lower-body poses are shared.
4. **Enemy falling:** Enemies fall at a fixed 2 pixels per frame instead of using Mario's gravity calculation.
5. **Flag detection:** Flag detection extends up to 3 pixels beyond Mario's hitbox to make contact with the pole easier.
6. **Pit death:** When Mario falls into a pit, the upward hop is skipped and a shorter falling animation is used.

The camera threshold and enemy removal distance should be checked against the manual and corrected if necessary before the final build.

## 10. Bonus Features

- **Walking animation:** Mario has different standing, running and jumping poses. Goomba also has a walking animation.

The coin animation coming out of a question block is part of the required block behaviour, so it is not counted as an additional bonus feature.

## 11. Known Limitations

- The game currently contains one level.
- No sound effects are implemented.
- No saved high-score feature is implemented.
- No Fire flower or fireball system is implemented.
- Floating score pop-ups and the low-time hurry blink are not implemented.
- Enemy falling uses a fixed speed.

## 12. Tools Used

- NASM
- DOSBox 0.74-3
- Visual Studio Code
- Git and GitHub