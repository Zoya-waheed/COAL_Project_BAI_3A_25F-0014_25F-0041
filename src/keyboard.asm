; Module 7: keyboard interrupt handler

; Saves old keyboard interrupt and installs our handler
InstallKeyboard:
    push ax
    push bx
    push dx
    push es
    mov ax, 3509h
    int 21h                      ; Get old INT 09h address
    mov [old_int09], bx
    mov [old_int09+2], es
    mov dx, KeyISR
    mov ax, 2509h
    int 21h                      ; Install our keyboard handler
    pop es
    pop dx
    pop bx
    pop ax
    ret

; Restores old keyboard interrupt handler
RestoreKeyboard:
    push ax
    push dx
    push ds
    lds dx, [cs:old_int09]       ; Load old interrupt address
    mov ax, 2509h
    int 21h                      ; Restore old INT 09h handler
    pop ds
    pop dx
    pop ax
    ret

; Handles keyboard hardware interrupt
; Reads scan code and updates key states
KeyISR:
    push ax
    push bx
    push ds
    push cs
    pop ds                       ; DS points to our data
    in al, 60h                   ; Read keyboard scan code
    mov ah, al                   ; Keep scan code in AH
    in al, 61h                   ; Read keyboard controller status
    mov bl, al
    or al, 80h
    out 61h, al                  ; Acknowledge keyboard controller
    mov al, bl
    out 61h, al                  ; Restore controller status
    mov al, ah                   ; Restore scan code
    cmp al, 0E0h
    je KeyISR_EOI                ; Ignore extended key prefix
    cmp al, 0E1h
    je KeyISR_EOI                ; Ignore extended key prefix
    mov bl, al
    and bl, 7Fh                  ; Remove release bit
    xor bh, bh                   ; Clear upper byte of index
    test al, 80h                 ; Check if key was released
    jnz KeyISR_Release
    cmp byte [key_table+bx], 0
    jne KeyISR_EOI               ; Ignore repeated key press
    mov byte [key_table+bx], 1   ; Mark key as held
    mov byte [key_new+bx], 1     ; Mark new key press
    jmp KeyISR_EOI

KeyISR_Release:
    mov byte [key_table+bx], 0   ; Mark key as released

KeyISR_EOI:
    mov al, 20h
    out 20h, al                  ; Send end of interrupt signal
    pop ds
    pop bx
    pop ax
    iret

; Checks whether a key was pressed since last call
; Returns AX = 1 if pressed, otherwise AX = 0
ConsumeKey:
    push bp
    mov bp, sp
    push bx
    mov bx, [bp+4]               ; Get scan code
    xor ax, ax
    cmp byte [key_new+bx], 0
    je ConsumeKey_Out
    mov byte [key_new+bx], 0     ; Clear pending key press
    mov ax, 1                    ; Return 1 for new key press

ConsumeKey_Out:
    pop bx
    pop bp
    ret 2

; Clears all held and pending key states
ClearKeys:
    pusha
    push es
    push cs
    pop es                       ; ES points to our data
    mov di, key_table
    mov cx, 128                  ; Clear 256 bytes in total
    xor ax, ax
    cld
    rep stosw                    ; Clear key_table and key_new
    pop es
    popa
    ret