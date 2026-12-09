; Module 3: level map, tile lookup and tile drawing

; Converts level_text characters into tile codes and copies them to map_working
LoadLevel:
    pusha
    push es
    push cs
    pop es
    mov si, level_text
    mov di, map_original
    mov cx, LEVEL_BYTES
    cld
LoadLevel_Next:
    lodsb
    mov bx, xlat_table
LoadLevel_Find:
    cmp byte [bx], 0
    je LoadLevel_Unknown
    cmp al, [bx]
    je LoadLevel_Found
    add bx, 2
    jmp LoadLevel_Find
LoadLevel_Unknown:
    xor al, al
    jmp LoadLevel_Store
LoadLevel_Found:
    mov al, [bx+1]
LoadLevel_Store:
    stosb
    dec cx
    jnz LoadLevel_Next
    call ResetMap
    pop es
    popa
    ret


; Restores map_working from map_original
ResetMap:
    pusha
    push es
    push cs
    pop es
    mov si, map_original
    mov di, map_working
    mov cx, LEVEL_BYTES/2
    cld
    rep movsw
    pop es
    popa
    ret


; Gets tile code using world pixel coordinates px and py
; Returns tile code in AX
GetTile:
    push bp
    mov bp, sp
    push bx
    push cx
    mov bx, [bp+6]               ; px
    mov ax, [bp+4]               ; py
    cmp bx, 0
    jl GetTile_Wall
    cmp bx, LEVEL_PX
    jge GetTile_Wall
    cmp ax, 0
    jl GetTile_Sky
    cmp ax, 192
    jge GetTile_Sky
    shr ax, 4                    ; row
    mov cx, ax
    shl ax, 6                    ; row*64
    shl cx, 2                    ; row*4
    sub ax, cx                   ; row*60
    shr bx, 4                    ; column
    add bx, ax
    mov al, [map_working+bx]
    xor ah, ah
    jmp GetTile_Out
GetTile_Wall:
    mov ax, TILE_GROUND
    jmp GetTile_Out
GetTile_Sky:
    xor ax, ax
GetTile_Out:
    pop cx
    pop bx
    pop bp
    ret 4


; Changes one tile in map_working using column, row and code
SetTile:
    push bp
    mov bp, sp
    push ax
    push bx
    mov ax, [bp+6]               ; row
    mov bx, ax
    shl ax, 6
    shl bx, 2
    sub ax, bx                   ; row*60
    add ax, [bp+8]               ; + col
    mov bx, ax
    mov ax, [bp+4]
    mov [map_working+bx], al
    pop bx
    pop ax
    pop bp
    ret 6


; Draws visible map columns using camera position
DrawMap:
    pusha
    mov ax, [camera_x]
    mov si, ax
    shr si, 4                    ; first world column
    and ax, 15
    mov [map_off], ax
    xor di, di                   ; screen column 0..20
DrawMap_Col:
    mov bx, si
    add bx, di                   ; world column
    cmp bx, LEVEL_COLS
    jae DrawMap_NextCol
    mov ax, di
    shl ax, 4
    sub ax, [map_off]
    mov [map_sx], ax             ; screen x of this column
    mov cx, 1                    ; map row 0 is the HUD
DrawMap_Row:
    mov ax, cx
    shl ax, 6
    mov dx, cx
    shl dx, 2
    sub ax, dx
    add ax, bx                   ; row*60 + column
    push bx
    mov bx, ax
    mov al, [map_working+bx]
    xor ah, ah
    pop bx
    cmp ax, 0
    je DrawMap_NextTile
    push word [map_sx]
    mov dx, cx
    shl dx, 4
    push dx
    push ax
    call DrawTile
DrawMap_NextTile:
    inc cx
    cmp cx, LEVEL_ROWS
    jb DrawMap_Row
DrawMap_NextCol:
    inc di
    cmp di, 21
    jb DrawMap_Col
    popa
    ret


