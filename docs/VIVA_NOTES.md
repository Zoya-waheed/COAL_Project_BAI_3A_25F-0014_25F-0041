# Viva notes: what to say about each module

Read the code next to these notes. Both partners must be able to explain every file.

## Calling convention (all files)
Arguments are pushed on the stack left to right. The procedure does `push bp / mov bp, sp`, saves
registers with `pusha`, reads arguments at `[bp+4]` (last) upward, and returns with `ret 2*N` so the
callee removes them. Functions return in AX. Every procedure preserves all other registers.

## Partner A
* **video.asm**: `SetPalette` writes 69 bytes to port 3C9h after setting index 0 on 3C8h.
  `FillRect` clips on four sides, offset = y*256 + y*64 + x, rows filled with `REP STOSB`.
* **text.asm**: the BIOS gives the address of the 8x8 font (INT 10h, AX=1130h). `LoadGlyph` copies 8
  bytes, `DrawChar` tests each bit with `TEST` and `SHL`. `DrawNumber` divides by 10 repeatedly,
  pushes the remainders, then pops them (last digit first on the stack = first digit drawn).
* **map.asm**: the level is text; `LoadLevel` converts it with a lookup table. `GetTile` = row*60 + col
  (row*64 - row*4 with shifts) read from `map_working`. `ResetMap` is one `REP MOVSW`.
  `DrawMap` starts at column camera_x/16 and shifts the picture by camera_x mod 16.
* **sprites.asm**: a sprite is 16 text rows; `.` is transparent; letters are turned into colours by
  `chr_color`. Mirroring reads each row backwards. Every pixel is bounds-checked (clipping).
* **framebuf.asm**: `INT 21h AH=4Ah` shrinks our block, `AH=48h` allocates 64,000 bytes.
  `ClearFrame` and `CopyFrame` use `REP STOSW` / `REP MOVSW`.
* **camera.asm**: the five rules of Section 5.3 in order: follow after screen x 160, clamp to 640,
  never decrease, left wall, right end.
* **keyboard.asm**: the handler reads port 60h, ignores E0h, bit 7 = release, keeps a 128-byte table,
  acknowledges the controller (port 61h) and sends EOI (`OUT 20h, 20h`), then `IRET`.
  The old vector is saved with AH=35h and restored with AH=25h.
* **timer.asm**: PIT channel 0 is set to 30 Hz. The handler counts ticks; every 1.65th tick it jumps
  to the old handler (91/150 = 18.2/30). `WaitTick` waits for the counter to change.
* **screens.asm**: `state_table` is a jump table indexed by `game_state`. `PlayFrame` follows the 10
  steps of Section 5.13 in order.

## Partner B
* **hero.asm**: speeds are 8.8. `AddFixed` adds the speed's fraction byte to the position's fraction
  and carries into the whole part. Gravity is added every frame and capped. Variable jump: when Space
  is released while rising faster than -2.0, the speed is set to -2.0. X is moved first, then Y.
* **collide.asm**: `IsSolid` = tile code 1..10. `RectOverlap` compares four edges. `HeroWallCheck`
  snaps Mario to the wall tile edge and zeroes his speed.
* **enemies.asm**: records of 10 bytes, walked with indexed addressing (`[bx+E_X]`). Stomp test: Mario
  moving down and his previous feet position above the enemy's upper half.
* **blocks.asm**: `HitBlock` looks at the tile under the head centre and changes the working map.
* **score.asm**: `AddScore` uses `ADD` then `ADC` on two words and clamps to 999,999 (000F423Fh).
  The stomp chain is a word table indexed by the chain counter.
* **sequences.asm**: `StartDeath`, `StateDying`, `StartWin`, `StateWin`, `ResetLevel`, `NewGame`.

## Likely questions
* Why 30 Hz? The physics constants of Appendix A.5 assume about 30 frames per second.
* Why a second segment? A .COM program has 64 KB for everything; the frame buffer alone is 64,000 bytes.
* Why store the feet position? Then changing from Small to Super keeps the feet fixed.
* What happens if you forget to restore INT 09h? DOSBox keeps calling a handler that no longer exists
  and the keyboard stops working.
