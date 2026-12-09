; Module 2: Video mode helpers, palette, PutPixel and FillRect

; Loads project colours into VGA palette using ports 3C8h and 3C9h
; Preserves all registers
SetPalette:
    pusha
    mov dx, 3C8h
    xor al, al
    out dx, al                 ; Start at colour index 0
    inc dx                     ; DX = 3C9h data port
    mov si, pal_data
    mov cx, PAL_COUNT*3        ; Total RGB values
    cld                        ; Move forward through memory

SetPalette_Loop:
    lodsb                      ; Load next palette value
    out dx, al                 ; Send colour value to VGA
    dec cx
    jnz SetPalette_Loop
    popa
    ret

; Draws one pixel at given x and y position
; Checks screen boundaries before drawing
; Stack: x, y, colour
PutPixel:
    push bp
    mov bp, sp
    pusha
    mov bx, [bp+8]             ; Get x position
    mov ax, [bp+6]             ; Get y position
    cmp bx, 0
    jl PutPixel_Done
    cmp bx, SCREEN_W
    jge PutPixel_Done
    cmp ax, 0
    jl PutPixel_Done
    cmp ax, SCREEN_H
    jge PutPixel_Done
    mov di, ax
    shl di, 8                  ; Calculate y*256
    shl ax, 6                  ; Calculate y*64
    add di, ax
    add di, bx                 ; DI = y*320 + x
    mov al, [bp+4]             ; Get pixel colour
    mov [es:di], al            ; Draw pixel in frame buffer

PutPixel_Done:
    popa
    pop bp
    ret 6

; Fills a rectangle with given colour
; Checks screen boundaries on all four sides
; Stack: x, y, width, height, colour
FillRect:
    push bp
    mov bp, sp
    pusha
    mov si, [bp+12]            ; Get x position
    mov bx, [bp+10]            ; Get y position
    mov cx, [bp+8]             ; Get width
    mov dx, [bp+6]             ; Get height
    cmp si, 0
    jge FillRect_XOK
    add cx, si                 ; Reduce width if x is negative
    xor si, si

FillRect_XOK:
    mov ax, si
    add ax, cx
    cmp ax, SCREEN_W
    jle FillRect_WOK
    mov cx, SCREEN_W
    sub cx, si

FillRect_WOK:
    cmp cx, 0
    jle FillRect_Done
    cmp bx, 0
    jge FillRect_YOK
    add dx, bx                 ; Reduce height if y is negative
    xor bx, bx

FillRect_YOK:
    mov ax, bx
    add ax, dx
    cmp ax, SCREEN_H
    jle FillRect_HOK
    mov dx, SCREEN_H
    sub dx, bx

FillRect_HOK:
    cmp dx, 0
    jle FillRect_Done
    mov ax, bx
    mov di, ax
    shl di, 8
    shl ax, 6
    add di, ax
    add di, si                 ; DI = y*320 + x
    mov al, [bp+4]             ; Get rectangle colour
    cld                        ; Move forward through memory

FillRect_Row:
    push di
    push cx
    rep stosb                  ; Fill one row with colour
    pop cx
    pop di
    add di, SCREEN_W           ; Move to next row
    dec dx
    jnz FillRect_Row

FillRect_Done:
    popa
    pop bp
    ret 10

; Clears entire frame buffer with one colour
; Uses REP STOSW to fill 32000 words
; Stack: colour
ClearAll:
    push bp
    mov bp, sp
    pusha
    mov al, [bp+4]             ; Get colour
    mov ah, al                 ; Repeat colour in both bytes
    xor di, di                 ; Start at beginning of buffer
    mov cx, 32000
    cld
    rep stosw                  ; Fill entire frame buffer
    popa
    pop bp
    ret 2

; Palette data containing 23 colours in RGB format
; Each colour has red, green and blue values
pal_data:
    db  0,  0,  0      ; 0  black (transparent in sprites)
    db 23, 37, 63      ; 1  sky
    db 50, 26,  5      ; 2  dirt
    db  0, 42,  0      ; 3  grass
    db 48, 18,  0      ; 4  brick
    db 56, 44, 36      ; 5  mortar
    db 63, 42,  8      ; 6  question block orange
    db 40, 20,  0      ; 7  question block dark
    db  0, 50,  8      ; 8  pipe
    db  0, 26,  0      ; 9  pipe dark
    db 52, 38, 18      ; 10 stair
    db 58,  8,  4      ; 11 mario red
    db 63, 48, 32      ; 12 skin
    db  8, 16, 60      ; 13 overalls blue
    db 34, 16,  0      ; 14 brown
    db 63, 63, 63      ; 15 white
    db 63, 58,  8      ; 16 yellow
    db 40, 20,  6      ; 17 goomba
    db  8, 46,  8      ; 18 koopa green
    db 32, 32, 32      ; 19 grey
    db 40,  0,  0      ; 20 dark red
    db 36, 26, 10      ; 21 empty block
    db  2,  2,  2      ; 22 near black
