# Super Mario Engine: Team Plan for 2 Members

Project: EL2003 COAL Semester Project (NASM, 16-bit Real Mode, DOSBox, VGA Mode 13h)
Team: **Partner A** and **Partner B** (replace with real names and roll numbers)

> The manual lists 15 modules in 5 phases and a 17-row live demo. This plan splits the modules into two balanced halves, fixes the interfaces between them on day 1, and ties every requirement of the manual to an owner and a test.

---

## 1. How the work is divided

The split follows one idea: **A builds the engine (screen, input, time, map, art, screens). B builds the game (physics, collisions, enemies, blocks, score, win/lose).** The two meet through a small set of shared procedures and variables that are agreed before coding starts.

Effort units are rough working days at a steady pace.

### Partner A: Engine, Graphics and Screens

| Module | Work | Effort |
|---|---|---|
| 1 | Program skeleton, build.bat, constants file, clean exit | 0.5 |
| 2 | Mode 13h, PutPixel, FillRect, colour test screen | 1 |
| 3 | Level map (60 x 12), DrawTile, DrawMap, GetTile, ResetMap | 2 |
| 4 | All sprites and artwork, DrawSprite (mirror, clip, blink) | 3 |
| 5 | Off-screen frame buffer, REP STOSW clear, REP MOVSW copy | 1 |
| 6 | Camera and scrolling | 1.5 |
| 7 | Keyboard interrupt handler and key-state table | 1.5 |
| 8 | Timer interrupt and tick counter | 1.5 |
| 14 | State machine, jump table, all screens, DrawHUD (font, hearts) | 3 |
| | **Total** | **about 15** |

### Partner B: Game Logic

| Module | Work | Effort |
|---|---|---|
| 9 | Player movement, 8.8 fixed point physics, jump, pose | 3 |
| 10 | Tile collision, rectangle overlap, stomp or hurt decision, pit, flag | 3.5 |
| 11 | Enemy table, Goomba, Koopa, shell states, activation, removal | 3.5 |
| 12 | Bricks, "?" blocks, coins, mushroom, Small to Super | 2 |
| 13 | AddScore (32-bit ADD/ADC), decimal conversion, lives, coins, HP, clamps | 2.5 |
| 15 | Death sequence, win sequence, ResetLevel, NewGame, clean exit path | 2 |
| | **Total** | **about 16.5** |

Note for balance: A has more modules, but most are shorter. A also owns the level design and artwork, which take real time. If B falls behind in the middle, A takes over Module 12 (it only touches the map and a mushroom record).

### Shared work (both people)

- Day 1 skeleton and the interface contract (Section 2).
- README and report skeleton.
- **Cross-testing:** A tests B's modules and B tests A's modules (Section 8). This is also the best viva preparation, because each member must be able to explain any line of the other's code.
- Screenshots, rules verification table, final integration, viva rehearsal.

---

## 2. Day 1 together: the interface contract

Do this before anyone writes module code. It prevents most integration pain.

### 2.1 File layout (one repo, many files, few merge conflicts)

Use `%include` so NASM still produces one `MARIO.COM`.

```
COAL_Project_.../
  README.md
  build.bat
  src/
    mario.asm        entry point, main loop, includes everything   (shared)
    constants.inc    all EQU values from Appendix A               (shared)
    data.inc         all variables, grouped by purpose            (shared, edit carefully)
    video.asm        Module 2                                     (A)
    map.asm          Module 3 + level data                        (A)
    sprites.asm      Module 4 + sprite bitmaps                    (A)
    framebuf.asm     Module 5                                     (A)
    camera.asm       Module 6                                     (A)
    keyboard.asm     Module 7                                     (A)
    timer.asm        Module 8                                     (A)
    screens.asm      Module 14 + DrawHUD                          (A)
    hero.asm         Module 9                                     (B)
    collide.asm      Module 10                                    (B)
    enemies.asm      Module 11                                    (B)
    blocks.asm       Module 12                                    (B)
    score.asm        Module 13                                    (B)
    sequences.asm    Module 15                                    (B)
  docs/              report, screenshots
  assets/            sprite drafts
```

### 2.2 Calling convention (identical for both)

