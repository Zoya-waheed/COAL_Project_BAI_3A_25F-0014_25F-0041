; Module 13: score, coins, lives and clock

; Adds points to score using 32-bit addition
; Keeps maximum score at 999,999
AddScore:
    push bp
    mov bp, sp
    push ax
    mov ax, [bp+6]              ; Get low word of points
    add [score_lo], ax          ; Add low word to score
    mov ax, [bp+4]              ; Get high word of points
    adc [score_hi], ax          ; Add high word with carry
    cmp word [score_hi], 0Fh
    ja AddScore_Clamp           ; Clamp if score is above limit
    jb AddScore_Ok              ; Continue if score is below limit
    cmp word [score_lo], 423Fh
    jbe AddScore_Ok             ; Continue if score is within limit

AddScore_Clamp:
    mov word [score_hi], 0Fh    ; Set maximum high word
    mov word [score_lo], 423Fh  ; Set maximum low word

AddScore_Ok:
    pop ax
    pop bp
    ret 4

; Increases lives by one, with a maximum of 99
AddLife:
    cmp word [lives], 99
    jae AddLife_Done            ; Do not increase if already at 99
    inc word [lives]            ; Increase lives

AddLife_Done:
    ret

; Increases coin count by one
; Gives an extra life after 100 coins
AddCoin:
    inc word [coins]            ; Increase coin count
    cmp word [coins], 100
    jb AddCoin_Done             ; Continue if coins are below 100
    mov word [coins], 0         ; Reset coin count
    call AddLife                ; Give one extra life

AddCoin_Done:
    ret

; Adds points for consecutive enemy stomps
; Gives an extra life after 10 stomps
AddStompPoints:
    push ax
    push bx
    mov bx, [stomp_chain]       ; Get current stomp count
    cmp bx, 10
    jae AddStompPoints_OneUp    ; Give a life after 10 stomps
    shl bx, 1                   ; Convert table index into byte offset
    push word [stomp_table+bx]  ; Push points from stomp table
    push word 0                 ; Push high word of points
    call AddScore               ; Add stomp points to score
    jmp AddStompPoints_Inc

AddStompPoints_OneUp:
    call AddLife                ; Give an extra life

AddStompPoints_Inc:
    cmp word [stomp_chain], 255
    jae AddStompPoints_Done     ; Stop increasing at 255
    inc word [stomp_chain]      ; Increase stomp count

AddStompPoints_Done:
    pop bx
    pop ax
    ret

; Updates remaining time using timer ticks
; Subtracts one time unit for every 30 ticks
UpdateClock:
    push ax
    mov ax, [tick_delta]        ; Get elapsed timer ticks
    add [clock_acc], ax         ; Add ticks to clock accumulator

UpdateClock_Again:
    cmp word [clock_acc], 30
    jb UpdateClock_Done         ; Wait until 30 ticks have passed
    sub word [clock_acc], 30    ; Remove 30 ticks
    cmp word [time_left], 0
    je UpdateClock_Again        ; Keep processing ticks if time is zero
    dec word [time_left]        ; Decrease remaining time
    jmp UpdateClock_Again

UpdateClock_Done:
    pop ax
    ret

; Updates invulnerability and coin pop-up timers
UpdateTimers:
    cmp word [invuln_timer], 0
    je UpdateTimers_NoPop       ; Skip if invulnerability timer is zero
    dec word [invuln_timer]     ; Decrease invulnerability timer

UpdateTimers_NoPop:
    cmp word [pop_t], 0
    je UpdateTimers_Done        ; Skip if pop-up timer is zero
    dec word [pop_t]            ; Decrease coin pop-up timer

UpdateTimers_Done:
    ret

; Points awarded for consecutive stomps
stomp_table:
    dw 100, 200, 400, 500, 800, 1000, 2000, 4000, 5000, 8000