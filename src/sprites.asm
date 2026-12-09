; Module 4: original 16x16 sprites and DrawSprite

; Draws a 16x16 sprite at given screen position
; Supports horizontal mirroring and blinking
; Clips pixels that fall outside the screen
DrawSprite:
    push bp
    mov bp, sp
    pusha
    mov ax, [bp+10]
    mov [spr_x], ax
    mov ax, [bp+8]
    mov [spr_y], ax
    mov si, [bp+6]
    mov ax, [bp+4]
    mov [spr_flags], ax
    test al, 2
    jz DrawSprite_Go
    test byte [frame_count], 2
    jnz DrawSprite_Exit

DrawSprite_Go:
    mov word [spr_row], 0
    cld

DrawSprite_Row:
    mov ax, [spr_y]
    add ax, [spr_row]
    cmp ax, 0
    jl DrawSprite_NextRow
    cmp ax, SCREEN_H
    jge DrawSprite_NextRow
    mov di, ax
    shl di, 8
    shl ax, 6
    add di, ax
    mov [spr_rowbase], di
    xor cx, cx

DrawSprite_Col:
    mov bx, cx
    test byte [spr_flags], 1
    jz DrawSprite_NoMirror
    mov bx, 15
    sub bx, cx

DrawSprite_NoMirror:
    mov al, [si+bx]
    cmp al, '.'
    je DrawSprite_NextCol
    xor ah, ah
    mov bx, ax
    mov al, [chr_color+bx]
    mov dx, [spr_x]
    add dx, cx
    cmp dx, 0
    jl DrawSprite_NextCol
    cmp dx, SCREEN_W
    jge DrawSprite_NextCol
    mov di, [spr_rowbase]
    add di, dx
    mov [es:di], al

DrawSprite_NextCol:
    inc cx
    cmp cx, 16
    jb DrawSprite_Col

DrawSprite_NextRow:
    add si, 16
    inc word [spr_row]
    cmp word [spr_row], 16
    jb DrawSprite_Row

DrawSprite_Exit:
    popa
    pop bp
    ret 8

; Converts sprite letters into palette colours
; Indexed by ASCII character code
chr_color:
    times 65 db 0
    ;  A  B  C  D  E  F  G  H  I  J  K  L  M  N  O  P  Q  R  S  T  U  V  W  X  Y  Z
    db 0,13, 0,20,19, 0,17, 7, 0, 0,18, 0, 5,14, 6, 8, 9,11,12,10, 4, 0,15,22,16,21

; Sprite addresses used by DrawHero
small_poses   dw spr_small_stand, spr_small_run, spr_small_jump
super_bots    dw spr_super_bot_stand, spr_super_bot_run, spr_super_bot_run

; Small Mario sprites
spr_small_stand:
    db "................"
    db ".....RRRRR......"
    db "....RRRRRRRRR..."
    db "....NNNSSNS....."
    db "...NSNSSSNSSS..."
    db "...NSNNSSSNSSS.."
    db "...NNSSSSNNNN..."
    db ".....SSSSSSS...."
    db "....RRBRRRB....."
    db "...RRRBRRBRRR..."
    db "..RRRRBBBBRRRR.."
    db "..SSRBYBBYBRSS.."
    db "..SSSBBBBBBSSS.."
    db "..SSBBBBBBBBSS.."
    db "....BBB..BBB...."
    db "...NNN....NNN..."

spr_small_run:
    db "................"
    db ".....RRRRR......"
    db "....RRRRRRRRR..."
    db "....NNNSSNS....."
    db "...NSNSSSNSSS..."
    db "...NSNNSSSNSSS.."
    db "...NNSSSSNNNN..."
    db ".....SSSSSSS...."
    db "....RRBRRRB....."
    db "...RRRBRRBRRR..."
    db "..RRRRBBBBRRRR.."
    db "..SSRBYBBYBRSS.."
    db "..SSSBBBBBBSSS.."
    db "..SSBBBBBBBBSS.."
    db "..BBBB....BBB..."
    db "..NNN......NNN.."

spr_small_jump:
    db "................"
    db ".....RRRRR..SS.."
    db "....RRRRRRRRRSS."
    db "....NNNSSNS..SS."
    db "...NSNSSSNSSS..."
    db "...NSNNSSSNSSS.."
    db "...NNSSSSNNNN..."
    db ".....SSSSSSS...."
    db "....RRBRRRBRRR.."
    db "..RRRRBRRBRRRR.."
    db ".SSRRBBBBBBRRSS."
    db ".SS.RBYBBYBR.SS."
    db "....BBBBBBBB...."
    db "...BBBB..BBBB..."
    db "..NNNB....BNNN.."
    db "..NNN......NNN.."

