; Module 11: enemies, shells and mushrooms

; Resets enemy table and loads starting positions
ResetEnemies:
    pusha
    push es
    push cs
    pop es
    mov di, enemy_table
    mov cx, (E_MAX*E_SIZE)/2
    xor ax, ax
    cld
    rep stosw
    mov si, enemy_init
    mov di, enemy_table

ResetEnemies_Next:
    mov al, [si]
    cmp al, 0
    je ResetEnemies_Done
    mov [di+E_TYPE], al
    mov byte [di+E_STATE], ES_IDLE
    mov byte [di+E_DIR], 0
    mov byte [di+E_TIMER], 0
    mov ax, [si+1]
    mov [di+E_X], ax
    mov word [di+E_XF], 0
    mov ax, [si+3]
    mov [di+E_Y], ax
    add si, 5
    add di, E_SIZE
    jmp ResetEnemies_Next

ResetEnemies_Done:
    pop es
    popa
    ret


; Updates all active enemies in enemy table
UpdateEnemies:
    pusha
    mov bx, enemy_table
    mov cx, E_MAX

UpdateEnemies_Next:
    cmp byte [bx+E_TYPE], 0
    je UpdateEnemies_Skip
    push bx
    call UpdateOneEnemy
    add sp, 2

UpdateEnemies_Skip:
    add bx, E_SIZE
    dec cx
    jnz UpdateEnemies_Next
    popa
    ret


; Updates one enemy using its record address passed on the stack
; Handles removal, activation, timers and movement
UpdateOneEnemy:
    push bp
    mov bp, sp
    push ax
    push dx
    mov bx, [bp+4]
    mov ax, [bx+E_X]
    sub ax, [camera_x]
    cmp ax, -32
    jl UpdateOneEnemy_Remove
    cmp word [bx+E_Y], 208
    jg UpdateOneEnemy_Remove
    cmp byte [bx+E_TIMER], 0
    je UpdateOneEnemy_NoTimer
    dec byte [bx+E_TIMER]

UpdateOneEnemy_NoTimer:
    mov dl, [bx+E_STATE]
    cmp dl, ES_IDLE
    jne UpdateOneEnemy_Active
    cmp ax, SCREEN_W+16
    jge UpdateOneEnemy_Out
    mov byte [bx+E_STATE], ES_WALK
    jmp UpdateOneEnemy_Out

UpdateOneEnemy_Active:
    cmp byte [bx+E_TYPE], ET_GOOMBA
    jne UpdateOneEnemy_NotGoomba
    cmp dl, ES_FLAT
    jne UpdateOneEnemy_Move
    cmp byte [bx+E_TIMER], 0
    jne UpdateOneEnemy_Out
    jmp UpdateOneEnemy_Remove

UpdateOneEnemy_NotGoomba:
    cmp byte [bx+E_TYPE], ET_KOOPA
    jne UpdateOneEnemy_Move
    cmp dl, ES_SHELL
    je UpdateOneEnemy_Out

UpdateOneEnemy_Move:
    push bx
    call EnemyMove
    add sp, 2
    cmp byte [bx+E_TYPE], ET_KOOPA
    jne UpdateOneEnemy_Out
    cmp byte [bx+E_STATE], ES_SLIDE
    jne UpdateOneEnemy_Out
    push bx
    call ShellKills
    add sp, 2
    jmp UpdateOneEnemy_Out

UpdateOneEnemy_Remove:
    mov byte [bx+E_TYPE], ET_NONE

UpdateOneEnemy_Out:
    pop dx
    pop ax
    pop bp
    ret


; Moves enemy horizontally, checks walls and ledges, then applies gravity
EnemyMove:
    push bp
    mov bp, sp
    pusha
    mov bx, [bp+4]
    mov al, [bx+E_TYPE]
    mov cx, SPD_GOOMBA
    cmp al, ET_GOOMBA
    je EnemyMove_GotSpeed
    mov cx, SPD_MUSH
    cmp al, ET_MUSH
    je EnemyMove_GotSpeed
    mov cx, SPD_KOOPA
    cmp byte [bx+E_STATE], ES_SLIDE
    jne EnemyMove_GotSpeed
    mov cx, SPD_SLIDE

EnemyMove_GotSpeed:
    cmp byte [bx+E_DIR], 0
    jne EnemyMove_Positive
    neg cx

EnemyMove_Positive:
    mov si, [bx+E_X]
    mov di, [bx+E_XF]
    lea ax, [bx+E_X]
    push ax
    push cx
    call AddFixed
    mov ax, [bx+E_X]
    cmp byte [bx+E_DIR], 0
    jne EnemyMove_FrontRight
    add ax, 1
    jmp EnemyMove_GotFront

EnemyMove_FrontRight:
    add ax, 14

EnemyMove_GotFront:
    mov dx, ax
    mov ax, [bx+E_Y]
    sub ax, 4
    push dx
    push ax
    call IsSolid
    cmp ax, 0
    jne EnemyMove_Blocked
    cmp byte [bx+E_TYPE], ET_MUSH
    je EnemyMove_Gravity
    cmp byte [bx+E_TYPE], ET_KOOPA
    jne EnemyMove_EnemyCheck
    cmp byte [bx+E_STATE], ES_WALK
    jne EnemyMove_EnemyCheck
    mov ax, [bx+E_Y]
    inc ax
    push dx
    push ax
    call IsSolid
    cmp ax, 0
    je EnemyMove_Blocked

