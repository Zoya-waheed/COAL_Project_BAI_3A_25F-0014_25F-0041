; Module 2: palette, PutPixel, FillRect and colour test screen

cpu 286
bits 16
org 100h

start:
    jmp main

%include "constants.inc"
%include "video.asm"

main:
    mov ax, 0013h
    int 10h
    call SetPalette

    ; Draw directly into video memory for this test
    mov ax, VIDEO_SEG
    mov es, ax
    xor si, si

; Draw one colour bar for each palette entry
main_Bars:
    mov bx, si
    shl bx, 3
    add bx, si

    mov ax, bx
    push ax
    push word 20
    push word 9
    push word 100
    push si
    call FillRect

    inc si
    cmp si, PAL_COUNT
    jb main_Bars

    ; Test rectangles partly outside screen
    push word -10
    push word 150
    push word 40
    push word 30
    push word C_WHITE
    call FillRect

    push word 300
    push word 180
    push word 40
    push word 40
    push word C_YELLOW
    call FillRect

    ; Test one pixel
    push word 5
    push word 5
    push word C_WHITE
    call PutPixel

    ; Wait for a key press
    mov ah, 0
    int 16h

    ; Return to text mode
    mov ax, 0003h
    int 10h

    ; Exit to DOS
    mov ax, 4C00h
    int 21h