# Super Mario Engine (EL2003 COAL Semester Project)

A 16-bit platform game in x86 assembly (NASM), VGA Mode 13h, running in DOSBox 0.74-3.

## Team
| Name | Roll number | Modules |
|---|---|---|
| Partner A | 25F-XXXX | 1, 2, 3, 4, 5, 6, 7, 8, 14 (engine, graphics, interrupts, screens) |
| Partner B | 25F-XXXX | 9, 10, 11, 12, 13, 15 (physics, collisions, enemies, blocks, score, win/lose) |

Instructor: ________   Section: ________   Group: ________

## Build and run (Windows)
1. Install NASM (add it to PATH), DOSBox 0.74-3 and Git.
2. Open a terminal in the project folder (avoid spaces in the folder path, for example `C:\COAL\project`).
3. `build.bat` assembles `src\mario.asm` into `MARIO.COM`.
4. `run.bat` starts DOSBox, mounts the folder as `C:` and runs `MARIO.COM`.
   Manual way: start DOSBox, then type `mount c C:\COAL\project`, `c:`, `MARIO.COM`.
5. The game needs a fast emulated CPU. `dosbox_mario.conf` sets `cycles=max`.
   If you start DOSBox another way, put `cycles=max` in the `[cpu]` section of your config
   (or press Ctrl+F12 several times while the game runs).
6. Test programs for single modules: `build.bat t1_skeleton`, `build.bat t2_video`,
   `build.bat t3_engine`, then `run.bat T3_ENGINE.COM` (and so on).

## Controls (Appendix A.3)
| Key | Action |
|---|---|
| Left / Right arrow | Walk |
| Left Shift (held) | Run |
| Space | Jump (hold for a higher jump) |
| P | Pause / resume |
| Up / Down, Enter | Title menu |
| Esc | Back to title (from the game), exit (from the title) |

Debug keys (only while playing): **F1** sets the clock to 5 seconds, **F2** sets coins to 99,
**F3** puts Mario near the flag pole.

## Memory choices
* The program is one `.COM` segment (code, data and stack, org 100h).
* The 64,000-byte frame buffer is in a second segment: at start `INT 21h AH=4Ah` shrinks the
  program block to 64 KB and `INT 21h AH=48h` allocates 0FA0h paragraphs. The segment is kept in
  `fb_seg`. If DOS refuses, the program prints a message and exits.
* Two copies of the level (60 x 12 bytes each): `map_original` (never changed) and
  `map_working` (changed by blocks and coins). `ResetMap` restores it with one `REP MOVSW`.
* The level is written as text in `map.asm` and converted to tile codes once at start.

## Timing
The PIT is reprogrammed to 30 Hz (divisor 39772). Our INT 08h handler counts ticks and chains to the
BIOS handler at its normal 18.2 Hz rate, so the DOS clock stays correct. The game loop waits for the
tick counter to change. The clock counts one second per 30 ticks. The PIT and both vectors are
restored at exit.

## Game states
TITLE (menu) -> PLAYING (new game) -> PAUSED (P) -> PLAYING. Mario dies -> DYING (animation) ->
LIFE LOST (about 2 s, then the level restarts) or GAME OVER (last life). Touching the flag pole ->
WIN (slide down) -> LEVEL COMPLETE (time x 50 bonus). Enter on LEVEL COMPLETE or GAME OVER returns
to TITLE. EXIT restores everything and returns to DOS. The states are selected with a jump table
(`state_table` in `screens.asm`).

## Files
| File | Content | Owner |
|---|---|---|
| `src/mario.asm` | main program, game loop, clean exit | A |
| `src/constants.inc`, `src/data.inc` | constants and variables | shared |
| `src/video.asm` | palette, PutPixel, FillRect | A |
| `src/text.asm` | text with the BIOS 8x8 font | A |
| `src/map.asm` | level data, GetTile, SetTile, DrawMap, DrawTile | A |
| `src/sprites.asm` | sprite art, DrawSprite | A |
| `src/framebuf.asm` | frame buffer, clear and copy | A |
| `src/camera.asm` | camera and scrolling | A |
| `src/keyboard.asm`, `src/timer.asm` | interrupt handlers | A |
| `src/screens.asm` | states, screens, HUD, frame order | A |
| `src/hero.asm` | physics, health, Mario drawing | B |
| `src/collide.asm` | solid test, rectangle overlap, flag detection | B |
| `src/enemies.asm` | Goomba, Koopa, shell, mushroom movement | B |
| `src/blocks.asm` | bricks, ? blocks, coins | B |
| `src/score.asm` | AddScore (ADD/ADC), coins, lives, clock | B |
| `src/sequences.asm` | death, win, NewGame, ResetLevel | B |

## Deviations from the manual
* Positions are a whole-pixel word plus an 8-bit fraction word (8.8 fixed point with a wider whole
  part), because a 960-pixel world does not fit into a 16-bit 8.8 number. Speeds are real 8.8 words.
* Text uses the glyph bitmaps of the BIOS 8x8 ROM font (read with INT 10h AX=1130h); every pixel is
  drawn by our own code.
* Super Mario (16 x 32) is drawn from two 16 x 16 halves; the run and jump poses share one lower half.
* Enemies fall at a fixed 2 pixels per frame; mushrooms and enemies use one shared record table.
* The flag pole is detected up to 3 pixels beyond the hit box, because the base block stops Mario
  just before the pole.
* A pit death skips the upward hop and uses a shorter animation.

## Bonus features
* Walking animation (Mario, Goomba), Koopa mirrored by direction, coin pop-up from "?" blocks.

## Known limitations
* No sound. Only one level. Enemies fall at a constant speed. (Add your own after testing.)

## Tools
NASM, DOSBox 0.74-3, Git, VS Code. Parts of the code were drafted with an AI assistant, as allowed
by the instructor, and then read, tested and changed by both team members.
