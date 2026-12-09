; Module 1: main program and game loop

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
%include "hero.asm"
%include "collide.asm"
%include "enemies.asm"
%include "blocks.asm"
%include "score.asm"
%include "sequences.asm"
%include "screens.asm"


; Sets up game systems, runs game loop and restores settings before exit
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
    call NewGame

    mov word [game_state], ST_TITLE
    call InstallKeyboard
    call InstallTimer

main_Frame:
    mov es, [fb_seg]
    call WaitTick
    inc word [frame_count]

    mov bx, [game_state]
    cmp bx, ST_EXIT
    je main_Quit

    shl bx, 1
    call word [state_table+bx]
    call CopyFrame
    jmp main_Frame

main_Quit:
    call RestoreTimer
    call RestoreKeyboard

    push cs
    pop es
    mov ax, 0003h
    int 10h

    mov ax, 4C00h
    int 21h

main_NoMemory:
    mov dx, msg_nomem
    mov ah, 9
    int 21h

    mov ax, 4C01h
    int 21h


msg_nomem db 'Not enough memory for the frame buffer.', 13, 10, '$'

%include "data.inc"
