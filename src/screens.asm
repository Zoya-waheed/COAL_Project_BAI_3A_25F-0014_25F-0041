; Module 14: state machine, screens, HUD and frame order

; Selects a screen handler based on current game state
state_table:
    dw StateTitle, StatePlaying, StatePaused, StateDying
    dw StateLifeLost, StateWin, StateComplete, StateGameOver

; Draws complete game scene into frame buffer
; Handles map, items, enemies, Mario and HUD
DrawWorld:
    pusha
    call ClearFrame
    call DrawMap
    call DrawPop
    call DrawEnemies
    call DrawHero
    call DrawHUD
    popa
    ret

; Displays score, coins, world, time, lives and health
; Draws all HUD information in top 16 pixels
DrawHUD:
    pusha

    push word 8
    push word 0
    push word s_score
    push word C_YELLOW
    call DrawText

    push word 8
    push word 8
    push word [score_lo]
    push word [score_hi]
    push word 6
    push word C_WHITE
    call DrawNumber

    push word 72
    push word 0
    push word s_coins
    push word C_YELLOW
    call DrawText

    push word 72
    push word 8
    push word s_x
    push word C_WHITE
    call DrawText

    push word 80
    push word 8
    push word [coins]
    push word 0
    push word 2
    push word C_WHITE
    call DrawNumber

    push word 120
    push word 0
    push word s_world
    push word C_YELLOW
    call DrawText

    push word 120
    push word 8
    push word s_w11
    push word C_WHITE
    call DrawText

    push word 176
    push word 0
    push word s_time
    push word C_YELLOW
    call DrawText

    push word 176
    push word 8
    push word [time_left]
    push word 0
    push word 3
    push word C_WHITE
    call DrawNumber

    push word 224
    push word 0
    push word s_lives
    push word C_YELLOW
    call DrawText

    push word 224
    push word 8
    push word s_x
    push word C_WHITE
    call DrawText

    push word 232
    push word 8
    push word [lives]
    push word 0
    push word 2
    push word C_WHITE
    call DrawNumber

    push word 272
    push word 0
    push word s_health
    push word C_YELLOW
    call DrawText

    push word 272
    push word 8
    push word 3
    push word C_RED
    call DrawChar

    mov ax, C_GREY
    cmp word [hero_hp], 2
    jne DrawHUD_SecondHeart
    mov ax, C_RED

DrawHUD_SecondHeart:
    push word 288
    push word 8
    push word 3
    push ax
    call DrawChar
    popa
    ret

; Runs one complete frame while game is in playing state
; Handles input, movement, collisions, timers and drawing
PlayFrame:
    pusha

    push word SC_F1
    call ConsumeKey
    cmp ax, 0
    je PlayFrame_NoF1
    mov word [time_left], 5

PlayFrame_NoF1:
    push word SC_F2
    call ConsumeKey
    cmp ax, 0
    je PlayFrame_NoF2
    mov word [coins], 99

PlayFrame_NoF2:
    push word SC_F3
    call ConsumeKey
    cmp ax, 0
    je PlayFrame_NoF3
    mov word [hero_x], 860
    mov word [hero_y], GROUND_Y
    mov word [hero_vx], 0

PlayFrame_NoF3:
    push word SC_P
    call ConsumeKey
    cmp ax, 0
    je PlayFrame_NoPause
    mov word [game_state], ST_PAUSED
    jmp PlayFrame_Done

PlayFrame_NoPause:
    push word SC_ESC
    call ConsumeKey
    cmp ax, 0
    je PlayFrame_Run
    mov word [game_state], ST_TITLE
    jmp PlayFrame_Done

PlayFrame_Run:
    call HeroUpdate
    call UpdateEnemies
    call ResolveHeroEnemies
    call CollectCoins
    call UpdateClock
    call UpdateTimers

    cmp word [dead_flag], 0
    jne PlayFrame_Hit
    cmp word [time_left], 0
    je PlayFrame_Hit

    mov ax, [hero_y]
    sub ax, [hero_h]
    cmp ax, 192
    jge PlayFrame_Pit

    call CheckFlag
    cmp ax, 0
    je PlayFrame_Camera
    call StartWin
    jmp PlayFrame_Camera

PlayFrame_Hit:
    push word 1
    call StartDeath
    jmp PlayFrame_Camera