; Super Mario top half
spr_super_top:
    db "................"
    db ".....RRRRR......"
    db "....RRRRRRRRR..."
    db "....NNNSSNS....."
    db "...NSNSSSNSSS..."
    db "...NSNNSSSNSSS.."
    db "...NNSSSSNNNN..."
    db ".....SSSSSSS...."
    db "....RRRRBRRR...."
    db "...RRRRRBRRRR..."
    db "..RRRRRRBRRRRR.."
    db "..SSRRRBBRRRSS.."
    db "..SSSBBBBBBSSS.."
    db "..SSBBYBBYBBSS.."
    db "....BBBBBBBB...."
    db "...BBBBBBBBBB..."

; Super Mario standing bottom half
spr_super_bot_stand:
    db "...BBBBBBBBBB..."
    db "...BBBBBBBBBB..."
    db "...BBBB..BBBB..."
    db "...BBBB..BBBB..."
    db "...BBBB..BBBB..."
    db "...BBBB..BBBB..."
    db "...BBBB..BBBB..."
    db "...BBBB..BBBB..."
    db "...BBBB..BBBB..."
    db "...BBBB..BBBB..."
    db "...BBBB..BBBB..."
    db "...BBBB..BBBB..."
    db "..NNNNN..NNNNN.."
    db "..NNNNN..NNNNN.."
    db "..NNNNN..NNNNN.."
    db "..NNNNN..NNNNN.."

; Super Mario running bottom half
spr_super_bot_run:
    db "...BBBBBBBBBB..."
    db "...BBBBBBBBBB..."
    db "..BBBB....BBBB.."
    db "..BBBB....BBBB.."
    db "..BBBB....BBBB.."
    db "..BBBB....BBBB.."
    db "..BBBB....BBBB.."
    db "..BBBB....BBBB.."
    db "..BBBB....BBBB.."
    db "..BBBB....BBBB.."
    db "..BBBB....BBBB.."
    db "..BBBB....BBBB.."
    db ".NNNNN.....NNNN."
    db ".NNNNN.....NNNN."
    db ".NNNNN.....NNNN."
    db ".NNNNN.....NNNN."

; Goomba sprites
spr_goomba:
    db "................"
    db ".....GGGGGG....."
    db "...GGGGGGGGGG..."
    db "..GGGGGGGGGGGG.."
    db ".GGGGGGGGGGGGGG."
    db ".GWWWGGGGGGWWWG."
    db ".GWXWGGGGGGWXWG."
    db ".GGGGGGGGGGGGGG."
    db ".GGGGGGGGGGGGGG."
    db "..GGGGGGGGGGGG.."
    db "...GGGGGGGGGG..."
    db "....SSSSSSSS...."
    db "....SSSSSSSS...."
    db "...SSSSSSSSSS..."
    db "..XXXX....XXXX.."
    db "..XXXX....XXXX.."

spr_goomba_flat:
    db "................"
    db "................"
    db "................"
    db "................"
    db "................"
    db "................"
    db "................"
    db "................"
    db "................"
    db "................"
    db "....GGGGGGGG...."
    db "..GGGGGGGGGGGG.."
    db ".GGWXGGGGGGXWGG."
    db ".GGGGGGGGGGGGGG."
    db "..SSSSSSSSSSSS.."
    db "..XXXXXXXXXXXX.."

; Koopa and shell sprites
spr_koopa:
    db ".......SSS......"
    db "......SSSSS....."
    db "......SSXSS....."
    db "......SSSSSS...."
    db ".....KKKKKKK...."
    db "....KKKYKKKKK..."
    db "...KKYKKKYKKKK.."
    db "...KKKKKKKKKKK.."
    db "...KYKKKKKYKK..."
    db "...KKKKKKKKKK..."
    db "....KKKKKKKK...."
    db "....WWWWWWWW...."
    db "....WWWWWWWW...."
    db "....SSS..SSS...."
    db "...SSSS..SSSS..."
    db "...SSSS..SSSS..."

spr_shell:
    db "................"
    db "................"
    db "................"
    db "................"
    db "................"
    db "................"
    db "................"
    db "....KKKKKKKK...."
    db "..KKKKKKKKKKKK.."
    db ".KKYKKKKKKKYKKK."
    db ".KKKKKKKKKKKKKK."
    db ".KKYKKKKKKKYKKK."
    db ".KKKKKKKKKKKKKK."
    db "..WWWWWWWWWWWW.."
    db "..WWWWWWWWWWWW.."
    db "...XXXXXXXXXX..."

; Mushroom sprite
spr_mushroom:
    db "................"
    db "................"
    db "................"
    db "................"
    db "................"
    db ".....RRRRRR....."
    db "...RRRWWRRRRR..."
    db "..RRWWWWRRRWWR.."
    db ".RRRWWWWRRRWWWR."
    db ".RRRRWWRRRRWWRR."
    db ".RRRRRRRRRRRRRR."
    db ".RRRRRRRRRRRRRR."
    db "..SSSSSSSSSSSS.."
    db "...SSXSSSSXSS..."
    db "...SSSSSSSSSS..."
    db "....SSSSSSSS...."
