; Module 5: off-screen frame buffer and block operations

; Allocates memory for frame buffer
; Sets carry flag if DOS memory allocation fails
InitFrameBuffer:
    push ax
    push bx
    push es

    push cs
    pop es                       ; ES = our PSP segment

    mov bx, 1000h                ; Keep 64 KB
    mov ah, 4Ah
    int 21h
    jc InitFrameBuffer_Fail

    mov bx, FB_PARAS
    mov ah, 48h
    int 21h
    jc InitFrameBuffer_Fail

    mov [fb_seg], ax             ; Save allocated segment
    clc                          ; Success
    jmp InitFrameBuffer_Done

InitFrameBuffer_Fail:
    stc                          ; Failure

InitFrameBuffer_Done:
    pop es
    pop bx
    pop ax
    ret

; Clears frame buffer for a new frame
; HUD and bottom 8 rows are black, play area uses sky colour
ClearFrame:
    pusha
    xor di, di                   ; Start at beginning of buffer
    cld                          ; Move forward through memory
    xor ax, ax
    mov cx, 2560                 ; 16 rows of HUD
    rep stosw                    ; Fill HUD with black
    mov ax, (C_SKY << 8) | C_SKY
    mov cx, 28160                ; 176 rows of play area
    rep stosw                    ; Fill play area with sky colour
    xor ax, ax
    mov cx, 1280                 ; Last 8 rows
    rep stosw                    ; Fill bottom rows with black
    popa
    ret

; Copies complete frame buffer to video memory
; Restores DS and ES after copying
CopyFrame:
    pusha
    push ds
    push es
    mov ax, [fb_seg]
    mov ds, ax                   ; DS points to frame buffer
    mov ax, VIDEO_SEG
    mov es, ax                   ; ES points to video memory
    xor si, si                   ; Start at buffer beginning
    xor di, di                   ; Start at video memory beginning
    mov cx, 32000                ; Copy 32000 words
    cld                          ; Move forward through memory
    rep movsw                   ; Copy frame buffer to video memory
    pop es
    pop ds
    popa
    ret