- Parameters are pushed on the stack, left to right. The callee reads them as `[bp+4]`, `[bp+6]`, and so on, and cleans up with `ret 2*N`.
- Every procedure starts with `push bp / mov bp, sp` and saves every register it does not return (use `pusha` / `popa`, with `cpu 286` at the top).
- Return values go in `AX` (or `DX:AX` for 32-bit). `AX` is the only register a procedure may change, and only if it returns something.
- No hidden global inputs: if a procedure needs an input, it is a stack parameter.
- Every procedure gets the comment block: name, purpose, inputs, outputs, registers changed.

### 2.3 Naming

- Labels and procedures: `PascalCase` (for example `DrawSprite`, `GetTile`).
- Variables: `snake_case` (for example `camera_x`, `hero_vx`).
- Constants: `UPPER_CASE` (for example `TILE_SIZE`, `GRAVITY`).
- Local labels start with a dot (`.loop`, `.done`).
- Commit messages describe the work: "Added keyboard handler", "Fixed jump collision bug".

### 2.4 Who owns which variables

| Owner A | Owner B |
|---|---|
| `camera_x`, `game_state`, `tick_count`, `key_table` (128 bytes), `map_original`, `map_working`, frame buffer segment | `hero_x`, `hero_y`, `hero_vx`, `hero_vy`, `on_ground`, `form`, `hp`, `invuln_timer`, `stomp_chain`, enemy table, `score` (2 words), `coins`, `lives`, `time_left` |

The owner is the only one who writes a variable. The other person reads it. If you need a change, ask, or add a procedure on the owner's side.

### 2.5 Procedures that cross the boundary (agree names and parameters now)

| Procedure | Owner | Used by | Needed by |
|---|---|---|---|
| `GetTile(px, py)` returns tile code in AX | A | B (Modules 10, 11, 12) | end of day 3 |
| `SetTile(col, row, code)` | A | B (Module 12) | end of day 3 |
| `key_table` and `tick_count` | A | B | end of day 2 |
| `FillRect(x, y, w, h, colour)` | A | B (placeholder drawing) | end of day 2 |
| `DrawSprite(x, y, addr, flags)` | A | B | end of day 5 |
| `ResetMap` | A | B (`ResetLevel`) | end of day 5 |
| `AddScore(points_lo, points_hi)` | B | A (screens) and B | end of day 6 |
| `DrawHUD` | A | main loop | end of day 9 |
| hero, enemy and item draw loops | B calls `DrawSprite` | | |

### 2.6 Memory decision (write it in the README)

A .COM program owns one 64 KB segment, and the frame buffer needs 64,000 bytes, so it lives in a second segment:

1. At start, shrink the program block with `INT 21h, AH=4Ah` (BX = paragraphs to keep, for example 1000h).
2. Allocate the buffer with `INT 21h, AH=48h`, BX = 0FA0h paragraphs (64,000 / 16).
3. Store the returned segment in `fb_segment`. If allocation fails, restore everything and exit cleanly.

Level maps: `map_original` (never written after load) and `map_working`, each 60 x 12 = 720 bytes.

### 2.7 Timing decision

The default timer runs at about 18.2 Hz, but the physics constants assume about 30 fps. Pick one now:

- **Option 1 (recommended):** hook INT 08h, reprogram the PIT to about 30 Hz (divisor 39772 = 9B5Ch, ports 43h and 40h), count ticks, and chain to the original handler at the old rate so DOS time does not drift. On exit restore the divisor to 0 (65536) and the old vector.
- **Option 2:** keep 18.2 Hz and scale every Appendix A.5 constant by 30 / 18.2.

Whichever you choose, put it in the README and keep the checks of Section 5.2 passing (3-tile pipe, 3-tile pit, four stairs).

---

## 3. Calendar and workflow by blocks

The deadline moved to next week, so the plan is spread over **Sun 29 Nov to Sun 6 Dec**. I assumed the last day is the final submission day and kept it as a buffer. If your exact deadline is later, give the extra days to testing and bonus features. If it is earlier, apply the cut line below.