; Draws one 16x16 tile using rectangles
DrawTile:
    push bp
    mov bp, sp
    pusha
    mov bx, [bp+8]               ; sx
    mov dx, [bp+6]               ; sy
    mov ax, [bp+4]               ; code
    cmp ax, TILE_GROUND
    je DrawTile_Ground
    cmp ax, TILE_BRICK
    je DrawTile_Brick
    cmp ax, TILE_QCOIN
    je DrawTile_QBlock
    cmp ax, TILE_QMUSH
    je DrawTile_QBlock
    cmp ax, TILE_EMPTY
    je DrawTile_Empty
    cmp ax, TILE_PTL
    je DrawTile_PTL
    cmp ax, TILE_PTR
    je DrawTile_PTR
    cmp ax, TILE_PBL
    je DrawTile_PBL
    cmp ax, TILE_PBR
    je DrawTile_PBR
    cmp ax, TILE_STAIR
    je DrawTile_Stair
    cmp ax, TILE_COIN
    je DrawTile_Coin
    cmp ax, TILE_FLAG
    je DrawTile_Flag
    jmp DrawTile_Done

DrawTile_Ground:
    ; Draw dirt base
    mov ax, bx
    push ax
    mov ax, dx
    push ax
    push word 16
    push word 16
    push word C_DIRT
    call FillRect
    cmp dx, GROUND_Y
    jne DrawTile_Done

    ; Add grass on top ground row
    mov ax, bx
    push ax
    mov ax, dx
    push ax
    push word 16
    push word 4
    push word C_GRASS
    call FillRect
    jmp DrawTile_Done

DrawTile_Brick:
    ; Draw brick base
    mov ax, bx
    push ax
    mov ax, dx
    push ax
    push word 16
    push word 16
    push word C_BRICK
    call FillRect

    ; Draw horizontal mortar lines
    mov ax, bx
    push ax
    mov ax, dx
    add ax, 5
    push ax
    push word 16
    push word 1
    push word C_MORTAR
    call FillRect

    mov ax, bx
    push ax
    mov ax, dx
    add ax, 10
    push ax
    push word 16
    push word 1
    push word C_MORTAR
    call FillRect

    mov ax, bx
    push ax
    mov ax, dx
    add ax, 15
    push ax
    push word 16
    push word 1
    push word C_MORTAR
    call FillRect

    ; Draw vertical mortar lines
    mov ax, bx
    add ax, 7
    push ax
    mov ax, dx
    push ax
    push word 1
    push word 5
    push word C_MORTAR
    call FillRect

    mov ax, bx
    add ax, 3
    push ax
    mov ax, dx
    add ax, 5
    push ax
    push word 1
    push word 5
    push word C_MORTAR
    call FillRect

    mov ax, bx
    add ax, 11
    push ax
    mov ax, dx
    add ax, 5
    push ax
    push word 1
    push word 5
    push word C_MORTAR
    call FillRect

    mov ax, bx
    add ax, 7
    push ax
    mov ax, dx
    add ax, 10
    push ax
    push word 1
    push word 5
    push word C_MORTAR
    call FillRect
    jmp DrawTile_Done

DrawTile_QBlock:
    ; Draw question block base
    mov ax, bx
    push ax
    mov ax, dx
    push ax
    push word 16
    push word 16
    push word C_QDARK
    call FillRect

    mov ax, bx
    add ax, 1
    push ax
    mov ax, dx
    add ax, 1
    push ax
    push word 14
    push word 14
    push word C_ORANGE
    call FillRect

    cmp bx, -4
    jl DrawTile_Done
    cmp bx, 308
    jg DrawTile_Done
    mov ax, bx
    add ax, 4
    push ax
    mov ax, dx
    add ax, 4
    push ax
    push word '?'
    push word C_WHITE
    call DrawChar
    jmp DrawTile_Done

DrawTile_Empty:
    ; Draw empty block
    mov ax, bx
    push ax
    mov ax, dx
    push ax
    push word 16
    push word 16
    push word C_BROWN
    call FillRect

    mov ax, bx
    add ax, 1
    push ax
    mov ax, dx
    add ax, 1
    push ax
    push word 14
    push word 14
    push word C_EMPTY
    call FillRect
    jmp DrawTile_Done

DrawTile_PTL:
    ; Draw left pipe top
    mov ax, bx
    push ax
    mov ax, dx
    push ax
    push word 16
    push word 16
    push word C_PIPEDK
    call FillRect

    mov ax, bx
    add ax, 1
    push ax
    mov ax, dx
    add ax, 1
    push ax
    push word 15
    push word 14
    push word C_PIPE
    call FillRect
    jmp DrawTile_Done