EnemyMove_EnemyCheck:
    cmp byte [bx+E_STATE], ES_SLIDE
    je EnemyMove_Gravity
    push bx
    call EnemyHitsEnemy
    add sp, 2
    cmp ax, 0
    je EnemyMove_Gravity

EnemyMove_Blocked:
    mov [bx+E_X], si
    mov [bx+E_XF], di
    xor byte [bx+E_DIR], 1

EnemyMove_Gravity:
    mov ax, [bx+E_X]
    add ax, 8
    push ax
    push word [bx+E_Y]
    call IsSolid
    cmp ax, 0
    jne EnemyMove_Done
    add word [bx+E_Y], 2

EnemyMove_Done:
    popa
    pop bp
    ret


; Checks whether another walking Goomba or Koopa overlaps this enemy
; Returns AX = 1 if another enemy overlaps, otherwise AX = 0
EnemyHitsEnemy:
    push bp
    mov bp, sp
    push cx
    push dx
    push si
    mov bx, [bp+4]
    mov si, enemy_table
    mov cx, E_MAX

EnemyHitsEnemy_Next:
    cmp si, bx
    je EnemyHitsEnemy_Skip
    mov al, [si+E_TYPE]
    cmp al, ET_GOOMBA
    je EnemyHitsEnemy_Check
    cmp al, ET_KOOPA
    jne EnemyHitsEnemy_Skip

EnemyHitsEnemy_Check:
    cmp byte [si+E_STATE], ES_WALK
    jb EnemyHitsEnemy_Skip
    cmp byte [si+E_STATE], ES_FLAT
    je EnemyHitsEnemy_Skip
    mov dx, [bx+E_X]
    sub dx, [si+E_X]
    cmp dx, 12
    jge EnemyHitsEnemy_Skip
    cmp dx, -12
    jle EnemyHitsEnemy_Skip
    mov dx, [bx+E_Y]
    sub dx, [si+E_Y]
    cmp dx, 8
    jge EnemyHitsEnemy_Skip
    cmp dx, -8
    jle EnemyHitsEnemy_Skip
    mov ax, 1
    jmp EnemyHitsEnemy_Out

EnemyHitsEnemy_Skip:
    add si, E_SIZE
    dec cx
    jnz EnemyHitsEnemy_Next
    xor ax, ax

EnemyHitsEnemy_Out:
    pop si
    pop dx
    pop cx
    pop bp
    ret


; Removes enemies touched by a sliding shell and adds 500 points for each
ShellKills:
    push bp
    mov bp, sp
    pusha
    mov bx, [bp+4]
    mov si, enemy_table
    mov cx, E_MAX

ShellKills_Next:
    cmp si, bx
    je ShellKills_Skip
    mov al, [si+E_TYPE]
    cmp al, ET_GOOMBA
    je ShellKills_Check
    cmp al, ET_KOOPA
    jne ShellKills_Skip

ShellKills_Check:
    mov ax, [bx+E_X]
    sub ax, [si+E_X]
    cmp ax, 12
    jge ShellKills_Skip
    cmp ax, -12
    jle ShellKills_Skip
    mov ax, [bx+E_Y]
    sub ax, [si+E_Y]
    cmp ax, 8
    jge ShellKills_Skip
    cmp ax, -8
    jle ShellKills_Skip
    mov byte [si+E_TYPE], ET_NONE
    push word 500
    push word 0
    call AddScore

ShellKills_Skip:
    add si, E_SIZE
    dec cx
    jnz ShellKills_Next
    popa
    pop bp
    ret


; Checks overlap between Mario and every active enemy or mushroom
ResolveHeroEnemies:
    pusha
    cmp word [dead_flag], 0
    jne ResolveHeroEnemies_Done
    mov bx, enemy_table
    mov cx, E_MAX

ResolveHeroEnemies_Next:
    cmp byte [bx+E_TYPE], ET_NONE
    je ResolveHeroEnemies_Skip
    cmp byte [bx+E_STATE], ES_IDLE
    je ResolveHeroEnemies_Skip
    cmp byte [bx+E_TYPE], ET_GOOMBA
    jne ResolveHeroEnemies_Test
    cmp byte [bx+E_STATE], ES_FLAT
    je ResolveHeroEnemies_Skip

ResolveHeroEnemies_Test:
    mov ax, [hero_x]
    add ax, HB_LEFT
    push ax
    mov ax, [hero_y]
    sub ax, [hero_h]
    push ax
    push word HB_W
    push word [hero_h]
    mov ax, [bx+E_X]
    add ax, 2
    push ax
    mov ax, [bx+E_Y]
    sub ax, 16
    push ax
    push word 12
    push word 16
    call RectOverlap
    cmp ax, 0
    je ResolveHeroEnemies_Skip
    push bx
    call HeroTouches
    add sp, 2

