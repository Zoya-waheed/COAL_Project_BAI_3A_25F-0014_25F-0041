; Module 1: Project constants

; Screen and level settings
SCREEN_W      equ 320
SCREEN_H      equ 200
TILE_SIZE     equ 16
LEVEL_COLS    equ 60
LEVEL_ROWS    equ 12
LEVEL_BYTES   equ 720
LEVEL_PX      equ 960
CAM_MAX       equ 640            ; Maximum camera position
CAM_FOLLOW    equ 160            ; Screen position where camera starts following
VIDEO_SEG     equ 0A000h
FB_PARAS      equ 0FA0h          ; 64000 bytes in paragraphs
GROUND_Y      equ 160            ; Ground position

; Palette colours
C_BLACK       equ 0
C_SKY         equ 1
C_DIRT        equ 2
C_GRASS       equ 3
C_BRICK       equ 4
C_MORTAR      equ 5
C_ORANGE      equ 6
C_QDARK       equ 7
C_PIPE        equ 8
C_PIPEDK      equ 9
C_STAIR       equ 10
C_RED         equ 11
C_SKIN        equ 12
C_BLUE        equ 13
C_BROWN       equ 14
C_WHITE       equ 15
C_YELLOW      equ 16
C_GOOMBA      equ 17
C_KGREEN      equ 18
C_GREY        equ 19
C_DKRED       equ 20
C_EMPTY       equ 21
C_NEAR        equ 22
PAL_COUNT     equ 23

; Keyboard scan codes
SC_ESC        equ 01h
SC_P          equ 19h
SC_ENTER      equ 1Ch
SC_LSHIFT     equ 2Ah
SC_SPACE      equ 39h
SC_UP         equ 48h
SC_DOWN       equ 50h
SC_LEFT       equ 4Bh
SC_RIGHT      equ 4Dh
SC_F1         equ 3Bh            ; Debug: set time to 5
SC_F2         equ 3Ch            ; Debug: set coins to 99
SC_F3         equ 3Dh            ; Debug: jump near flag pole

; Game states
ST_TITLE      equ 0
ST_PLAYING    equ 1
ST_PAUSED     equ 2
ST_DYING      equ 3
ST_LIFELOST   equ 4
ST_WIN        equ 5
ST_COMPLETE   equ 6
ST_GAMEOVER   equ 7
ST_EXIT       equ 8

; Tile codes
TILE_SKY      equ 0
TILE_GROUND   equ 1
TILE_BRICK    equ 2
TILE_QCOIN    equ 3
TILE_QMUSH    equ 4
TILE_EMPTY    equ 5
TILE_PTL      equ 6
TILE_PTR      equ 7
TILE_PBL      equ 8
TILE_PBR      equ 9
TILE_STAIR    equ 10
TILE_COIN     equ 11
TILE_FLAG     equ 12

; Physics settings using 8.8 fixed point
WALK_ACCEL    equ 0020h
FRICTION      equ 0010h
BRAKE         equ 0040h
WALK_MAX      equ 0180h
RUN_MAX       equ 0280h
GRAVITY       equ 0040h
JUMP_V        equ 0FA80h         ; -5.5
JUMP_CUT      equ 0FE00h         ; -2.0
MAX_FALL      equ 0400h
STOMP_BOUNCE  equ 0FD00h         ; -3.0
STOMP_BOUNCE2 equ 0FB80h         ; -4.5 when jump key is held
DEATH_HOP     equ 0FB30h         ; About 48 pixels of rise
SPD_GOOMBA    equ 0080h
SPD_KOOPA     equ 00C0h
SPD_SLIDE     equ 0300h
SPD_MUSH      equ 0100h

; Mario hit box settings
HB_LEFT       equ 2
HB_RIGHT      equ 13
HB_W          equ 12

; Game limits
START_X       equ 32
START_LIVES   equ 3
GAME_TIME     equ 300
INVULN_TIME   equ 60             ; 2 seconds at 30 frames per second
FLAT_TIME     equ 30
KICK_GRACE    equ 8
DEATH_FRAMES  equ 45
LIFELOST_TIME equ 60
POLE_X        equ 896            ; World position of flag pole
WIN_BASE_Y    equ 144            ; Feet position on pole base
PIT_DIVISOR   equ 39772          ; 1193182 / 39772 = 30 Hz

; Enemy record positions
E_TYPE        equ 0
E_STATE       equ 1
E_DIR         equ 2              ; 0 = left, 1 = right
E_TIMER       equ 3
E_X           equ 4              ; Whole pixels
E_XF          equ 6              ; Fraction from 0 to 255
E_Y           equ 8              ; Feet position
E_SIZE        equ 10
E_MAX         equ 8

; Enemy types
ET_NONE       equ 0
ET_GOOMBA     equ 1
ET_KOOPA      equ 2
ET_MUSH       equ 3

; Enemy states
ES_IDLE       equ 0
ES_WALK       equ 1
ES_FLAT       equ 2              ; Goomba only
ES_SHELL      equ 2              ; Koopa only
ES_SLIDE      equ 3              ; Koopa only
