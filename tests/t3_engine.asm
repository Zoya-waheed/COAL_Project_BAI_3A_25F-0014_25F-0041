; Module 3-8: map, sprites, camera, frame buffer, keyboard and timer test

cpu 286
bits 16
org 100h

start:
    jmp main

%include "constants.inc"
%include "video.asm"
%include "text.asm"
%include "map.asm"
%include "sprites.asm"
%include "framebuf.asm"
%include "camera.asm"
%include "keyboard.asm"
%include "timer.asm"

main:
    cld
    push cs
    pop es
    call InitFrameBuffer
    jc main_NoMemory

    mov ax, 0013h
    int 10h
    call SetPalette
    call InitFont
    call LoadLevel
    call ClearKeys
    mov word [hero_x], START_X
    call InstallKeyboard
    call InstallTimer

main_Frame:
    mov es, [fb_seg]
    call WaitTick
    inc word [frame_count]

    ; Move 2 pixels per frame, or 4 with Left Shift
    mov ax, 2
    cmp byte [key_table+SC_LSHIFT], 0
    je main_CheckRight
    mov ax, 4

main_CheckRight:
    cmp byte [key_table+SC_RIGHT], 0
    je main_CheckLeft
    add [hero_x], ax
    mov word [hero_face], 0

main_CheckLeft:
    cmp byte [key_table+SC_LEFT], 0
    je main_Draw
    sub [hero_x], ax
    mov word [hero_face], 1

main_Draw:
    call UpdateCamera
    call ClearFrame
    call DrawMap

    mov ax, [hero_x]
    sub ax, [camera_x]
    push ax
    push word GROUND_Y-16
    push word spr_small_stand
    push word [hero_face]
    call DrawSprite

    call CopyFrame

    push word SC_ESC
    call ConsumeKey
    cmp ax, 0
    je main_Frame

    call RestoreTimer
    call RestoreKeyboard

    push cs
    pop es
    mov ax, 0003h
    int 10h

    mov ax, 4C00h
    int 21h

main_NoMemory:
    mov ax, 4C01h
    int 21h

%include "data.inc"