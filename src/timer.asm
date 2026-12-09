; Module 8: timer interrupt and game clock ticks

; Saves old timer interrupt, installs TimerISR and sets PIT to 30 Hz
InstallTimer:
    push ax
    push bx
    push dx
    push es
    mov ax, 3508h
    int 21h                      ; Get old INT 08h address
    mov [old_int08], bx
    mov [old_int08+2], es
    cli                          ; Disable interrupts during setup
    mov dx, TimerISR
    mov ax, 2508h
    int 21h                      ; Install our timer handler
    mov al, 36h                  ; Set channel 0 to mode 3
    out 43h, al
    mov ax, PIT_DIVISOR
    out 40h, al                  ; Send divisor low byte
    mov al, ah
    out 40h, al                  ; Send divisor high byte
    sti                          ; Enable interrupts
    pop es
    pop dx
    pop bx
    pop ax
    ret

; Restores PIT to 18.2 Hz and restores old timer interrupt
RestoreTimer:
    push ax
    push dx
    push ds
    cli                          ; Disable interrupts during restore
    mov al, 36h
    out 43h, al
    xor al, al
    out 40h, al                  ; Send divisor low byte
    out 40h, al                  ; Send divisor high byte
    lds dx, [cs:old_int08]       ; Load old interrupt address
    mov ax, 2508h
    int 21h                      ; Restore old INT 08h handler
    sti                          ; Enable interrupts
    pop ds
    pop dx
    pop ax
    ret

; Handles timer hardware interrupt
; Counts 30 Hz ticks and chains to old handler at BIOS clock rate
TimerISR:
    push ax
    push ds
    push cs
    pop ds                       ; DS points to our data
    inc word [tick_count]        ; Count each timer tick
    add word [tick_acc], 91
    cmp word [tick_acc], 150
    jb TimerISR_Ours
    sub word [tick_acc], 150
    pop ds
    pop ax
    jmp far [cs:old_int08]       ; Chain to old handler

TimerISR_Ours:
    mov al, 20h
    out 20h, al                  ; Send end of interrupt signal
    pop ds
    pop ax
    iret

; Waits until timer tick counter changes
; Stores elapsed ticks in tick_delta, with a maximum of 6
WaitTick:
    push ax

WaitTick_Loop:
    mov ax, [tick_count]
    cmp ax, [last_tick]
    je WaitTick_Loop             ; Keep waiting if no new tick
    sub ax, [last_tick]          ; Calculate elapsed ticks
    cmp ax, 6
    jbe WaitTick_Ok
    mov ax, 6                    ; Limit elapsed ticks to 6

WaitTick_Ok:
    mov [tick_delta], ax
    mov ax, [tick_count]
    mov [last_tick], ax          ; Save current tick count
    pop ax
    ret