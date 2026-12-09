; Module 9: player movement, physics and health

; Adds signed fixed-point speed to a position
; [pointer] stores whole pixels and [pointer+2] stores fraction
AddFixed:
    push bp
    mov bp, sp
    pusha

    mov bx, [bp+6]
    mov ax, [bp+4]
    mov cx, ax
    sar cx, 8

    xor ah, ah
    add ax, [bx+2]
    mov dl, ah
    xor ah, ah
    mov [bx+2], ax

    xor dh, dh
    add cx, dx
    add [bx], cx

    popa
    pop bp
    ret 4


; Updates Mario's movement, jumping, gravity and tile collisions
HeroUpdate:
    pusha

    mov ax, [hero_y]
    mov [hero_prev_y], ax

    ; Set speed limit based on Left Shift
    mov ax, WALK_MAX
    cmp byte [key_table+SC_LSHIFT], 0
    je HeroUpdate_SetLimit
    mov ax, RUN_MAX

HeroUpdate_SetLimit:
    mov [hero_limit], ax

    ; Check movement direction
    xor bx, bx
    cmp byte [key_table+SC_RIGHT], 0
    je HeroUpdate_NoRight
    inc bx

HeroUpdate_NoRight:
    cmp byte [key_table+SC_LEFT], 0
    je HeroUpdate_NoLeft
    dec bx

HeroUpdate_NoLeft:
    cmp bx, 0
    je HeroUpdate_Friction
    jg HeroUpdate_GoRight

    ; Move left
    mov word [hero_face], 1
    mov ax, [hero_vx]
    cmp ax, 0
    jle HeroUpdate_AccelLeft
    sub ax, BRAKE
    jmp HeroUpdate_StoreSpeed

HeroUpdate_AccelLeft:
    sub ax, WALK_ACCEL
    mov cx, [hero_limit]
    neg cx
    cmp ax, cx
    jge HeroUpdate_StoreSpeed
    mov ax, cx
    jmp HeroUpdate_StoreSpeed

HeroUpdate_GoRight:
    ; Move right
    mov word [hero_face], 0
    mov ax, [hero_vx]
    cmp ax, 0
    jge HeroUpdate_AccelRight
    add ax, BRAKE
    jmp HeroUpdate_StoreSpeed

HeroUpdate_AccelRight:
    add ax, WALK_ACCEL
    cmp ax, [hero_limit]
    jle HeroUpdate_StoreSpeed
    mov ax, [hero_limit]
    jmp HeroUpdate_StoreSpeed

HeroUpdate_Friction:
    ; Slow Mario down when no direction is pressed
    mov ax, [hero_vx]
    cmp ax, 0
    jg HeroUpdate_FrictionPositive
    jl HeroUpdate_FrictionNegative
    jmp HeroUpdate_StoreSpeed

HeroUpdate_FrictionPositive:
    sub ax, FRICTION
    jns HeroUpdate_StoreSpeed
    xor ax, ax
    jmp HeroUpdate_StoreSpeed

HeroUpdate_FrictionNegative:
    add ax, FRICTION
    js HeroUpdate_StoreSpeed
    xor ax, ax

HeroUpdate_StoreSpeed:
    mov [hero_vx], ax

    ; Start jump only when grounded and jump is unlocked
    cmp byte [key_table+SC_SPACE], 0
    je HeroUpdate_SpaceUp
    cmp word [on_ground], 0
    je HeroUpdate_Gravity
    cmp word [jump_lock], 0
    jne HeroUpdate_Gravity
    mov word [hero_vy], JUMP_V
    mov word [jump_lock], 1
    jmp HeroUpdate_Gravity

HeroUpdate_SpaceUp:
    mov word [jump_lock], 0
    mov ax, [hero_vy]
    cmp ax, JUMP_CUT
    jge HeroUpdate_Gravity
    mov word [hero_vy], JUMP_CUT

HeroUpdate_Gravity:
    ; Apply gravity and limit falling speed
    mov ax, [hero_vy]
    add ax, GRAVITY
    cmp ax, MAX_FALL
    jle HeroUpdate_GravityDone
    mov ax, MAX_FALL

