; Module 1: .COM skeleton, mode 13h and clean exit

cpu 286
bits 16
org 100h

start:
    ; Switch to VGA mode 13h
    mov ax, 0013h
    int 10h

    ; Wait for a key press
    mov ah, 0
    int 16h

    ; Return to text mode
    mov ax, 0003h
    int 10h

    ; Exit to DOS
    mov ax, 4C00h
    int 21h
