; Module 13: text output using BIOS 8x8 ROM font

; Gets BIOS font table address and saves it
InitFont:
    push ax
    push bx
    push cx
    push dx
    push bp
    push es
    mov ax, 1130h
    mov bh, 3                    ; 8x8 font, characters 0..127
    int 10h                      ; returns ES:BP
    mov [cs:font_seg], es
    mov [cs:font_off], bp
    pop es
    pop bp
    pop dx
    pop cx
    pop bx
    pop ax
    ret



; Copies 8 bytes of one font character into char_buf
; Stack: character code
LoadGlyph:
    push bp
    mov bp, sp
    push ax
    push bx
    push cx
    push si
    push di
    push ds
    push es
    mov bx, [bp+4]
    and bx, 7Fh
    shl bx, 3
    add bx, [font_off]
    mov ax, [font_seg]
    push cs
    pop es                       ; ES = destination segment
    mov ds, ax                   ; DS = font segment
    mov si, bx
    mov di, char_buf
    mov cx, 4
    cld
    rep movsw
    pop es
    pop ds
    pop di
    pop si
    pop cx
    pop bx
    pop ax
    pop bp
    ret 2


; Draws one 8x8 character using set bits only
; Stack: x, y, char, colour
DrawChar:
    push bp
    mov bp, sp
    pusha
    push word [bp+6]
    call LoadGlyph
    mov ax, [bp+8]
    mov di, ax
    shl di, 8
    shl ax, 6
    add di, ax
    add di, [bp+10]              ; DI = y*320 + x
    mov si, char_buf
    mov dx, 8                    ; rows
    mov bl, [bp+4]               ; colour
    cld
DrawChar_Row:
    lodsb
    mov bh, al
    mov cx, 8
    push di
DrawChar_Bit:
    test bh, 80h
    jz DrawChar_Skip
    mov [es:di], bl
DrawChar_Skip:
    shl bh, 1
    inc di
    dec cx
    jnz DrawChar_Bit
    pop di
    add di, SCREEN_W
    dec dx
    jnz DrawChar_Row
    popa
    pop bp
    ret 8


; Draws one character at double size (16x16)
; Stack: x, y, char, colour
DrawCharBig:
    push bp
    mov bp, sp
    pusha
    push word [bp+6]
    call LoadGlyph
    mov si, char_buf
    xor dx, dx                   ; row offset in pixels
    mov cx, 8
    cld
DrawCharBig_Row:
    lodsb
    mov bh, al
    xor bl, bl
DrawCharBig_Bit:
    test bh, 80h
    jz DrawCharBig_Skip
    mov al, bl
    xor ah, ah
    shl ax, 1
    add ax, [bp+10]
    push ax
    mov ax, dx
    add ax, [bp+8]
    push ax
    push word 2
    push word 2
    push word [bp+4]
    call FillRect
DrawCharBig_Skip:
    shl bh, 1
    inc bl
    cmp bl, 8
    jb DrawCharBig_Bit
    add dx, 2
    dec cx
    jnz DrawCharBig_Row
    popa
    pop bp
    ret 8


; Draws a zero-terminated string using 8x8 characters
; Stack: x, y, string pointer, colour
DrawText:
    push bp
    mov bp, sp
    pusha
    mov si, [bp+6]
    mov bx, [bp+10]
DrawText_Next:
    mov al, [si]
    cmp al, 0
    je DrawText_Done
    xor ah, ah
    push bx
    push word [bp+8]
    push ax
    push word [bp+4]
    call DrawChar
    add bx, 8
    inc si
    jmp DrawText_Next
DrawText_Done:
    popa
    pop bp
    ret 8


; Draws a zero-terminated string using 16x16 characters
; Stack: x, y, string pointer, colour
DrawTextBig:
    push bp
    mov bp, sp
    pusha
    mov si, [bp+6]
    mov bx, [bp+10]
DrawTextBig_Next:
    mov al, [si]
    cmp al, 0
    je DrawTextBig_Done
    xor ah, ah
    push bx
    push word [bp+8]
    push ax
    push word [bp+4]
    call DrawCharBig
    add bx, 16
    inc si
    jmp DrawTextBig_Next
DrawTextBig_Done:
    popa
    pop bp
    ret 8


; Draws a 32-bit value (hi:lo) as a zero-padded decimal number
; Repeated division by 10 stores remainders on stack in reverse order
; Stack: x, y, lo, hi, digits, colour
DrawNumber:
    push bp
    mov bp, sp
    pusha
    mov si, [bp+6]               ; digit count
    mov cx, si
    mov bx, 10
DrawNumber_Divide:
    mov ax, [bp+8]               ; high word
    xor dx, dx
    div bx
    mov [bp+8], ax
    mov ax, [bp+10]              ; low word
    div bx
    mov [bp+10], ax
    push dx                      ; save next digit
    dec cx
    jnz DrawNumber_Divide
    mov bx, [bp+14]              ; x
    mov cx, si
DrawNumber_Print:
    pop ax
    add al, '0'
    xor ah, ah
    push bx
    push word [bp+12]
    push ax
    push word [bp+4]
    call DrawChar
    add bx, 8
    dec cx
    jnz DrawNumber_Print
    popa
    pop bp
    ret 12