PlayFrame_Pit:
    push word 0
    call StartDeath

PlayFrame_Camera:
    call UpdateCamera
    call DrawWorld

PlayFrame_Done:
    popa
    ret

; Runs frame update for playing state
StatePlaying:
    call PlayFrame
    ret

; Displays title menu with game options
; Handles menu selection and keyboard input
StateTitle:
    pusha
    push word C_SKY
    call ClearAll
    xor si, si

StateTitle_Border:
    mov bx, si
    shl bx, 4
    push bx
    push word 0
    push word TILE_BRICK
    call DrawTile

    push bx
    push word 160
    push word TILE_GROUND
    call DrawTile

    push bx
    push word 176
    push word TILE_GROUND
    call DrawTile

    inc si
    cmp si, 20
    jb StateTitle_Border

    push word 24
    push word 144
    push word spr_small_stand
    push word 0
    call DrawSprite

    push word 280
    push word 144
    push word spr_goomba
    push word 0
    call DrawSprite

    push word 72
    push word 28
    push word s_title
    push word C_RED
    call DrawTextBig

    push word 100
    push word 56
    push word s_engine
    push word C_WHITE
    call DrawText

    push word 100
    push word 80
    push word 120
    push word 56
    push word C_WHITE
    call FillRect

    push word 102
    push word 82
    push word 116
    push word 52
    push word C_BLACK
    call FillRect

    push word 128
    push word 92
    push word s_start
    push word C_YELLOW
    call DrawText

    push word 128
    push word 112
    push word s_exit
    push word C_YELLOW
    call DrawText

    mov ax, [menu_sel]
    mov bx, 20
    mul bx
    add ax, 92
    push word 112
    push ax
    push word '>'
    push word C_YELLOW
    call DrawChar

    push word 40
    push word 168
    push word s_team
    push word C_YELLOW
    call DrawText

    push word SC_DOWN
    call ConsumeKey
    cmp ax, 0
    je StateTitle_NoUp
    mov word [menu_sel], 1

StateTitle_NoUp:
    push word SC_UP
    call ConsumeKey
    cmp ax, 0
    je StateTitle_NoEnter
    mov word [menu_sel], 0

StateTitle_NoEnter:
    push word SC_ENTER
    call ConsumeKey
    cmp ax, 0
    je StateTitle_NoEsc
    cmp word [menu_sel], 0
    jne StateTitle_Exit
    call NewGame
    mov word [game_state], ST_PLAYING
    jmp StateTitle_Done

StateTitle_Exit:
    mov word [game_state], ST_EXIT
    jmp StateTitle_Done

StateTitle_NoEsc:
    push word SC_ESC
    call ConsumeKey
    cmp ax, 0
    je StateTitle_Done
    mov word [game_state], ST_EXIT

StateTitle_Done:
    popa
    ret

; Displays pause overlay on frozen game screen
; P resumes game and Esc returns to title
StatePaused:
    pusha
    push word 80
    push word 70
    push word 160
    push word 60
    push word C_WHITE
    call FillRect

    push word 82
    push word 72
    push word 156
    push word 56
    push word C_BLACK
    call FillRect

    push word 112
    push word 82
    push word s_paused
    push word C_YELLOW
    call DrawTextBig

    push word 92
    push word 108
    push word s_resume
    push word C_WHITE
    call DrawText

    push word SC_P
    call ConsumeKey
    cmp ax, 0
    je StatePaused_NoResume
    mov word [game_state], ST_PLAYING
    jmp StatePaused_Done

StatePaused_NoResume:
    push word SC_ESC
    call ConsumeKey
    cmp ax, 0
    je StatePaused_Done
    mov word [game_state], ST_TITLE

StatePaused_Done:
    popa
    ret

; Displays world number, Mario icon and remaining lives
; Returns to playing state after life-lost timer finishes
StateLifeLost:
    pusha
    push word C_BLACK
    call ClearAll

    push word 88
    push word 40
    push word s_world11
    push word C_WHITE
    call DrawTextBig

    push word 112
    push word 84
    push word spr_small_stand
    push word 0
    call DrawSprite

    push word 144
    push word 92
    push word s_x
    push word C_WHITE
    call DrawText

    push word 160
    push word 92
    push word [lives]
    push word 0
    push word 2
    push word C_WHITE
    call DrawNumber

    push word 112
    push word 130
    push word s_liveslt
    push word C_YELLOW
    call DrawText

    inc word [state_timer]
    cmp word [state_timer], LIFELOST_TIME
    jb StateLifeLost_Done
    call ResetLevel
    mov word [game_state], ST_PLAYING