| Date | Block | Partner A | Partner B | End-of-day target |
|---|---|---|---|---|
| Sun 29 Nov | 0 (together) | Repo, build.bat, skeleton (M1), constants, contract, memory and timing decisions | Same, plus physics constants and variable list; start M9 | Hello-world `MARIO.COM` runs and exits to DOS |
| Mon 30 Nov | 1 | M2 video, M5 frame buffer, M7 keyboard | M9 physics logic (step through in the debugger) | **Checkpoint 1:** a rectangle moves with arrow keys, no flicker |
| Tue 1 Dec | 2 | M8 timer, then M3 map with `GetTile` and `SetTile` handed to B | Finish M9 with A's key table, start M10 | Timer ticks steadily; `GetTile` merged |
| Wed 2 Dec | 2 | M4 sprites and `DrawSprite`, M6 camera | Finish M10 (landing, walls, head hits, pit, flag, stomp test) | **Checkpoint 2:** rectangle Mario walks and jumps on the real map |
| Thu 3 Dec | 3 | Finish sprite art, start M14 states | M11 Goomba and Koopa, start M12 | **Checkpoint 3:** scrolling level, sprite Mario, Goomba walking |
| Fri 4 Dec | 4 | M14 screens, `DrawHUD`, font and hearts | Finish M12, M13 score and lives | **Checkpoint 4:** coins, blocks, mushroom, score and HUD update |
| Sat 5 Dec | 5 and 6 | Wire the Section 5.13 frame order; cross-test B's rows; screenshots | M15 death, win, `ResetLevel`, `NewGame`; cross-test A's rows | **Checkpoint 5:** full loop from title to Game Over; all 17 demo rows run |
| Sun 6 Dec | 7 (buffer) | README, report sections, fix bugs | Rules verification table, report sections, fix bugs | Everything uploaded; viva rehearsal done |

Keep the report and README alive during the week: after each merged module, write its paragraph straight away (5 to 10 minutes), so Sunday is only polishing and uploading.

**Cut line.** If Checkpoint 2 is not reached by Wed 2 Dec evening, or Checkpoint 4 by Fri 4 Dec evening, switch to the priority order in Section 11: finish Goomba before Koopa, keep sprites simple, and drop every bonus feature.

**Daily rhythm.** 10-minute sync each day (done, blocked, what the partner needs next). Pull before starting, push before stopping, and merge to `main` only when the module's test passes.

Rules for the blocks:

- Never start a block until the previous checkpoint is merged and running.
- Use **placeholders** early: B draws Mario as a coloured `FillRect` until A's sprites arrive.
- Do a short sync every day (10 minutes): what is done, what is blocked, what is the next procedure the other person needs.

---

## 4. Git workflow

- One repo, created by one partner, who adds the other as a collaborator. Each person commits from their own account (no shared accounts).
- Branches: `main` (always assembles and runs), `feature/<module>` (for example `feature/keyboard`, `feature/enemies`).
- Merge to `main` only when the module's **Done when** test passes and the code assembles without warnings. Do a quick pull request review: the other person reads the code and runs it.
- At least 4 to 5 meaningful commits per person, and in practice many more. Commit after each working procedure, not once per week.
- Always `git pull` before starting work and before pushing.
- Keep `MARIO.COM` in the repo, rebuilt at each checkpoint.
- Folder and file names stay meaningful. The repo must open without a login.
- Name format (from the manual): `COAL_Project_BCS_A_25F-XXXX_25F-XXXX` (use your real section and roll numbers; the report uses the same name).

---

## 5. Module checklist with "Done when" tests

Tick each when merged to `main`.

### Partner A

- [ ] **M1** Assembles with no warnings, runs, returns to DOS.
- [ ] **M2** Test screen shows every game colour and rectangles with no stray pixels; offset uses shifts (`y*256 + y*64`).
- [ ] **M3** Any 20-column window of the level draws; `ResetMap` restores a changed map with `REP MOVSB`.
- [ ] **M4** Every sprite shows correctly, mirrored, and partly off-screen on all four sides; index 0 is transparent; blink mode works.
- [ ] **M5** A sprite moves with no flicker; clear with `REP STOSW`, copy with `REP MOVSW` once per tick.
- [ ] **M6** Every row of the Section 5.3 table and the worked example match (32, 100, 160, 200 to 40, 500 to 340, back to 400 with camera 340, 340 stops, 800 to 640, 900 to 260, 944 to 304).
- [ ] **M7** Right + Shift + Space all show as held; E0h ignored; vector restored on every exit path; DOS keyboard works afterwards.
- [ ] **M8** HUD time falls by one every real second, independent of PC speed; vector (and PIT rate) restored.
- [ ] **M14** Every arrow of the state table works, including Esc and P; all 7 screens plus Pause are tidy.