ResolveHeroEnemies_Skip:
    add bx, E_SIZE
    dec cx
    jnz ResolveHeroEnemies_Next

ResolveHeroEnemies_Done:
    popa
    ret


; Handles Mario's collision with an enemy or mushroom
; Checks stomp, shell kick, damage and mushroom collection
HeroTouches:
    push bp
    mov bp, sp
    push ax
    push dx
    mov bx, [bp+4]
    cmp byte [bx+E_TYPE], ET_MUSH
    je HeroTouches_Mushroom
    xor dx, dx
    cmp word [hero_vy], 0
    jle HeroTouches_TestStomp
    mov ax, [bx+E_Y]
    sub ax, 8
    cmp [hero_prev_y], ax
    jg HeroTouches_TestStomp
    mov dx, 1

HeroTouches_TestStomp:
    cmp byte [bx+E_TYPE], ET_KOOPA
    je HeroTouches_Koopa

    ; Handle Goomba collision
    cmp dx, 0
    je HeroTouches_Hurt
    mov byte [bx+E_STATE], ES_FLAT
    mov byte [bx+E_TIMER], FLAT_TIME
    call AddStompPoints
    call HeroBounce
    jmp HeroTouches_Out

HeroTouches_Koopa:
    mov al, [bx+E_STATE]
    cmp al, ES_SHELL
    je HeroTouches_Shell
    cmp al, ES_SLIDE
    je HeroTouches_Sliding
    cmp dx, 0
    je HeroTouches_Hurt
    mov byte [bx+E_STATE], ES_SHELL
    mov byte [bx+E_TIMER], 10
    call AddStompPoints
    call HeroBounce
    jmp HeroTouches_Out

HeroTouches_Shell:
    cmp byte [bx+E_TIMER], 0
    jne HeroTouches_Out
    mov byte [bx+E_STATE], ES_SLIDE
    mov byte [bx+E_TIMER], KICK_GRACE
    mov byte [bx+E_DIR], 1
    mov ax, [hero_x]
    cmp ax, [bx+E_X]
    jle HeroTouches_Kicked
    mov byte [bx+E_DIR], 0

HeroTouches_Kicked:
    push word 400
    push word 0
    call AddScore
    jmp HeroTouches_Out

HeroTouches_Sliding:
    cmp byte [bx+E_TIMER], 0
    jne HeroTouches_Out
    cmp dx, 0
    je HeroTouches_Hurt
    mov byte [bx+E_STATE], ES_SHELL
    mov byte [bx+E_TIMER], 10
    call AddStompPoints
    call HeroBounce
    jmp HeroTouches_Out

HeroTouches_Hurt:
    call HeroHurt
    jmp HeroTouches_Out

HeroTouches_Mushroom:
    mov byte [bx+E_TYPE], ET_NONE
    call HeroGrow
    push word 1000
    push word 0
    call AddScore

HeroTouches_Out:
    pop dx
    pop ax
    pop bp
    ret


; Draws all enemies visible on screen
DrawEnemies:
    pusha
    mov bx, enemy_table
    mov cx, E_MAX

DrawEnemies_Next:
    mov al, [bx+E_TYPE]
    cmp al, ET_NONE
    je DrawEnemies_Skip
    mov dx, [bx+E_X]
    sub dx, [camera_x]
    cmp dx, -16
    jle DrawEnemies_Skip
    cmp dx, SCREEN_W
    jge DrawEnemies_Skip
    mov si, [bx+E_Y]
    sub si, 16
    xor di, di
    cmp al, ET_GOOMBA
    je DrawEnemies_Goomba
    cmp al, ET_KOOPA
    je DrawEnemies_Koopa
    mov ax, spr_mushroom
    jmp DrawEnemies_Draw

DrawEnemies_Goomba:
    mov ax, spr_goomba
    cmp byte [bx+E_STATE], ES_FLAT
    jne DrawEnemies_GoombaWalk
    mov ax, spr_goomba_flat
    jmp DrawEnemies_Draw

DrawEnemies_GoombaWalk:
    test byte [frame_count], 8
    jz DrawEnemies_Draw
    mov di, 1
    jmp DrawEnemies_Draw

DrawEnemies_Koopa:
    mov ax, spr_koopa
    cmp byte [bx+E_STATE], ES_WALK
    jbe DrawEnemies_KoopaFacing
    mov ax, spr_shell
    jmp DrawEnemies_Draw

DrawEnemies_KoopaFacing:
    cmp byte [bx+E_DIR], 0
    jne DrawEnemies_Draw
    mov di, 1

DrawEnemies_Draw:
    push dx
    push si
    push ax
    push di
    call DrawSprite

DrawEnemies_Skip:
    add bx, E_SIZE
    dec cx
    jnz DrawEnemies_Next
    popa
    ret


; Starting enemy positions: type, world x, feet y
enemy_init:
    db ET_GOOMBA
    dw 192, 160
    db ET_GOOMBA
    dw 368, 160
    db ET_KOOPA
    dw 464, 160
    db ET_GOOMBA
    dw 528, 160
    db ET_KOOPA
    dw 576, 160
    db ET_GOOMBA
    dw 768, 160
    db 0