StateLifeLost_Done:
    popa
    ret

; Displays level completion screen with time bonus details
; Enter returns to title screen
StateComplete:
    pusha
    push word C_BLACK
    call ClearAll

    push word 40
    push word 20
    push word 240
    push word 160
    push word C_YELLOW
    call FillRect

    push word 43
    push word 23
    push word 234
    push word 154
    push word C_BLACK
    call FillRect

    push word 64
    push word 36
    push word s_complete
    push word C_YELLOW
    call DrawTextBig

    push word 72
    push word 76
    push word s_score
    push word C_WHITE
    call DrawText

    push word 184
    push word 76
    push word [old_score_lo]
    push word [old_score_hi]
    push word 6
    push word C_WHITE
    call DrawNumber

    push word 72
    push word 92
    push word s_coinsx
    push word C_WHITE
    call DrawText

    push word 184
    push word 92
    push word [coins]
    push word 0
    push word 2
    push word C_WHITE
    call DrawNumber

    push word 72
    push word 108
    push word s_timeleft
    push word C_WHITE
    call DrawText

    push word 184
    push word 108
    push word [time_left]
    push word 0
    push word 3
    push word C_WHITE
    call DrawNumber

    push word 72
    push word 124
    push word s_final
    push word C_YELLOW
    call DrawText

    push word 184
    push word 124
    push word [score_lo]
    push word [score_hi]
    push word 6
    push word C_YELLOW
    call DrawNumber

    push word 88
    push word 154
    push word s_enter
    push word C_GREY
    call DrawText

    push word SC_ENTER
    call ConsumeKey
    cmp ax, 0
    je StateComplete_Done
    mov word [game_state], ST_TITLE

StateComplete_Done:
    popa
    ret

; Displays game over screen with final score
; Enter returns to title screen
StateGameOver:
    pusha
    push word C_BLACK
    call ClearAll

    push word 40
    push word 30
    push word 240
    push word 140
    push word C_RED
    call FillRect

    push word 43
    push word 33
    push word 234
    push word 134
    push word C_BLACK
    call FillRect

    push word 64
    push word 56
    push word s_gameover
    push word C_RED
    call DrawTextBig

    push word 88
    push word 96
    push word s_finalsc
    push word C_WHITE
    call DrawText

    push word 192
    push word 96
    push word [score_lo]
    push word [score_hi]
    push word 6
    push word C_WHITE
    call DrawNumber

    push word 88
    push word 112
    push word s_coinsx
    push word C_YELLOW
    call DrawText

    push word 152
    push word 112
    push word [coins]
    push word 0
    push word 2
    push word C_YELLOW
    call DrawNumber

    push word 88
    push word 144
    push word s_entertitle
    push word C_GREY
    call DrawText

    push word SC_ENTER
    call ConsumeKey
    cmp ax, 0
    je StateGameOver_Done
    mov word [game_state], ST_TITLE

StateGameOver_Done:
    popa
    ret

; Screen text labels
s_score      db 'SCORE', 0
s_coins      db 'COINS', 0
s_world      db 'WORLD', 0
s_w11        db '1-1', 0
s_time       db 'TIME', 0
s_lives      db 'LIVES', 0
s_health     db 'HEALTH', 0
s_x          db 'x', 0
s_title      db 'SUPER MARIO', 0
s_engine     db 'E  N  G  I  N  E', 0
s_start      db 'START GAME', 0
s_exit       db 'EXIT', 0
s_team       db 'Group #XX | Partner A, Partner B', 0
s_paused     db 'PAUSED', 0
s_resume     db 'Press P to resume', 0
s_world11    db 'WORLD 1-1', 0
s_liveslt    db 'LIVES LEFT', 0
s_complete   db 'LEVEL COMPLETE', 0
s_coinsx     db 'COINS  x', 0
s_timeleft   db 'TIME LEFT', 0
s_final      db 'FINAL SCORE', 0
s_enter      db 'Press ENTER to continue', 0
s_gameover   db 'GAME  OVER', 0
s_finalsc    db 'Final Score:', 0
s_entertitle db 'Press ENTER for the title', 0