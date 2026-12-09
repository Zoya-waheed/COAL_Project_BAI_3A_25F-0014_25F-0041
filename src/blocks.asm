; Module 12: blocks, coins and power-ups

; Handles Mario hitting a block from below
; Breaks bricks, collects block coins or spawns mushrooms
HitBlock:
    push bp
    mov bp, sp
    pusha
    push word [bp+6]
    push word [bp+4]
    call GetTile
    mov dx, ax                  ; Get tile code
    mov bx, [bp+6]
    shr bx, 4                   ; Calculate tile column
    mov cx, [bp+4]
    shr cx, 4                   ; Calculate tile row
    cmp dx, TILE_BRICK
    je HitBlock_Brick
    cmp dx, TILE_QCOIN
    je HitBlock_Coin
    cmp dx, TILE_QMUSH
    je HitBlock_Mushroom
    jmp HitBlock_Done

HitBlock_Brick:
    cmp word [hero_hp], 2
    jne HitBlock_Done           ; Only Super Mario breaks bricks
    push bx
    push cx
    push word TILE_SKY
    call SetTile                ; Remove brick from map
    push word 50
    push word 0
    call AddScore               ; Award 50 points
    jmp HitBlock_Done

HitBlock_Coin:
    push bx
    push cx
    push word TILE_EMPTY
    call SetTile                ; Empty coin block
    call AddCoin                ; Increase coin count
    push word 200
    push word 0
    call AddScore               ; Award 200 points
    mov ax, bx
    shl ax, 4
    mov [pop_x], ax             ; Save coin pop-up X position
    mov ax, cx
    shl ax, 4
    mov [pop_y], ax             ; Save coin pop-up Y position
    mov word [pop_t], 12        ; Set pop-up duration
    jmp HitBlock_Done

HitBlock_Mushroom:
    push bx
    push cx
    push word TILE_EMPTY
    call SetTile                ; Empty mushroom block
    mov ax, bx
    shl ax, 4
    push ax                     ; Push mushroom X position
    mov ax, cx
    shl ax, 4
    push ax                     ; Push mushroom feet position
    call SpawnMushroom          ; Create mushroom

HitBlock_Done:
    popa
    pop bp
    ret 4

; Creates a mushroom in an available enemy table entry
SpawnMushroom:
    push bp
    mov bp, sp
    pusha
    mov bx, enemy_table
    mov cx, E_MAX

SpawnMushroom_Find:
    cmp byte [bx+E_TYPE], ET_NONE
    je SpawnMushroom_Got
    add bx, E_SIZE
    dec cx
    jnz SpawnMushroom_Find
    jmp SpawnMushroom_Done     ; Stop if table is full

SpawnMushroom_Got:
    mov byte [bx+E_TYPE], ET_MUSH
    mov byte [bx+E_STATE], ES_WALK
    mov byte [bx+E_DIR], 1      ; Mushroom moves right
    mov byte [bx+E_TIMER], 0
    mov ax, [bp+6]
    mov [bx+E_X], ax            ; Set mushroom X position
    mov word [bx+E_XF], 0
    mov ax, [bp+4]
    mov [bx+E_Y], ax            ; Set mushroom Y position

SpawnMushroom_Done:
    popa
    pop bp
    ret 4

; Checks whether a map position contains a coin
; Collects coin, updates score and clears its tile
TryCoin:
    push bp
    mov bp, sp
    pusha
    push word [bp+6]
    push word [bp+4]
    call GetTile
    cmp ax, TILE_COIN
    jne TryCoin_Done
    mov bx, [bp+6]
    shr bx, 4                   ; Calculate coin column
    mov cx, [bp+4]
    shr cx, 4                   ; Calculate coin row
    push bx
    push cx
    push word TILE_SKY
    call SetTile                ; Remove collected coin
    call AddCoin                ; Increase coin count
    push word 200
    push word 0
    call AddScore               ; Award 200 points

TryCoin_Done:
    popa
    pop bp
    ret 4

; Checks for coins along Mario's vertical position
CoinColumn:
    push bp
    mov bp, sp
    pusha
    mov bx, [hero_y]
    dec bx
    mov dx, [hero_y]
    sub dx, [hero_h]

CoinColumn_Loop:
    push word [bp+4]
    push bx
    call TryCoin
    sub bx, 8
    cmp bx, dx
    jge CoinColumn_Loop
    push word [bp+4]
    push dx
    call TryCoin
    popa
    pop bp
    ret 2

; Checks three positions across Mario's body for coins
CollectCoins:
    push ax
    mov ax, [hero_x]
    add ax, 3
    push ax
    call CoinColumn
    mov ax, [hero_x]
    add ax, 8
    push ax
    call CoinColumn
    mov ax, [hero_x]
    add ax, 12
    push ax
    call CoinColumn
    pop ax
    ret

; Draws coin popping out of a question block
; Moves coin upward for 12 frames
DrawPop:
    pusha
    mov cx, [pop_t]
    cmp cx, 0
    je DrawPop_Done
    mov ax, 12
    sub ax, cx
    shl ax, 1
    add ax, 16                 ; Calculate upward movement
    mov bx, [pop_y]
    sub bx, ax                 ; Calculate coin screen Y position
    mov dx, [pop_x]
    sub dx, [camera_x]         ; Convert world X to screen X
    push dx
    push bx
    push word TILE_COIN
    call DrawTile

DrawPop_Done:
    popa
    ret