; Module 1: all game variables and data storage

; System variables (Partner A)
old_int08     dd 0
old_int09     dd 0
tick_count    dw 0
tick_acc      dw 0
last_tick     dw 0
tick_delta    dw 0
frame_count   dw 0
fb_seg        dw 0
font_seg      dw 0
font_off      dw 0
char_buf      times 8 db 0
key_table     times 128 db 0
key_new       times 128 db 0
game_state    dw ST_TITLE
state_timer   dw 0
menu_sel      dw 0
camera_x      dw 0
map_off       dw 0
map_sx        dw 0
spr_x         dw 0
spr_y         dw 0
spr_flags     dw 0
spr_row       dw 0
spr_rowbase   dw 0

; Hero variables (Partner B)
hero_x        dw 0               ; world x, left edge of sprite
hero_xf       dw 0               ; x fraction 0..255
hero_y        dw 0               ; world y of feet
hero_yf       dw 0               ; y fraction 0..255
hero_vx       dw 0               ; 8.8 signed velocity
hero_vy       dw 0               ; 8.8 signed velocity
hero_prev_y   dw 0
hero_h        dw 16              ; 16 = Small, 32 = Super
hero_hp       dw 1
hero_form     dw 0
on_ground     dw 0
jump_lock     dw 0
hero_face     dw 0               ; 0 = right, 1 = left
hero_limit    dw 0
invuln_timer  dw 0
stomp_chain   dw 0
dead_flag     dw 0
hero_visible  dw 1

; Score, clock and effects (Partner B)
score_lo      dw 0
score_hi      dw 0
coins         dw 0
lives         dw START_LIVES
time_left     dw GAME_TIME
clock_acc     dw 0
old_score_lo  dw 0
old_score_hi  dw 0
win_phase     dw 0
flag_row      dw 0
pop_x         dw 0
pop_y         dw 0
pop_t         dw 0

; Tables
enemy_table   times E_MAX*E_SIZE db 0
map_original  times LEVEL_BYTES db 0
map_working   times LEVEL_BYTES db 0