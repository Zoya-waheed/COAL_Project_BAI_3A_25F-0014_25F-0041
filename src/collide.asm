; Module 10: collision detection and collision helpers

; Checks whether a pixel position belongs to a solid tile
; Returns AX = 1 if solid, otherwise AX = 0
IsSolid:
    push bp
    mov bp, sp

    push word [bp+6]
    push word [bp+4]
    call GetTile

    cmp ax, TILE_GROUND
    jb IsSolid_No
    cmp ax, TILE_STAIR
    ja IsSolid_No

    mov ax, 1
    pop bp
    ret 4

IsSolid_No:
    xor ax, ax
    pop bp
    ret 4


; Checks whether two rectangles overlap
; Returns AX = 1 if they overlap, otherwise AX = 0
RectOverlap:
    push bp
    mov bp, sp

    ; Check horizontal overlap
    mov ax, [bp+10]
    add ax, [bp+6]
    cmp [bp+18], ax
    jge RectOverlap_No

    mov ax, [bp+18]
    add ax, [bp+14]
    cmp [bp+10], ax
    jge RectOverlap_No

    ; Check vertical overlap
    mov ax, [bp+8]
    add ax, [bp+4]
    cmp [bp+16], ax
    jge RectOverlap_No

    mov ax, [bp+16]
    add ax, [bp+12]
    cmp [bp+8], ax
    jge RectOverlap_No

    mov ax, 1
    pop bp
    ret 16

RectOverlap_No:
    xor ax, ax
    pop bp
    ret 16


; Checks tiles along Mario's height at one x position
; Tests feet, head and middle position for Super Mario
; Returns AX = 1 if any position is solid
SolidColumn:
    push bp
    mov bp, sp
    push bx

    ; Check position just above feet
    mov bx, [hero_y]
    dec bx
    push word [bp+4]
    push bx
    call IsSolid
    cmp ax, 0
    jne SolidColumn_Yes

    ; Check head position
    mov bx, [hero_y]
    sub bx, [hero_h]
    push word [bp+4]
    push bx
    call IsSolid
    cmp ax, 0
    jne SolidColumn_Yes

    ; Check middle position only for Super Mario
    cmp word [hero_h], 32
    jne SolidColumn_No

    mov bx, [hero_y]
    sub bx, 16
    push word [bp+4]
    push bx
    call IsSolid
    cmp ax, 0
    jne SolidColumn_Yes

SolidColumn_No:
    xor ax, ax
    jmp SolidColumn_Out

SolidColumn_Yes:
    mov ax, 1

SolidColumn_Out:
    pop bx
    pop bp
    ret 2


; Pushes Mario out of a wall after horizontal movement
; Stops horizontal movement when a collision is detected
HeroWallCheck:
    push ax

    mov ax, [hero_vx]
    cmp ax, 0
    je HeroWallCheck_Done
    jl HeroWallCheck_Left

    ; Check right side of Mario
    mov ax, [hero_x]
    add ax, HB_RIGHT
    push ax
    call SolidColumn
    cmp ax, 0
    je HeroWallCheck_Done

    ; Move Mario just before wall
    mov ax, [hero_x]
    add ax, HB_RIGHT
    and ax, 0FFF0h
    sub ax, HB_RIGHT+1
    jmp HeroWallCheck_Snap

HeroWallCheck_Left:
    ; Check left side of Mario
    mov ax, [hero_x]
    add ax, HB_LEFT
    push ax
    call SolidColumn
    cmp ax, 0
    je HeroWallCheck_Done

    ; Move Mario just after wall
    mov ax, [hero_x]
    add ax, HB_LEFT
    and ax, 0FFF0h
    add ax, TILE_SIZE
    sub ax, HB_LEFT

HeroWallCheck_Snap:
    mov [hero_x], ax
    mov word [hero_xf], 0
    mov word [hero_vx], 0

HeroWallCheck_Done:
    pop ax
    ret


; Checks tiles along Mario's height for a flag pole
; Samples positions every 8 pixels from feet to head
; Returns AX = 1 if a flag tile is found
FlagColumn:
    push bp
    mov bp, sp
    push bx
    push dx

    mov bx, [hero_y]
    dec bx

    mov dx, [hero_y]
    sub dx, [hero_h]

FlagColumn_Loop:
    push word [bp+4]
    push bx
    call GetTile

    cmp ax, TILE_FLAG
    je FlagColumn_Yes

    sub bx, 8
    cmp bx, dx
    jge FlagColumn_Loop

    ; Check head position separately
    push word [bp+4]
    push dx
    call GetTile

    cmp ax, TILE_FLAG
    je FlagColumn_Yes

    xor ax, ax
    jmp FlagColumn_Out

FlagColumn_Yes:
    mov ax, 1

FlagColumn_Out:
    pop dx
    pop bx
    pop bp
    ret 2


; Checks whether Mario has touched a flag pole
; Saves flag_row with map row at contact
CheckFlag:
    push bx

    mov bx, HB_LEFT

CheckFlag_Try:
    mov ax, [hero_x]
    add ax, bx
    push ax
    call FlagColumn

    cmp ax, 0
    jne CheckFlag_Hit

    cmp bx, HB_LEFT
    jne CheckFlag_NotLeft

    mov bx, HB_RIGHT
    jmp CheckFlag_Try

CheckFlag_NotLeft:
    cmp bx, HB_RIGHT
    jne CheckFlag_None

    mov bx, HB_RIGHT+3
    jmp CheckFlag_Try

CheckFlag_Hit:
    mov ax, [hero_y]
    dec ax
    shr ax, 4
    mov [flag_row], ax

    mov ax, 1
    pop bx
    ret

CheckFlag_None:
    xor ax, ax
    pop bx
    ret