DrawTile_PTR:
    ; Draw right pipe top
    mov ax, bx
    push ax
    mov ax, dx
    push ax
    push word 16
    push word 16
    push word C_PIPEDK
    call FillRect

    mov ax, bx
    push ax
    mov ax, dx
    add ax, 1
    push ax
    push word 15
    push word 14
    push word C_PIPE
    call FillRect
    jmp DrawTile_Done

DrawTile_PBL:
    ; Draw left pipe body
    mov ax, bx
    add ax, 2
    push ax
    mov ax, dx
    push ax
    push word 14
    push word 16
    push word C_PIPE
    call FillRect

    mov ax, bx
    add ax, 2
    push ax
    mov ax, dx
    push ax
    push word 1
    push word 16
    push word C_PIPEDK
    call FillRect
    jmp DrawTile_Done

DrawTile_PBR:
    ; Draw right pipe body
    mov ax, bx
    push ax
    mov ax, dx
    push ax
    push word 14
    push word 16
    push word C_PIPE
    call FillRect

    mov ax, bx
    add ax, 13
    push ax
    mov ax, dx
    push ax
    push word 1
    push word 16
    push word C_PIPEDK
    call FillRect
    jmp DrawTile_Done

DrawTile_Stair:
    ; Draw stair block
    mov ax, bx
    push ax
    mov ax, dx
    push ax
    push word 16
    push word 16
    push word C_BROWN
    call FillRect

    mov ax, bx
    add ax, 1
    push ax
    mov ax, dx
    add ax, 1
    push ax
    push word 14
    push word 14
    push word C_STAIR
    call FillRect
    jmp DrawTile_Done

DrawTile_Coin:
    ; Draw coin shape
    mov ax, bx
    add ax, 5
    push ax
    mov ax, dx
    add ax, 2
    push ax
    push word 6
    push word 12
    push word C_YELLOW
    call FillRect

    mov ax, bx
    add ax, 4
    push ax
    mov ax, dx
    add ax, 4
    push ax
    push word 8
    push word 8
    push word C_YELLOW
    call FillRect

    mov ax, bx
    add ax, 7
    push ax
    mov ax, dx
    add ax, 4
    push ax
    push word 2
    push word 8
    push word C_ORANGE
    call FillRect
    jmp DrawTile_Done

DrawTile_Flag:
    ; Draw flag pole
    mov ax, bx
    add ax, 7
    push ax
    mov ax, dx
    push ax
    push word 2
    push word 16
    push word C_GREY
    call FillRect

    cmp dx, 32                   ; top of pole has ball and flag
    jne DrawTile_Done

    mov ax, bx
    add ax, 5
    push ax
    mov ax, dx
    push ax
    push word 6
    push word 4
    push word C_KGREEN
    call FillRect

    mov ax, bx
    sub ax, 9
    push ax
    mov ax, dx
    add ax, 4
    push ax
    push word 9
    push word 6
    push word C_WHITE
    call FillRect

DrawTile_Done:
    popa
    pop bp
    ret 6


; Level data
; Legend: . sky   G ground   B brick   ? coin block   M mushroom block
;         [ ] pipe top   { } pipe body   S stair   c coin   F flag pole
xlat_table:
    db '.', TILE_SKY
    db 'G', TILE_GROUND
    db 'B', TILE_BRICK
    db '?', TILE_QCOIN
    db 'M', TILE_QMUSH
    db 'E', TILE_EMPTY
    db '[', TILE_PTL
    db ']', TILE_PTR
    db '{', TILE_PBL
    db '}', TILE_PBR
    db 'S', TILE_STAIR
    db 'c', TILE_COIN
    db 'F', TILE_FLAG
    db 0, 0

level_text:
    db "............................................................"
    db "............................................................"
    db "........................................................F..."
    db "........................................................F..."
    db "........................................................F..."
    db "........................................................F..."
    db "...........?..BMB?B............B?BMB.........cc.....S...F..."
    db "....................cc.................ccc...[]....SS...F..."
    db "......c...................[]ccc..............{}...SSS...F..."
    db "..........................{}.................{}..SSSS...S..."
    db "GGGGGGGGGGGGGGGGGGGG..GGGGGGGGGGGGGGGGG...GGGGGGGGGGGGGGGGGG"
    db "GGGGGGGGGGGGGGGGGGGG..GGGGGGGGGGGGGGGGG...GGGGGGGGGGGGGGGGGG"