### Partner B

- [ ] **M9** Mario accelerates, slides to a stop, runs with Shift, jumps higher when Space is held, cannot jump in mid-air.
- [ ] **M10** At maximum fall speed Mario never passes through the floor; stands on pipes; walks under blocks; stomp and hurt decision correct.
- [ ] **M11** Goomba and Koopa behave as in the tables; shell kills Goomba for +500; 8-frame kick grace; max 8 active enemies.
- [ ] **M12** Every block type reacts as in the table; working map changes and the original stays intact.
- [ ] **M13** HUD matches every event in Section 5.4; score uses `ADD/ADC` and clamps at 999,999; coins at 100 give +1 life (max 99).
- [ ] **M15** A win, a loss and a quit in a row all work; DOS keyboard works afterwards.

---

## 6. Rules coverage matrix (Section 5 of the manual)

| Rule | Where | Owner | Test |
|---|---|---|---|
| Start: 3 lives, Small, 300 s | 5.1, 5.8 | B (NewGame) | New game values on HUD |
| Hero forms, HP never above 2, feet fixed on form change | 5.1 | B (M9, M12) | Mushroom while Small and while Super |
| Walk, run, friction, jump, variable jump, gravity, air control | 5.2 | B (M9) | Demo 2; 3-tile pipe, 3-tile pit, four stairs |
| Camera rules, left wall, level end | 5.3 | A (M6) | Demo 3 and worked example |
| Scoring table, stomp chain, flag zones, 100 coins, clamp | 5.4 | B (M13, M10) | Demo 4, 7, 13, 14 |
| Goomba, Koopa, shell, activation, removal | 5.5 | B (M11) | Demo 7, 12 |
| Collision order and outcomes | 5.6 | B (M10) | Demo 7, 8, 9, 12 |
| Health loss and 2 s invulnerability | 5.7 | B (M9, M10) | Demo 8, 9 |
| Death, lives, what is kept and reset | 5.8 | B (M15), A (screens) | Demo 9, 10, 16 |
| Blocks, coins, mushroom | 5.9 | B (M12) | Demo 4, 5, 6 |
| Time and clock-zero death | 5.10 | A (ticks), B (clock) | Demo 11 |
| Win sequence and time bonus | 5.11 | B (M15), A (screen) | Demo 14 |
| Game states and screens | 5.12 | A (M14) | Demo 1, 15, 16 |
| Frame order | 5.13 | A (integration) | Code review against the 10 steps |
| HUD fields | 5.14 | A (draw), B (values) | Gameplay screenshot |
| Level design minimums | 5.15 | A | Count pits, pipes, blocks, bricks, coins, enemies, stairs, flag (7 tiles tall) |

---

## 7. Live demo tests (Section 7.7), who fixes, who verifies

The person who built the module fixes bugs. The other person runs the test and takes the screenshot.

| # | Test | Fixer | Verifier |
|---|---|---|---|
| 1 | Title menu, Up/Down/Enter | A | B |
| 2 | Walk, run, jump, tap and hold | B | A |
| 3 | Scrolling both ways, edges | A | B |
| 4 | Map coin and coin block | B | A |
| 5 | Mushroom block, Super, two hearts | B | A |
| 6 | Brick as Small then Super | B | A |
| 7 | Goomba stomp and chain | B | A |
| 8 | Hurt as Super, 2 s blink | B | A |
| 9 | Hit as Small, death, life lost, reset | B and A | A |
| 10 | Pit death (also as Super) | B | A |
| 11 | Clock reaches 0 (debug key) | B | A |
| 12 | Koopa, shell kick, shell kill, shell hurts | B | A |
| 13 | 100 coins (debug key) | B | A |
| 14 | Flag high and low, Level Complete bonus | B and A | A |
| 15 | Pause, resume, Esc | A | B |
| 16 | Lose all lives, Game Over, new game | B and A | B |
| 17 | Exit, DOS keyboard works | A and B | A |

Suggested debug keys (they must be listed in the README): F1 (3Bh) set time to 5, F2 (3Ch) add 99 coins, F3 (3Dh) put Mario near the flag.

---

## 8. Deliverables and who writes what

