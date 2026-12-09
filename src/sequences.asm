; Module 15: death, win and restart

; Resets score, coins and lives, then resets level
NewGame:
    mov word [score_lo], 0
    mov word [score_hi], 0
    mov word [coins], 0
    mov word [lives], START_LIVES
    call ResetLevel
    ret


; Resets map, enemies, clock, camera and Mario
; Keeps score, coins and lives when restarting after losing a life
ResetLevel:
    call ResetMap
    call ResetEnemies
    mov word [hero_x], START_X
    mov word [hero_xf], 0
    mov word [hero_y], GROUND_Y
    mov word [hero_yf], 0
    mov word [hero_vx], 0
    mov word [hero_vy], 0
    mov word [hero_prev_y], GROUND_Y
    mov word [hero_h], 16
    mov word [hero_hp], 1
    mov word [hero_form], 0
    mov word [on_ground], 1
    mov word [jump_lock], 0
    mov word [hero_face], 0
    mov word [invuln_timer], 0
    mov word [stomp_chain], 0
    mov word [dead_flag], 0
    mov word [hero_visible], 1
    mov word [win_phase], 0
    mov word [pop_t], 0
    mov word [time_left], GAME_TIME
    mov word [clock_acc], 0
    mov word [camera_x], 0
    ret


; Starts death state and resets Mario to Small form
; Argument: 1 = jump before falling, 0 = fall directly into pit
StartDeath:
    push bp
    mov bp, sp
    mov word [game_state], ST_DYING
    mov word [hero_hp], 1
    mov word [hero_form], 0
    mov word [hero_h], 16
    mov word [invuln_timer], 0
    mov word [on_ground], 0
    mov word [hero_vx], 0
    mov word [hero_vy], 0
    mov word [dead_flag], 0
    mov word [state_timer], 0
    cmp word [bp+4], 0
    je StartDeath_NoHop
    mov word [hero_vy], DEATH_HOP
    jmp StartDeath_Done

StartDeath_NoHop:
    mov word [state_timer], 15

StartDeath_Done:
    pop bp
    ret 2


; Runs death animation while enemies and clock remain frozen
; Removes one life after animation and selects Life Lost or Game Over
StateDying:
    pusha
    add word [hero_vy], GRAVITY
    push word hero_y
    push word [hero_vy]
    call AddFixed
    inc word [state_timer]
    call DrawWorld
    cmp word [state_timer], DEATH_FRAMES
    jb StateDying_Done
    dec word [lives]
    mov word [state_timer], 0
    cmp word [lives], 0
    je StateDying_GameOver
    mov word [game_state], ST_LIFELOST
    jmp StateDying_Done

StateDying_GameOver:
    mov word [game_state], ST_GAMEOVER

StateDying_Done:
    popa
    ret


; Starts winning sequence and awards points based on flag height
; Rows 2-3 = 5000, row 4 = 2000, row 5 = 800
; Rows 6-7 = 400, row 8 = 100
StartWin:
    push ax
    mov ax, [flag_row]
    cmp ax, 3
    jbe StartWin_5000
    cmp ax, 4
    je StartWin_2000
    cmp ax, 5
    je StartWin_800
    cmp ax, 7
    jbe StartWin_400
    mov ax, 100
    jmp StartWin_Add

StartWin_5000:
    mov ax, 5000
    jmp StartWin_Add

StartWin_2000:
    mov ax, 2000
    jmp StartWin_Add

StartWin_800:
    mov ax, 800
    jmp StartWin_Add

StartWin_400:
    mov ax, 400

StartWin_Add:
    push ax
    push word 0
    call AddScore
    mov word [hero_x], POLE_X
    mov word [hero_xf], 0
    mov word [hero_vx], 0
    mov word [hero_vy], 0
    mov word [win_phase], 0
    mov word [state_timer], 0
    mov word [game_state], ST_WIN
    pop ax
    ret


; Moves Mario down flag pole, then waits before completing level
; Adds remaining time multiplied by 50 to score
StateWin:
    pusha
    inc word [state_timer]
    cmp word [win_phase], 0
    jne StateWin_Wait

    mov ax, [hero_y]
    cmp ax, WIN_BASE_Y
    jge StateWin_EndSlide
    add ax, 2
    mov [hero_y], ax
    jmp StateWin_Draw

StateWin_EndSlide:
    mov word [win_phase], 1
    mov word [hero_visible], 0
    mov word [state_timer], 0
    jmp StateWin_Draw

StateWin_Wait:
    cmp word [state_timer], 30
    jb StateWin_Draw
    mov ax, [score_lo]
    mov [old_score_lo], ax
    mov ax, [score_hi]
    mov [old_score_hi], ax
    mov ax, [time_left]
    mov bx, 50
    mul bx
    push ax
    push dx
    call AddScore
    mov word [game_state], ST_COMPLETE

StateWin_Draw:
    call DrawWorld
    popa
    ret