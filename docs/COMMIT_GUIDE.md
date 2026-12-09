# Setup and commit guide (Wed 2 Dec to Sun 6 Dec)

The code is written, but the repository history must show **when you really did each step**.
So: do the step, run the check, then commit. Do not use `--date`, do not backdate, do not commit files
you have not built or read. One real commit per step, each person from his or her own account.

## 0. One-time setup (Windows, both partners)
1. Install NASM (nasm.us, add it to PATH), DOSBox 0.74-3, Git for Windows, VS Code with an
   assembly extension (for example "x86 and x86_64 Assembly").
2. Check in a new terminal: `nasm -v`, `git --version`.
3. Tell Git who you are (your own name and the e-mail of your own GitHub account):
   ```
   git config --global user.name "Your Name"
   git config --global user.email "you@example.com"
   ```
4. Folder without spaces, for example `C:\COAL`.

## 1. Partner A creates the repository
```
cd C:\COAL
mkdir COAL_Project_BCS_A_25F-XXXX_25F-XXXX
cd COAL_Project_BCS_A_25F-XXXX_25F-XXXX
git init
git branch -M main
```
Create an empty **public** repository with the same name on GitHub (no README), add Partner B under
Settings > Collaborators, then:
```
git remote add origin https://github.com/PARTNER_A_USER/COAL_Project_BCS_A_25F-XXXX_25F-XXXX.git
```
Partner B, in `C:\COAL`:
```
git clone https://github.com/PARTNER_A_USER/COAL_Project_BCS_A_25F-XXXX_25F-XXXX.git
```
Folder layout: `src\` (game code), `tests\` (module test programs), `docs\`, `assets\`.
Copy the files from the zip into the same layout. Open the folder in VS Code (`code .`).

## 2. Daily routine
```
git pull --rebase          (before you start)
... copy / read / build / test the files of the step ...
git add <the files of the step>
git commit -m "<message of the step>"
git push                   (first push: git push -u origin main)
```
Each step touches different files, so there are no merge conflicts. Always build before committing.

## 3. The steps

### Wednesday 2 December
| # | Who | Files | Check before commit | Commit message |
|---|---|---|---|---|
| 1 | A | `build.bat`, `run.bat`, `dosbox_mario.conf`, `.gitignore`, `README.md`, `tests/t1_skeleton.asm` | `build.bat t1_skeleton` then `run.bat T1_SKELETON.COM`: black graphics screen, any key returns to DOS | `Added project skeleton, build scripts and DOSBox config` |
| 2 | A | `src/constants.inc`, `src/video.asm`, `tests/t2_video.asm` | `build.bat t2_video`, `run.bat T2_VIDEO.COM`: 23 coloured bars, two clipped white and yellow blocks | `Added video mode, palette, PutPixel and FillRect` |
| 3 | B | `src/data.inc`, `src/score.asm` | read the files; they are built together with the rest on Friday | `Added game variables and scoring procedures` |
| 4 | B | `src/collide.asm` | same | `Added tile solidity test, rectangle overlap and flag detection` |

### Thursday 3 December
| # | Who | Files | Check | Commit message |
|---|---|---|---|---|
| 5 | A | `src/text.asm`, `src/framebuf.asm` | (tested with step 8) | `Added BIOS-font text output and off-screen frame buffer` |
| 6 | A | `src/keyboard.asm`, `src/timer.asm` | (tested with step 8) | `Added keyboard and timer interrupt handlers` |
| 7 | A | `src/map.asm` | (tested with step 8) | `Added level map, tile lookup and tile drawing` |
| 8 | A | `src/sprites.asm`, `src/camera.asm`, `tests/t3_engine.asm` | needs B's `data.inc`: `git pull` first. `build.bat t3_engine`, `run.bat T3_ENGINE.COM`: arrows move Mario, the level scrolls only to the right, Left stops at the screen edge, Esc exits and the DOS keyboard still works | `Added sprites, camera and engine demo` |
| 9 | B | `src/hero.asm` | read it; tested on Friday | `Added player physics, jumping and health changes` |
| 10 | B | `src/enemies.asm` | same | `Added enemy table, Goomba, Koopa and shell behaviour` |
| 11 | B | `src/blocks.asm` | same | `Added bricks, question blocks, coins and mushroom` |

### Friday 4 December
| # | Who | Files | Check | Commit message |
|---|---|---|---|---|
| 12 | A | `src/screens.asm` | (built in step 14) | `Added game states, screens, HUD and frame order` |
| 13 | B | `src/sequences.asm` | (built in step 14) | `Added death, win and restart sequences` |
| 14 | A | `src/mario.asm`, `MARIO.COM` | `git pull`, `build.bat` must say BUILD OK, `run.bat`: title, Enter, play | `Added main program with game loop and clean exit` |

### Saturday 5 December: test and fix (the commits here must be real)
Both play the game and go through the 17 rows of Section 7.7 of the manual (A checks B's rows and
B checks A's rows; debug keys F1, F2, F3). Examples of real commits you will want:
* A: put your real group number and names into `s_team` in `src/screens.asm`
  (`Added team names to title screen`).
* B: change something you want different, for example the level in `src/map.asm` or the speeds in
  `src/constants.inc`, rebuild and test (`Tuned jump and run speed`).
* Anything you fix after finding a bug (`Fixed ...`), README edits, screenshots in `docs/`.
* Rebuild `MARIO.COM` and commit it after every change that is meant to stay.

### Sunday 6 December: documents
Report (Word) on GCR, README completed (names, roll numbers, deviations, limitations),
screenshots of Section 7.6, screenshot of the GitHub commit history of both of you, viva rehearsal
with `docs/VIVA_NOTES.md`.

## 4. If the build fails
* `nasm: command not found`: NASM is not on PATH, open a new terminal after installing.
* `BUILD FAILED`: read the first error line, it names the file and line. Mistyped copy of a file is the
  usual reason.
* Black window or very slow game: DOSBox is not running with `cycles=max` (use `run.bat`).
* Keyboard dead after a crash: close DOSBox and start it again.