HeroUpdate_GravityDone:
    mov [hero_vy], ax
    mov word [on_ground], 0

    ; Move horizontally and check wall collision
    push word hero_x
    push word [hero_vx]
    call AddFixed
    call HeroWallCheck

    ; Move vertically
    push word hero_y
    push word [hero_vy]
    call AddFixed

    cmp word [hero_vy], 0
    jl HeroUpdate_Rising

    ; Check floor below left and right edges
    mov bx, [hero_x]
    add bx, HB_LEFT
    push bx
    push word [hero_y]
    call IsSolid
    cmp ax, 0
    jne HeroUpdate_Land

    mov bx, [hero_x]
    add bx, HB_RIGHT
    push bx
    push word [hero_y]
    call IsSolid
    cmp ax, 0
    jne HeroUpdate_Land
    jmp HeroUpdate_Done

HeroUpdate_Land:
    ; Place Mario on top of floor tile
    mov ax, [hero_y]
    and ax, 0FFF0h
    mov [hero_y], ax
    mov word [hero_yf], 0
    mov word [hero_vy], 0
    mov word [on_ground], 1
    mov word [stomp_chain], 0
    jmp HeroUpdate_Done

HeroUpdate_Rising:
    ; Check for a block above Mario's head
    mov dx, [hero_y]
    sub dx, [hero_h]

    mov bx, [hero_x]
    add bx, HB_LEFT
    push bx
    push dx
    call IsSolid
    cmp ax, 0
    jne HeroUpdate_Bonk

    mov bx, [hero_x]
    add bx, HB_RIGHT
    push bx
    push dx
    call IsSolid
    cmp ax, 0
    jne HeroUpdate_Bonk
    jmp HeroUpdate_Done

HeroUpdate_Bonk:
    ; Hit block above Mario's head
    mov ax, [hero_x]
    add ax, 8
    push ax
    push dx
    call HitBlock

    ; Stop upward movement below block
    mov ax, [hero_y]
    sub ax, [hero_h]
    and ax, 0FFF0h
    add ax, TILE_SIZE
    add ax, [hero_h]
    mov [hero_y], ax
    mov word [hero_yf], 0
    mov word [hero_vy], 0

HeroUpdate_Done:
    popa
    ret


; Makes Super Mario shrink or makes Small Mario die
HeroHurt:
    cmp word [invuln_timer], 0
    jne HeroHurt_Done

    cmp word [hero_hp], 2
    je HeroHurt_Shrink
    mov word [dead_flag], 1
    ret

HeroHurt_Shrink:
    mov word [hero_hp], 1
    mov word [hero_form], 0
    mov word [hero_h], 16
    mov word [invuln_timer], INVULN_TIME

HeroHurt_Done:
    ret


; Changes Small Mario into Super Mario
HeroGrow:
    cmp word [hero_hp], 2
    jae HeroGrow_Done

    mov word [hero_hp], 2
    mov word [hero_form], 1
    mov word [hero_h], 32

HeroGrow_Done:
    ret


; Makes Mario bounce after stomping an enemy
HeroBounce:
    mov word [hero_vy], STOMP_BOUNCE
    cmp byte [key_table+SC_SPACE], 0
    je HeroBounce_Low
    mov word [hero_vy], STOMP_BOUNCE2

HeroBounce_Low:
    mov word [on_ground], 0
    ret


; Draws Small or Super Mario with correct pose and direction
DrawHero:
    pusha

    cmp word [hero_visible], 0
    je DrawHero_Done

    xor bx, bx
    cmp word [hero_face], 0
    je DrawHero_NoFlip
    mov bx, 1

DrawHero_NoFlip:
    cmp word [invuln_timer], 0
    je DrawHero_NoBlink
    or bx, 2

DrawHero_NoBlink:
    mov si, [hero_x]
    sub si, [camera_x]
    xor di, di

    ; Select standing, running or jumping pose
    cmp word [on_ground], 0
    je DrawHero_Jump
    cmp word [hero_vx], 0
    je DrawHero_PoseDone
    test byte [frame_count], 4
    jz DrawHero_PoseDone
    mov di, 1
    jmp DrawHero_PoseDone

DrawHero_Jump:
    mov di, 2

DrawHero_PoseDone:
    shl di, 1
    cmp word [hero_h], 32
    je DrawHero_Super

    ; Draw Small Mario
    push si
    mov ax, [hero_y]
    sub ax, 16
    push ax
    push word [small_poses+di]
    push bx
    call DrawSprite
    jmp DrawHero_Done

DrawHero_Super:
    ; Draw upper and lower parts of Super Mario
    push si
    mov ax, [hero_y]
    sub ax, 32
    push ax
    push word spr_super_top
    push bx
    call DrawSprite

    push si
    mov ax, [hero_y]
    sub ax, 16
    push ax
    push word [super_bots+di]
    push bx
    call DrawSprite

DrawHero_Done:
    popa
    ret