| Deliverable | A | B |
|---|---|---|
| README | Team, controls, build and run steps, memory choice, state descriptions | Deviations, bonus list, known limitations, debug keys |
| Report sections 4 and 5 | Introduction; Implementation for M1 to M8, M14 | Implementation for M9 to M13, M15 |
| Report section 6 | Rows for camera, states, HUD layout, level design | Rows for all other Section 5 rules (rules verification table: how tested, pass/fail, figure number) |
| Report sections 2, 8, 9, 10 | Own paragraph each (contribution 7 to 10 lines, learning 3 to 5 lines, not identical), limitations split | Same |
| Report 11 and 12 | Own source files and references | Own source files and references |
| Screenshots (7.6) | Title, scrolling x2, Pause, Game Over, Level Complete, clean exit, GitHub pages | Small/Super, coin, "?" block, mushroom, brick, stomp, shell, hurt, deaths, Life-lost, flag high and low |

Report format reminders: Times New Roman 12 pt black justified; Heading 1 / 2 / 3 at 16 / 14 / 12 pt bold using real Word heading styles; automatic table of contents; header `Group #_CS_3A`; footer page numbers; captions below figures; source code in Courier New 9 to 10 pt (not screenshots); screenshots cropped to the DOSBox window; title page table from the manual. Upload on GCR before the deadline.

Write the report **as you go**, one short section per merged module, instead of leaving it to the last two days.

---

## 9. Mandatory restrictions checklist (checked in review)

- [ ] No C libraries, no DOS graphics extensions, no ready-made game sources; original artwork only.
- [ ] No fixed delay loops; game speed comes from the timer interrupt.
- [ ] Every procedure preserves every register it does not return.
- [ ] Procedure inputs go through the stack, not hidden globals.
- [ ] Keyboard and timer vectors restored on **every** exit path (normal exit, Esc, allocation failure).
- [ ] 8.8 fixed point used for position and velocity; only the whole-pixel part is used for camera and drawing.
- [ ] 32-bit score with `ADD/ADC`; decimal digits by repeated division with remainders pushed and popped.
- [ ] `REP STOS/MOVS` used for frame buffer clear, copy and map reset.
- [ ] State machine uses a state variable and a jump table.
- [ ] Every procedure has a comment block and every logic block has a comment.
- [ ] Any deviation from the manual is listed in the README with a short reason.

---

## 10. Risks and how to avoid them

| Risk | Prevention |
|---|---|
| DOSBox hangs on exit | Restore keyboard, timer and PIT in one `RestoreAll` procedure called from every exit path; test exit early (Block 1) and after every block |
| Flicker | Draw only into the frame buffer; one `REP MOVSW` per tick |
| Mario falls through floors at high speed | Move one axis at a time; never more than one tile per frame; clamp fall speed |
| 64 KB segment runs out | Keep sprites compact; check `MARIO.COM` size at each checkpoint |
| Blocks stay empty after death | `ResetLevel` always calls `ResetMap` and resets the enemy table (listed as a common mistake) |
| Merge conflicts | Separate files per module; only touch `data.inc` and `constants.inc` with a quick message to the partner |
| One person understands only their half | Cross-test and cross-review; rehearse the viva by asking each other for line-by-line explanations |
| Time pressure | Follow the priority order below |

---

## 11. Priority order if time runs short

Build in this order so there is always a demo-able game:

1. M1, M2, M5, M7, M8 (screen, buffer, keys, timer).
2. M3, M9, M10 (map, movement, tile collision) with placeholder rectangles.
3. M4, M6 (sprites, camera).
4. M13 and the HUD (score, lives, time).
5. M12 (blocks, coins, mushroom).
6. M11 (Goomba first, then Koopa and shell).
7. M14 and M15 (states, death, win, restart, exit).
8. Report, README, screenshots, viva rehearsal.
9. Bonus features (listed in README), only if everything above is solid.

---

## 12. Final submission checklist

- [ ] Report named exactly as required and uploaded on GCR before the deadline.
- [ ] Repo opens without a login; has source, `MARIO.COM`, README.
- [ ] Each member has at least 4 to 5 meaningful commits from their own account.
- [ ] The game assembles with no errors and runs from a clean DOSBox session.
- [ ] All 17 demo rows pass; every screenshot in Section 7.6 is captured and captioned.
- [ ] Both members present for the viva, each able to explain any part of the code.
