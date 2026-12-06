[org 0x0100]
jmp start
SCREEN_W equ 320
COL_SKY equ 55
DBG_TIME  equ 0x02              ; key 1: time 5 second
DBG_COINS equ 0x03              ; key 2: coins 99
DBG_SUPER equ 0x04              ; key 3: Super Mario
DBG_SMALL equ 0x05              ; key 4: Small Mario
HURRY_TIME equ 100              ; hurry blink
TILE_SIZE equ 16
S   equ 0       ; sky
G   equ 1       ; ground
B   equ 2       ; brick
Q   equ 3       ; "?" block (coin)
M   equ 4       ; "?" block (mushroom)
X   equ 5       ; empty block
PIPE_TL equ 6   ; pipe top-left
PIPE_TR equ 7   ; pipe top-right
PBL equ 8       ; pipe body-left
PBR equ 9       ; pipe body-right
T   equ 10      ; stair block
C   equ 11      ; coin
F   equ 12      ; flag pole
MAP_W    equ 60
MAP_H    equ 12
MAP_SIZE equ MAP_W * MAP_H
KEY_ESC    equ 0x01
KEY_SPACE  equ 0x39
KEY_LSHIFT equ 0x2A
KEY_LEFT   equ 0x4B
KEY_RIGHT  equ 0x4D   
ACCEL      equ 0x0020           ; 0.125
BRAKE      equ 0x0040           ; 0.25 
FRICTION   equ 0x0010           ; 0.0625
WALK_MAX   equ 0x0180           ; 1.5
RUN_MAX    equ 0x0280           ; 2.5
GRAVITY    equ 0x0040           ; 0.25
JUMP_V     equ 0xFA00           ; -5.5
JUMP_CUT   equ 0xFE00           ; -2.0
FALL_MAX   equ 0x0400           ; 4.0
RIGHT_LIM  equ 944 
CAMERA_MAX equ 640              ; 960 - 320
SCORE_MAX_HI equ 0x000F
SCORE_MAX_LO equ 0x423F
COL_HUD_TEXT equ 15             ; white
COL_HUD_BG   equ 0              ; black
PTS_COIN   equ 200
PTS_BRICK  equ 50
PTS_MUSHROOM equ 1000
MAP_PIXELS equ MAP_W * TILE_SIZE
HIT_W      equ 12               ; Mario hitbox width
SMALL_H    equ 16               ; Small Mario height
SUPER_H    equ 32
MUSH_MAX   equ 2                
MUSH_SPEED equ 1                ; px per frame
; mushroom record ke andar offsets
MU_ACTIVE  equ 0
MU_X       equ 2
MU_Y       equ 4                ; feet y
MU_DIR     equ 6                ; +1 right, -1 left
MU_VY      equ 8                ; 8.8
MU_YF      equ 10               ; y fraction
MU_SIZE    equ 12
EN_MAX     equ 6
EN_ACTIVE  equ 0
EN_TYPE    equ 2                ; 0 = Goomba, 1 = Koopa
EN_STATE   equ 4                ; 0 = waiting, 1 = walking, 2 = flat, 3 = shell (stationary), 4 = shell (sliding)
EN_X       equ 6
EN_Y       equ 8                ; feet y
EN_DIR     equ 10               ; +1 right, -1 left
EN_VY      equ 12               ; 8.8
EN_YF      equ 14               ; y fraction (byte)
EN_TIMER   equ 15               ; byte: flat / grace frames
EN_SIZE    equ 16
FLAT_FRAMES equ 30              ; 1 s
SHELL_GRACE equ 8             
PTS_KICK       equ 400
PTS_SHELL_KILL equ 500
INVULN_FRAMES equ 60            
STOMP_V      equ 0xFD00         ; -3.0
STOMP_V_HOLD equ 0xFB80         ; -4.5 
KEY_ENTER    equ 0x1C
ST_PLAYING   equ 0
ST_DYING     equ 1
ST_LIFELOST  equ 2
ST_GAMEOVER  equ 3
DEATH_HOP    equ 0xFB33         ; -4.8 px/frame, ~48 px 
ST_TITLE     equ 4
ST_PAUSED    equ 5
ST_WIN       equ 6              ; slide + walk
ST_COMPLETE  equ 7              ; Level Complete screen
FLAG_COL     equ 57
FLAG_X       equ FLAG_COL * 16  ; 912
POLE_BASE_Y  equ 144           
KEY_P        equ 0x19
KEY_UP       equ 0x48
KEY_DOWN     equ 0x50
PIT_30HZ   equ 39772            ; 1193182 / 30
CW equ 13                       ; castle wall
CD equ 14                       ; castle door
exit_fail:
    mov  ax, 0x4C01
    int  0x21
start:
    mov  ah, 0x4A
    mov  bx, 0x1000
    int  0x21
    jc   exit_fail

    mov  ah, 0x48
    mov  bx, 4000
    int  0x21
    jc   exit_fail
    mov  [fb_seg], ax

    call SaveEnemies           
    call NewGame               
    mov  byte [game_state], ST_TITLE
    mov  ax, 0x0013
    int  0x10
     push 0
    call ClearBuffer            
    call CopyBufferToScreen     
    call InitPalette
    call InitPalette
    call InstallKeyboard
    call InstallTimer
    mov  ax, PIT_30HZ
    call SetTimerRate

.loop:
    call WaitTick
    xor  bx, bx
    mov  bl, [game_state]
    shl  bx, 1
    call word [state_table + bx]   
        cmp  byte [key_table + KEY_ESC], 0
    je   .no_esc
    cmp  byte [game_state], ST_TITLE
    je   .exit                 
    mov  byte [game_state], ST_TITLE
    mov  byte [menu_sel], 0
.wait_esc:
    cmp  byte [key_table + KEY_ESC], 0
    jne  .wait_esc              
.no_esc:
    cmp  byte [quit_flag], 0
    je   .loop
.exit:
    xor  ax, ax
    call SetTimerRate          
    call RestoreTimer           
    call RestoreKeyboard
    mov  ax, 0x0003
    int  0x10
    mov  ax, 0x4C00
    int  0x21

putpixel:
    push bp
    mov  bp, sp
    push ax
    push bx
    push di
    push es

    mov  ax, [bp+6]       ; y
    mov  bx, ax
    shl  ax, 8            ; y * 256
    shl  bx, 6            ; y * 64
    add  ax, bx           ; y * 320
    add  ax, [bp+8]       ; + x
    mov  di, ax

    mov  ax, [fb_seg]
    mov  es, ax
    mov  al, [bp+4]       ; colour 
    mov  [es:di], al

    pop  es
    pop  di
    pop  bx
    pop  ax
    pop  bp
    ret  6

fillrect:
        push bp
        mov  bp, sp
        push ax
        push cx
        push dx
        push di 
        push es
        mov es,[fb_seg]
        mov ax,[bp+10]
        mov  di, ax
        shl  ax, 8
        shl  di, 6
        add  di, ax 
        add  di, [bp+12]
        mov  dx, [bp+6]
        mov  al, [bp+4]
        cld
    .row_loop:
        mov  cx,[bp+8]
        push di                  
        rep stosb
        pop di
        add di,320
        dec  dx
        jnz  .row_loop

        pop  es
        pop  di
        pop  dx
        pop  cx
        pop  ax
        pop  bp
        ret  10
; ClearBuffer(colour)  
ClearBuffer:
    push bp
    mov  bp, sp
    push ax
    push cx
    push di
    push es

    mov  es, [fb_seg]
    mov  al, [bp+4]           ; colour
    mov  ah, al                
    xor  di, di
    mov  cx, 32000                ; word count
    cld
    rep  stosw

    pop  es
    pop  di
    pop  cx
    pop  ax
    pop  bp
    ret  2
; CopyBufferToScreen : buffer -> video memory
CopyBufferToScreen:
    push ax
    push cx
    push si
    push di
    push ds
    push es

    mov  ax, 0xA000
    mov  es, ax
    mov  ds, [fb_seg]           
    xor  si, si
    xor  di, di
    mov  cx, 32000                ; word count
    cld
    rep  movsw

    pop  es
    pop  ds                     
    pop  di
    pop  si
    pop  cx
    pop  ax
    ret
;=======================================================================
; WaitVRetrace : monitor refresh
WaitVRetrace:
    push ax
    push dx
    mov  dx, 0x3DA
.wait_end:                      
    in   al, dx
    test al, 8
    jnz  .wait_end
.wait_start:                    
    in   al, dx
    test al, 8
    jz   .wait_start
    pop  dx
    pop  ax
    ret
;=============================================================================
ResetMap:
    push ax
    push cx
    push si
    push di
    push es

    mov  ax, ds
    mov  es, ax                 ; ES = DS 
    mov  si, map_orig
    mov  di, map_work                ; destination
    mov  cx, MAP_SIZE                
    cld
    rep  movsb

    pop  es
    pop  di
    pop  si
    pop  cx
    pop  ax
    ret
GetTile:
    push bp
    mov  bp, sp
    push bx
    push cx
    push dx

    mov  bx, [bp+6]           ; px
    shr  bx, 4                ; col = px / 16
    mov  ax, [bp+4]           ; py
    shr  ax, 4                ; row = py / 16

    cmp  bx, MAP_W
    jae  .outside               
    cmp  ax, MAP_H
    jae  .outside              

    mov  cx, MAP_W
    mul  cx                     ; AX = row * 60 
    add  bx, ax                 ; index = row*60 + col
    mov  al, [map_work + bx]    ; indexed addressing
    jmp  .done
.outside:
    mov  al, S
.done:
    pop  dx
    pop  cx
    pop  bx
    pop  bp
    ret  4
DrawMap:
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov  ax, [camera_x]
    and  ax, 15
    mov  [cam_off], ax
    mov  si, [camera_x]
    shr  si, 4                  ; first_col
    xor  di, di                 ; row
.row_loop:
    mov  ax, di
    mov  bx, MAP_W
    mul  bx
    add  ax, si
    mov  [row_base], ax
    xor  cx, cx                 ; col
.col_loop:
    mov  bx, [row_base]
    add  bx, cx
    mov  al, [map_work + bx]
    test al, al
    jz   .next_col              ; sky
    xor  ah, ah
    mov  bx, ax
    shl  bx, 1
    mov  dx, [tile_sprites + bx]    ; sprite address
    cmp  al, G
    jne  .not_g
    cmp  di, 11
    jne  .have
    mov  dx, spr_dirt           ; row 11
    jmp  .have
.not_g:
    cmp  al, F
    jne  .have
    cmp  di, 2
    jne  .have
    mov  dx, spr_flagtop       
.have:
    mov  ax, cx
    shl  ax, 4
    sub  ax, [cam_off]
    push ax                     ; x 
    mov  ax, di
    shl  ax, 4
    push ax                     ; y
    push dx                     ; sprite
    call DrawTileBlit
.next_col:
    inc  cx
    cmp  cx, 21
    jb   .col_loop
    inc  di
    cmp  di, MAP_H
    jae  .map_done
    jmp  .row_loop
.map_done:
    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    ret
DrawTileBlit:
    push bp
    mov  bp, sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es

    mov  si, [bp+4]
    mov  bx, [bp+8]             ; x
    mov  cx, 16                 ; width
    cmp  bx, 0
    jge  .left_ok
    mov  ax, bx
    neg  ax                    
    add  si, ax                
    sub  cx, ax
    xor  bx, bx
.left_ok:
    mov  ax, bx
    add  ax, cx
    cmp  ax, 320
    jle  .right_ok
    mov  cx, 320
    sub  cx, bx
.right_ok:
    mov  [blit_w], cx
    mov  ax, [bp+6]
    mov  di, ax
    shl  ax, 8
    shl  di, 6
    add  di, ax
    add  di, bx                 ; di = y*320 + x
    mov  es, [fb_seg]
    cld
    mov  dx, 16
.row:
    mov  cx, [blit_w]
    push si
    push di
    rep  movsb
    pop  di
    pop  si
    add  si, 16
    add  di, 320
    dec  dx
    jnz  .row

    pop  es
    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    pop  bp
    ret  6
DrawSprite:
    push bp
    mov  bp, sp
    push ax
    push bx
    push cx
    push dx
    push si

    mov  si, [bp+6]
    xor  dx, dx                 ; row
.row_loop:
    xor  cx, cx                 ; col
.col_loop:
    mov  bx, cx
    test word [bp+4], 1
    jz   .no_mirror
    mov  bx, 15
    sub  bx, cx
.no_mirror:
    mov  al, [si + bx]
    test al, al
    jz   .next
    xor  ah, ah
    mov  [spr_col], ax         

    mov  bx, [bp+10]
    add  bx, cx                 ; screen x
    cmp  bx, 0
    jl   .next
    cmp  bx, SCREEN_W
    jge  .next
    mov  ax, [bp+8]
    add  ax, dx                 ; screen y
    cmp  ax, 0
    jl   .next
    cmp  ax, 192
    jge  .next

    push bx                     ; x
    push ax                     ; y
    push word [spr_col]         ; colour
    call putpixel
.next:
    inc  cx
    cmp  cx, 16
    jb   .col_loop
    add  si, 16
    inc  dx
    cmp  dx, 16
    jb   .row_loop

    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    pop  bp
    ret  8
MarioHorizontal:
    push ax
    push bx

    mov  bx, WALK_MAX           ; bx = speed limit
    cmp  byte [key_table + KEY_LSHIFT], 0
    je   .got_max
    mov  bx, RUN_MAX
.got_max:
    cmp  byte [key_table + KEY_RIGHT], 0
    jne  .go_right
    cmp  byte [key_table + KEY_LEFT], 0
    jne  .go_left
    jmp  .friction

.go_right:
    mov  byte [facing], 0
    mov  ax, [mario_vx]
    cmp  ax, 0
    jge  .r_accel
    add  ax, BRAKE             
    jmp  .r_store
.r_accel:
    add  ax, ACCEL
    cmp  ax, bx
    jle  .r_store
    mov  ax, bx               
.r_store:
    mov  [mario_vx], ax
    jmp  .move

.go_left:
    mov  byte [facing], 1
    mov  ax, [mario_vx]
    cmp  ax, 0
    jle  .l_accel
    sub  ax, BRAKE
    jmp  .l_store
.l_accel:
    sub  ax, ACCEL
    neg  bx                     ; bx = -limit
    cmp  ax, bx
    jge  .l_store
    mov  ax, bx
.l_store:
    mov  [mario_vx], ax
    jmp  .move

.friction:
    mov  ax, [mario_vx]
    cmp  ax, 0
    jg   .fr_pos
    jl   .fr_neg
    jmp  .move                  ; vx = 0,
.fr_pos:
    sub  ax, FRICTION
    jge  .fr_store
    xor  ax, ax                
    jmp  .fr_store
.fr_neg:
    add  ax, FRICTION
    jle  .fr_store
    xor  ax, ax
.fr_store:
    mov  [mario_vx], ax

.move:
    mov  ax, [mario_vx]
    add  [mario_xf], al         ; fraction add -> carry
    mov  al, ah
    cbw                         ; whole part sign-extend
    adc  [mario_x], ax          ; whole part + carry

    cmp  word [mario_x], 0      ; left edge (signed)
    jge  .left_ok
    mov  word [mario_x], 0
    mov  byte [mario_xf], 0
    mov  word [mario_vx], 0
.left_ok:
    cmp  word [mario_x], RIGHT_LIM
    jle  .right_ok
    mov  word [mario_x], RIGHT_LIM
    mov  byte [mario_xf], 0
    mov  word [mario_vx], 0
.right_ok:
    pop  bx
    pop  ax
    ret
MarioVertical:
    push ax

    cmp  byte [key_table + KEY_SPACE], 0
    jne  .space_down

    mov  byte [jump_lock], 0    
    cmp  word [mario_vy], JUMP_CUT
    jge  .gravity               
    mov  word [mario_vy], JUMP_CUT   ; variable jump: cut-off
    jmp  .gravity

.space_down:
    cmp  byte [on_ground], 0
    je   .gravity              
    cmp  byte [jump_lock], 0
    jne  .gravity              
    mov  word [mario_vy], JUMP_V
    mov  byte [jump_lock], 1

.gravity:
    mov  byte [on_ground], 0   
    add  word [mario_vy], GRAVITY
    cmp  word [mario_vy], FALL_MAX
    jle  .move
    mov  word [mario_vy], FALL_MAX

.move:
    mov  ax, [mario_vy]
    add  [mario_yf], al
    mov  al, ah
    cbw
    adc  [mario_y], ax
    pop  ax
    ret
DrawMario:
    push ax
    push bx
    push cx
    push dx
    cmp  word [invuln_timer], 0
    je   .show
    test byte [invuln_timer], 1
    jnz  near .done
.show:
    mov  ax, [mario_x]
    sub  ax, [camera_x]
    mov  bx, [mario_y]
    sub  bx, [mario_h]
    xor  cx, cx
    mov  cl, [facing]
    cmp  byte [form], 1
    je   .super
    mov  dx, hero_small
    cmp  byte [on_ground], 0
    jne  .s_ground
    mov  dx, hero_small_jump
    jmp  .s_draw
.s_ground:
    cmp  word [mario_vx], 0
    je   .s_draw
    test byte [ticks], 4
    jz   .s_draw
    mov  dx, hero_small_run
.s_draw:
    push ax
    push bx
    push dx
    push cx
    call DrawSprite
    jmp  .done
.super:
    push ax
    push bx
    mov  dx, hero_super_top
    cmp  byte [on_ground], 0
    jne  .t_draw
    mov  dx, hero_super_topj    
.t_draw:
    push dx
    push cx
    call DrawSprite
    mov  dx, hero_super_legs
    cmp  byte [on_ground], 0
    jne  .p_ground
    mov  dx, hero_super_legj
    jmp  .p_draw
.p_ground:
    cmp  word [mario_vx], 0
    je   .p_draw
    test byte [ticks], 4
    jz   .p_draw
    mov  dx, hero_super_legr
.p_draw:
    add  bx, 16
    push ax
    push bx
    push dx
    push cx
    call DrawSprite
.done:
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    ret
InstallKeyboard:
    push ax
    push bx
    push dx
    push es
    mov  ax, 0x3509             ; AH=35h get vector, AL=09h
    int  0x21                   ; ES:BX 
    mov  [old_kb_off], bx
    mov  [old_kb_seg], es

    mov  dx, KeyboardISR        ; DS:DX = 
    mov  ax, 0x2509             ; AH=25h set vector, AL=09h
    int  0x21

    pop  es
    pop  dx
    pop  bx
    pop  ax
    ret
RestoreKeyboard:
    push ax
    push dx
    push ds

    mov  dx, [old_kb_off]
    mov  ds, [old_kb_seg]       ; DS:DX 
    mov  ax, 0x2509
    int  0x21

    pop  ds
    pop  dx
    pop  ax
    ret
KeyboardISR:
    push ax
    push bx
    push ds

    mov  ax, cs
    mov  ds, ax                

    in   al, 0x60               ; scan code
    cmp  al, 0xE0
    je   .done                  ; E0 prefix ignore
    mov  bl, al
    and  bl, 0x7F              
    xor  bh, bh
    test al, 0x80               ; bit 7 set = release
    jnz  .release
    mov  byte [key_table + bx], 1
    jmp  .done
.release:
    mov  byte [key_table + bx], 0
.done:
    mov  al, 0x20
    out  0x20, al               ; EOI

    pop  ds
    pop  bx
    pop  ax
    iret
InstallTimer:
    push ax
    push bx
    push dx
    push es
    mov  ax, 0x3508
    int  0x21
    mov  [old_tm_off], bx
    mov  [old_tm_seg], es
    mov  dx, TimerISR
    mov  ax, 0x2508
    int  0x21
    pop  es
    pop  dx
    pop  bx
    pop  ax
    ret

RestoreTimer:
    push ax
    push dx
    push ds
    mov  dx, [old_tm_off]
    mov  ds, [old_tm_seg]
    mov  ax, 0x2508
    int  0x21
    pop  ds
    pop  dx
    pop  ax
    ret
TimerISR:
    push ax
    push ds
    mov  ax, cs
    mov  ds, ax
    inc  word [ticks]
    add  word [pit_acc], PIT_30HZ  
    pop  ds                         
    jc   .chain
    mov  al, 0x20
    out  0x20, al                   
    pop  ax
    iret
.chain:
    pop  ax
    jmp  far [cs:old_tm_off]        
WaitTick:
    push ax
    mov  ax, [ticks]
.wait:
    cmp  ax, [ticks]
    je   .wait
    pop  ax
    ret
SetTimerRate:
    push ax
    mov  al, 0x36
    out  0x43, al
    pop  ax
    push ax
    out  0x40, al               ; low byte
    mov  al, ah
    out  0x40, al               ; high byte
    pop  ax
    ret
IsSolid:
    push bp
    mov  bp, sp
    push word [bp+6]
    push word [bp+4]
    call GetTile                ; AL = tile code
    cmp  al, 1
    jb   .no                    ; 0 = sky
    cmp  al, 10
    ja   .no                    ; 11 coin, 12 flag
    mov  al, 1
    jmp  .out
.no:
    xor  al, al
.out:
    pop  bp
    ret  4
MarioCollideX:
    push ax
    push bx
    cmp  word [mario_vx], 0
    jl   .left
    je   .done
    mov  bx, [mario_x]
    add  bx, 13                 ; right edge
    push bx
    call SideSolid
    test al, al
    jz   .done
    and  bx, 0xFFF0
    sub  bx, 14
    jmp  .stop
.left:
    mov  bx, [mario_x]
    add  bx, 2                  ; left edge
    push bx
    call SideSolid
    test al, al
    jz   .done
    and  bx, 0xFFF0
    add  bx, 14
.stop:
    mov  [mario_x], bx
    mov  byte [mario_xf], 0
    mov  word [mario_vx], 0
.done:
    pop  bx
    pop  ax
    ret
    
MarioCollideY:
    push ax
    push bx
    push cx

    cmp  word [mario_vy], 0
    jl   .rising

   
    mov  bx, [mario_y]
    mov  ax, [mario_x]
    add  ax, 2
    push ax
    push bx
    call IsSolid
    test al, al
    jnz  .land
    mov  ax, [mario_x]
    add  ax, 13
    push ax
    push bx
    call IsSolid
    test al, al
    jz   .air
.land:
    mov  ax, bx
    and  ax, 15
    cmp  ax, 8
    ja   .air 
    and  bx, 0xFFF0             
    mov  [mario_y], bx
    mov  byte [mario_yf], 0
    mov  word [mario_vy], 0
    mov  byte [on_ground], 1
    mov  byte [stomp_chain], 0
    jmp  .done
.air:
    mov  ax, 192
    add  ax, [mario_h]
    cmp  [mario_y], ax
    jge  .pit                   
    jmp  near .done
.pit:
    call KillMario
    jmp  .done

.rising:
    mov  bx, [mario_y]
    sub  bx, [mario_h]                
    mov  cx, [mario_x]
    add  cx, 8                  
    push cx
    push bx
    call IsSolid
    test al, al
    jnz  .bonk
    mov  cx, [mario_x]
    add  cx, 2                  
    push cx
    push bx
    call IsSolid
    test al, al
    jnz  .bonk
    mov  cx, [mario_x]
    add  cx, 13                 
    push cx
    push bx
    call IsSolid
    test al, al
    jz   .done
.bonk:
    push cx                     ; px 
    push bx                     ; py
    call HitBlock
    and  bx, 0xFFF0
    add  bx, 16
    add  bx, [mario_h]
    mov  [mario_y], bx
    mov  byte [mario_yf], 0
    mov  word [mario_vy], 0
.done:
    pop  cx
    pop  bx
    pop  ax
    ret
HitBlock:
    push bp
    mov  bp, sp
    push ax
    push bx
    push dx

    mov  ax, [bp+4]
    shr  ax, 4                  ; row
    mov  bx, MAP_W
    mul  bx                     ; ax = row * 60 
    mov  bx, [bp+6]
    shr  bx, 4                  ; col
    add  bx, ax                 ; bx = map index

    mov  al, [map_work + bx]
    cmp  al, Q
    je   .coin
    cmp  al, M
    je   .mushroom
    cmp  al, B
    je   .brick
    jmp  .done                  ; empty block
.coin:
    mov  byte [map_work + bx], X
    call AddCoin
    jmp  .done
.mushroom:
    mov  byte [map_work + bx], X
    mov  ax, [bp+6]
    and  ax, 0xFFF0             
    push ax
    mov  ax, [bp+4]
    and  ax, 0xFFF0            
    push ax
    call SpawnMushroom
    jmp  .done
.brick:
    cmp  byte [form], 1         
    jne  .done
    mov  byte [map_work + bx], S
    push PTS_BRICK
    call AddScore
.done:
    pop  dx
    pop  bx
    pop  ax
    pop  bp
    ret  4
SpawnMushroom:
    push bp
    mov  bp, sp
    push ax
    push cx
    push si

    mov  si, mushrooms
    mov  cx, MUSH_MAX
.find:
    cmp  word [si + MU_ACTIVE], 0
    je   .free
    add  si, MU_SIZE
    loop .find
    jmp  .done                 
.free:
    mov  word [si + MU_ACTIVE], 1
    mov  ax, [bp+6]
    mov  [si + MU_X], ax
    mov  ax, [bp+4]
    mov  [si + MU_Y], ax
    mov  word [si + MU_DIR], MUSH_SPEED     ; right
    mov  word [si + MU_VY], 0
    mov  word [si + MU_YF], 0
.done:
    pop  si
    pop  cx
    pop  ax
    pop  bp
    ret  4
SetForm:
    push bp
    mov  bp, sp
    push ax
    mov  al, [bp+4]
    mov  [form], al
    inc  al
    mov  [hp], al               ; Small = 1, Super = 2
    mov  word [mario_h], SMALL_H
    cmp  byte [form], 1
    jne  .done
    mov  word [mario_h], SUPER_H
.done:
    pop  ax
    pop  bp
    ret  2
SideSolid:
    push bp
    mov  bp, sp
    push bx
    mov  bx, [mario_y]
    dec  bx                     
    push word [bp+4]
    push bx
    call IsSolid
    test al, al
    jnz  .done
    mov  bx, [mario_y]
    sub  bx, [mario_h]
    inc  bx                    
    push word [bp+4]
    push bx
    call IsSolid
    test al, al
    jnz  .done
    cmp  word [mario_h], SMALL_H
    jbe  .done
    mov  bx, [mario_y]
    sub  bx, 16                 
    push word [bp+4]
    push bx
    call IsSolid
.done:
    pop  bx
    pop  bp
    ret  2
UpdateCamera:
    push ax

    mov  ax, [mario_x]
    sub  ax, 160                ; new_camera
    cmp  ax, [camera_x]
    jle  .wall                  
    cmp  ax, CAMERA_MAX
    jle  .set
    mov  ax, CAMERA_MAX         
.set:
    mov  [camera_x], ax

.wall:
    mov  ax, [mario_x]
    cmp  ax, [camera_x]
    jge  .done
    mov  ax, [camera_x]         ; left wall
    mov  [mario_x], ax
    mov  byte [mario_xf], 0
    mov  word [mario_vx], 0
.done:
    pop  ax
    ret
UpdateMushrooms:
    push cx
    push si
    mov  si, mushrooms
    mov  cx, MUSH_MAX
.next:
    cmp  word [si + MU_ACTIVE], 0
    je   .skip
    push si
    call UpdateMushroom
.skip:
    add  si, MU_SIZE
    loop .next
    pop  si
    pop  cx
    ret
UpdateMushroom:
    push bp
    mov  bp, sp
    push ax
    push bx
    push dx
    push si
    mov  si, [bp+4]

    ; ---- 1. horizontal ----
    mov  bx, [si + MU_X]
    add  bx, [si + MU_DIR]      
    cmp  bx, 0
    jl   .turn
    cmp  bx, MAP_PIXELS - 16
    jg   .turn
    mov  dx, bx                 
    cmp  word [si + MU_DIR], 0
    jl   .probe
    add  dx, 15
.probe:
    push dx
    mov  ax, [si + MU_Y]
    dec  ax                     
    push ax
    call IsSolid
    test al, al
    jnz  .turn
    push dx
    mov  ax, [si + MU_Y]
    sub  ax, 16                 
    push ax
    call IsSolid
    test al, al
    jnz  .turn
    mov  [si + MU_X], bx
    jmp  .vertical
.turn:
    neg  word [si + MU_DIR]

    ; ---- 2. gravity ----
.vertical:
    mov  ax, [si + MU_VY]
    add  ax, GRAVITY
    cmp  ax, FALL_MAX
    jle  .vy_ok
    mov  ax, FALL_MAX
.vy_ok:
    mov  [si + MU_VY], ax
    add  [si + MU_YF], al
    mov  al, ah
    cbw
    adc  [si + MU_Y], ax

    ; ---- 3. floor ----
    mov  bx, [si + MU_Y]
    mov  ax, [si + MU_X]
    add  ax, 2
    push ax
    push bx
    call IsSolid
    test al, al
    jnz  .land
    mov  ax, [si + MU_X]
    add  ax, 13
    push ax
    push bx
    call IsSolid
    test al, al
    jz   .check_gone
.land:
    and  bx, 0xFFF0
    mov  [si + MU_Y], bx
    mov  byte [si + MU_YF], 0
    mov  word [si + MU_VY], 0

    
.check_gone:
    cmp  word [si + MU_Y], 208
    jge  .remove
    mov  ax, [si + MU_X]
    add  ax, 16
    cmp  ax, [camera_x]
    jle  .remove

    ; ---- 5. Mario ne pakra? ----
    mov  ax, [mario_x]
    add  ax, 2
    push ax                     ; x1
    mov  ax, [mario_y]
    sub  ax, [mario_h]
    push ax                     ; y1
    push HIT_W                  ; w1
    push word [mario_h]                ; h1
    push word [si + MU_X]       ; x2
    mov  ax, [si + MU_Y]
    sub  ax, 16
    push ax                     ; y2
    push 16                     ; w2
    push 16                     ; h2
    call RectOverlap
    test al, al
    jz   .done
    push PTS_MUSHROOM
    call AddScore
    push 1
    call SetForm
.remove:
    mov  word [si + MU_ACTIVE], 0
.done:
    pop  si
    pop  dx
    pop  bx
    pop  ax
    pop  bp
    ret  2
RectOverlap:
    push bp
    mov  bp, sp
    mov  ax, [bp+10]
    add  ax, [bp+6]             ; x2 + w2
    cmp  [bp+18], ax
    jge  .no
    mov  ax, [bp+18]
    add  ax, [bp+14]            ; x1 + w1
    cmp  [bp+10], ax
    jge  .no
    mov  ax, [bp+8]
    add  ax, [bp+4]             ; y2 + h2
    cmp  [bp+16], ax
    jge  .no
    mov  ax, [bp+16]
    add  ax, [bp+12]            ; y1 + h1
    cmp  [bp+8], ax
    jge  .no
    mov  ax, 1
    jmp  .done
.no:
    xor  ax, ax
.done:
    pop  bp
    ret  16
DrawMushrooms:
    push ax
    push cx
    push si
    mov  si, mushrooms
    mov  cx, MUSH_MAX
.next:
    cmp  word [si + MU_ACTIVE], 0
    je   .skip
    mov  ax, [si + MU_X]
    sub  ax, [camera_x]         ; screen x
    cmp  ax, -16
    jle  .skip
    cmp  ax, SCREEN_W
    jge  .skip
    push ax
    mov  ax, [si + MU_Y]
    sub  ax, 16
    push ax
    push mush_sprite
    push 0
    call DrawSprite
.skip:
    add  si, MU_SIZE
    loop .next
    pop  si
    pop  cx
    pop  ax
    ret
AddScore:
    push bp
    mov  bp, sp
    push ax

    mov  ax, [bp+4]
    add  [score_lo], ax
    adc  word [score_hi], 0
    cmp  word [score_hi], SCORE_MAX_HI
    jb   .ok
    ja   .clamp
    cmp  word [score_lo], SCORE_MAX_LO
    jbe  .ok
.clamp:
    mov  word [score_hi], SCORE_MAX_HI
    mov  word [score_lo], SCORE_MAX_LO
.ok:
    pop  ax
    pop  bp
    ret  2
AddCoin:
    push PTS_COIN
    call AddScore
    inc  byte [coins]
    cmp  byte [coins], 100
    jb   .done
    mov  byte [coins], 0
    cmp  byte [lives], 99
    jae  .done
    inc  byte [lives]
.done:
    ret
CollectCoin:
    push ax
    push bx
    mov  bx, [mario_y]
    sub  bx, [mario_h]          ; top row
.row:
    mov  ax, [mario_x]
    add  ax, 2
    push ax
    push bx
    call CollectCoinAt
    mov  ax, [mario_x]
    add  ax, 13
    push ax
    push bx
    call CollectCoinAt
    mov  ax, [mario_y]
    dec  ax                     
    cmp  bx, ax
    jge  .done
    add  bx, 16
    cmp  bx, ax
    jle  .row
    mov  bx, ax
    jmp  .row
.done:
    pop  bx
    pop  ax
    ret
CollectCoinAt:
    push bp
    mov  bp, sp
    push ax
    push bx
    push dx
    push word [bp+6]
    push word [bp+4]
    call GetTile
    cmp  al, C
    jne  .done
    mov  ax, [bp+4]
    shr  ax, 4
    mov  bx, MAP_W
    mul  bx
    mov  bx, [bp+6]
    shr  bx, 4
    add  bx, ax
    mov  byte [map_work + bx], S
    call AddCoin
.done:
    pop  dx
    pop  bx
    pop  ax
    pop  bp
    ret  4
DrawDigit:
    push bp
    mov  bp, sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es

    mov  si, [bp+4]             ; digit
    cmp  si, 9
    ja   .done
    shl  si, 3
    add  si, font_digits

    mov  es, [fb_seg]
    mov  ax, [bp+6]             ; y
    mov  di, ax
    shl  ax, 8
    shl  di, 6
    add  di, ax                 ; di = y*320
    add  di, [bp+8]             ; + x   

    xor  dx, dx                 ; row
.row_loop:
    mov  bx, dx
    mov  al, [bx + si]          ; row pattern
    push di                    
    mov  cx, 8
.col_loop:
    shl  al, 1
    jnc  .skip
    mov  byte [es:di], COL_HUD_TEXT
.skip:
    inc  di
    dec  cx
    jnz  .col_loop
    pop  di
    add  di, 320                
    inc  dx
    cmp  dx, 8
    jb   .row_loop
.done:
    pop  es
    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    pop  bp
    ret  6
DrawText:
    push bp
    mov  bp, sp
    push ax
    push bx
    push si
    push di

    cld                         
    mov  si, [bp+6]             ; si = string
    mov  di, [bp+10]            ; di = current x
.next:
    lodsb                       ; al = *si, si++
    test al, al
    jz   .done                 
    cmp  al, ' '
    je   .advance             
    cmp  al, '-'
    jne  .not_dash
    mov  ax, font_dash
    jmp  .draw
.not_dash:
    cmp  al, 'A'
    jb   .digit                
    xor  ah, ah
    sub  ax, 'A'
    shl  ax, 3                  ; index * 8
    add  ax, font_letters
    jmp  .draw
.digit:
    xor  ah, ah
    sub  ax, '0'
    shl  ax, 3
    add  ax, font_digits
.draw:
    mov  bx, ax                 ; bx = glyph address
    push di                     ; x
    push word [bp+8]            ; y
    push bx                     ; glyph
    push word [bp+4]            ; colour
    call DrawGlyph
.advance:
    add  di, 8
    jmp  .next
.done:
    pop  di
    pop  si
    pop  bx
    pop  ax
    pop  bp
    ret  8
DrawGlyph:
    push bp
    mov  bp, sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es

    mov  es, [fb_seg]
    mov  ax, [bp+8]
    mov  di, ax
    shl  ax, 8
    shl  di, 6
    add  di, ax
    add  di, [bp+10]
    mov  si, [bp+6]
    mov  ah, [bp+4]             ; AH = colour
    xor  dx, dx
.row_loop:
    mov  bx, dx
    mov  al, [bx + si]
    push di
    mov  cx, 8
.col_loop:
    shl  al, 1
    jnc  .skip
    mov  [es:di], ah
.skip:
    inc  di
    dec  cx
    jnz  .col_loop
    pop  di
    add  di, 320
    inc  dx
    cmp  dx, 8
    jb   .row_loop

    pop  es
    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    pop  bp
    ret  8
DrawNumber:
    push bp
    mov  bp, sp
    push ax
    push bx
    push cx
    push dx
    push si
    ; save: ax, bx, cx, dx, si

    mov  ax, [bp+6]           ; value
    mov  cx, [bp+4]           ; digits
    mov  bx, 10
    mov  si, cx                 
.split:
    xor  dx, dx
    div  bx                     ; AX = AX/10, DX = remainder
    push dx                     ; digit stack par
    dec  cx
    jnz  .split

    mov  cx, si                 
    mov  si, [bp+10]           ; si = x (current x)
.show:
    pop  ax                     
    push si                     ; x
    push word [bp+8]          ; y
    push ax                     ; digit
    call DrawDigit
    add  si, 8                  ; agla digit
    dec  cx
    jnz  .show
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    pop bp
    ret 8
DrawScore:
    push bp
    mov  bp, sp
    push ax
    push bx
    push cx
    push dx
    push si

    mov  ax, [score_lo]
    mov  [tmp_lo], ax
    mov  ax, [score_hi]
    mov  [tmp_hi], ax
    mov  bx, 10
    mov  cx, 6
.split:
    mov  ax, [tmp_hi]
    xor  dx, dx
    div  bx                     ; AX = hi/10, DX = remainder
    mov  [tmp_hi], ax
    mov  ax, [tmp_lo]           ; DX:AX = (rem:lo)
    div  bx                     ; AX = quotient, DX = digit
    mov  [tmp_lo], ax
    push dx                 
    dec  cx
    jnz  .split

    mov  cx, 6
    mov  si, [bp+6]             ; si = x
.show:
    pop  ax
    push si                     ; x
    push word [bp+4]            ; y
    push ax                     ; digit
    call DrawDigit
    add  si, 8
    dec  cx
    jnz  .show

    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    pop  bp
    ret  4
DrawHUD:
    push ax
    push 0
    push 0
    push 320
    push 16
    push COL_HUD_BG
    call fillrect

    push 8
    push 0
    push txt_score
    push 14
    call DrawText
    push 76
    push 0
    push txt_coins
    push 14
    call DrawText
    push 128
    push 0
    push txt_worldlbl
    push 14
    call DrawText
    mov  ax, 14                 ; normal: yellow
    cmp  word [time_left], HURRY_TIME
    jae  .t_col
    mov  ax, 4                  ; hurry: red label
.t_col:
    push 184
    push 0
    push txt_time
    push ax
    call DrawText
    push 236
    push 0
    push txt_lives
    push 14
    call DrawText
    push 280
    push 0
    push txt_hp
    push 14
    call DrawText

    push 8
    push 8
    call DrawScore
    xor  ax, ax
    mov  al, [coins]
    push 76
    push 8
    push ax
    push 2
    call DrawNumber
    push 128
    push 8
    push txt_w11
    push 15
    call DrawText
    cmp  word [time_left], HURRY_TIME
    jae  .show_time
    test byte [ticks], 8       
    jnz  .skip_time           
.show_time:
    push 184
    push 8
    push word [time_left]
    push 3
    call DrawNumber
.skip_time:
    xor  ax, ax
    mov  al, [lives]
    push 236
    push 8
    push ax
    push 2
    call DrawNumber

    push 280
    push 8
    push 4
    call DrawHeart
    mov  ax, 8
    cmp  byte [hp], 2
    jne  .h2
    mov  ax, 4
.h2:
    push 296
    push 8
    push ax
    call DrawHeart
    pop  ax
    ret
UpdateClock:
    inc  byte [tick_acc]
    cmp  byte [tick_acc], 30
    jb   .done
    mov  byte [tick_acc], 0
    cmp  word [time_left], 0
    je   .done
    dec  word [time_left]
    cmp  word [time_left], 0
    jne  .done
    call KillMario              
.done:
    ret
KillMario:
    cmp  byte [game_state], ST_PLAYING
    jne  .ret                   
    mov  byte [game_state], ST_DYING
    mov  word [state_timer], 60 ; ~2 s
    mov  byte [on_ground], 0 
    mov  word [mario_vx], 0
    mov  word [mario_vy], 0
    mov  word [invuln_timer], 0
    cmp  word [mario_y], 176
    jge  .ret                   
    mov  word [mario_vy], DEATH_HOP
.ret:
    ret
HurtMario:
    cmp  byte [form], 1
    jne  .die
    push 0
    call SetForm                ; Super -> Small
    mov  word [invuln_timer], INVULN_FRAMES
    ret
.die:
    call KillMario
    ret
UpdateInvuln:
    cmp  word [invuln_timer], 0
    je   .done
    dec  word [invuln_timer]
.done:
    ret
StompScore:
    push bx
    xor  bx, bx
    mov  bl, [stomp_chain]
    cmp  bl, 10
    jae  .oneup                 ; 11vi stomp: 1-UP
    shl  bx, 1
    push word [chain_pts + bx]
    call AddScore
    inc  byte [stomp_chain]
    jmp  .done
.oneup:
    cmp  byte [lives], 99
    jae  .done
    inc  byte [lives]
.done:
    pop  bx
    ret
MarioVsEnemies:
    push ax
    push cx
    push si
    mov  byte [stomped], 0
    mov  si, enemies
    mov  cx, EN_MAX
.next:
    cmp  word [si + EN_ACTIVE], 0
    je   .skip
    mov  ax, [si + EN_STATE]
    cmp  ax, 1
    je   .go
    cmp  ax, 3
    jb   .skip
.go:
    push si
    call MarioVsEnemy
.skip:
    add  si, EN_SIZE
    loop .next
    pop  si
    pop  cx
    pop  ax
    ret
MarioVsEnemy:
    push bp
    mov  bp, sp
    push ax
    push si
    mov  si, [bp+4]

    mov  ax, [mario_x]
    add  ax, 2
    push ax                     ; x1
    mov  ax, [mario_y]
    sub  ax, [mario_h]
    push ax                     ; y1
    push HIT_W                  ; w1
    push word [mario_h]         ; h1
    push word [si + EN_X]       ; x2
    mov  ax, [si + EN_Y]
    sub  ax, 16
    push ax                     ; y2
    push 16                     ; w2
    push 16                     ; h2
    call RectOverlap
    test al, al
    jz  near .done
        cmp  word [si + EN_STATE], 3
    jne  .not_idle
    cmp  byte [si + EN_TIMER], 0
    jne near .done                 
    push PTS_KICK
    call AddScore               
    mov  word [si + EN_STATE], 4
    mov  byte [si + EN_TIMER], SHELL_GRACE
    mov  word [si + EN_DIR], 1  ; default: right
    mov  ax, [mario_x]
    cmp  ax, [si + EN_X]
    jl   .done                  
    mov  word [si + EN_DIR], -1
    jmp  .done
.not_idle:
    cmp  word [si + EN_STATE], 4
    jne  .check_stomp
    cmp  byte [si + EN_TIMER], 0
    jne  .done                  
.check_stomp:
    cmp  word [mario_vy], 0
    jl   .side                 
    mov  ax, [si + EN_Y]
    sub  ax, 8                 
    cmp  [prev_y], ax
    jg   .side                 

    ; ---- stomp ----
    cmp  word [si + EN_TYPE], 0
    jne  .koopa_stomp
    mov  word [si + EN_STATE], 2        ; Goomba: flat
    mov  byte [si + EN_TIMER], FLAT_FRAMES
    jmp  .stomp_done
.koopa_stomp:
    mov  word [si + EN_STATE], 3        ; Koopa: shell (stationary)
    mov  byte [si + EN_TIMER], SHELL_GRACE
.stomp_done:
    call StompScore
    mov  word [mario_vy], STOMP_V
    cmp  byte [key_table + KEY_SPACE], 0
    je   .bounce
    mov  word [mario_vy], STOMP_V_HOLD
.bounce:
    mov  byte [mario_yf], 0
    mov  byte [stomped], 1
    jmp  .done

.side:
    cmp  byte [stomped], 0      
    jne  .done
    cmp  word [invuln_timer], 0
    jne  .done                  ; blinking: contact ignore
    call HurtMario
.done:
    pop  si
    pop  ax
    pop  bp
    ret  2
UpdateEnemies:
    push cx
    push si
    mov  si, enemies
    mov  cx, EN_MAX
.next:
    cmp  word [si + EN_ACTIVE], 0
    je   .skip
    push si
    call UpdateEnemy
.skip:
    add  si, EN_SIZE
    loop .next
    pop  si
    pop  cx
    ret
UpdateEnemy:
    push bp
    mov  bp, sp
    push ax
    push bx
    push dx
    push si
    mov  si, [bp+4]

    cmp  word [si + EN_STATE], 0
    jne  .walking
    mov  ax, [camera_x]
    add  ax, SCREEN_W + 16
    cmp  [si + EN_X], ax
    jge  near .done
    mov  word [si + EN_STATE], 1

.walking:
    
    mov  ax, [si + EN_X]
    add  ax, 48
    cmp  ax, [camera_x]
    jle  near .remove

   
    cmp  word [si + EN_STATE], 2
    jb   .speed_gate
    jne  .shell
    dec  byte [si + EN_TIMER]   ; flat Goomba
    jnz  near .done
    jmp  near .remove
.shell:
    cmp  byte [si + EN_TIMER], 0
    je   .no_timer
    dec  byte [si + EN_TIMER]   
.no_timer:
    cmp  word [si + EN_STATE], 4
    jne  near .done             ; stationary shell
    jmp  .move_x                ; sliding
.speed_gate:
    ; ---- speed gate (ticks se) ----
    cmp  word [si + EN_TYPE], 0
    jne  .koopa_gate
    test byte [ticks], 1        ; Goomba
    jnz  .vertical
    jmp  .move_x
.koopa_gate:
    mov  al, [ticks]
    and  al, 3
    jz   .vertical              ; Koopa
.move_x:
       mov  bx, [si + EN_X]
    mov  ax, [si + EN_DIR]
    cmp  word [si + EN_STATE], 4
    jne  .step_ok
    mov  dx, ax
    shl  ax, 1
    add  ax, dx                 ; dir * 3
.step_ok:
    add  bx, ax                 
    cmp  bx, 0
    jl   .turn
    cmp  bx, MAP_PIXELS - 16
    jg   .turn
    mov  dx, bx                 
    cmp  word [si + EN_DIR], 0
    jl   .probe
    add  dx, 15
.probe:
    push dx
    mov  ax, [si + EN_Y]
    dec  ax
    push ax
    call IsSolid               
    test al, al
    jnz  .turn
    cmp  word [si + EN_STATE], 1
    jne  .accept                
    cmp  word [si + EN_TYPE], 1
    jne  .enemy_chk
    push dx                    
    push word [si + EN_Y]
    call IsSolid
    test al, al
    jz   .turn
.enemy_chk:
    push si
    push bx
    call HitsEnemy
    test al, al
    jnz  .turn
.accept:
    mov  [si + EN_X], bx
    jmp  .vertical
.turn:
    neg  word [si + EN_DIR]

.vertical:
    mov  ax, [si + EN_VY]
    add  ax, GRAVITY
    cmp  ax, FALL_MAX
    jle  .vy_ok
    mov  ax, FALL_MAX
.vy_ok:
    mov  [si + EN_VY], ax
    add  [si + EN_YF], al
    mov  al, ah
    cbw
    adc  [si + EN_Y], ax

    mov  bx, [si + EN_Y]
    mov  ax, [si + EN_X]
    add  ax, 2
    push ax
    push bx
    call IsSolid
    test al, al
    jnz  .land
    mov  ax, [si + EN_X]
    add  ax, 13
    push ax
    push bx
    call IsSolid
    test al, al
    jz   .gone_check
.land:
    and  bx, 0xFFF0
    mov  [si + EN_Y], bx
    mov  byte [si + EN_YF], 0
    mov  word [si + EN_VY], 0
.gone_check:
    cmp  word [si + EN_STATE], 4
    jne  .pit_check
    push si
    call ShellKills
.pit_check:
    cmp  word [si + EN_Y], 208 
    jl   .done
.remove:
    mov  word [si + EN_ACTIVE], 0
.done:
    pop  si
    pop  dx
    pop  bx
    pop  ax
    pop  bp
    ret  2
ShellKills:
    push bp
    mov  bp, sp
    push ax
    push cx
    push di
    push si
    mov  si, [bp+4]
    mov  di, enemies
    mov  cx, EN_MAX
.next:
    cmp  di, si
    je   .skip                  
    cmp  word [di + EN_ACTIVE], 0
    je   .skip
    mov  ax, [di + EN_STATE]
    cmp  ax, 1
    je   .check
    cmp  ax, 3
    jne  .skip                
.check:
    push word [si + EN_X]       ; x1
    mov  ax, [si + EN_Y]
    sub  ax, 16
    push ax                     ; y1
    push 16                     ; w1
    push 16                     ; h1
    push word [di + EN_X]       ; x2
    mov  ax, [di + EN_Y]
    sub  ax, 16
    push ax                     ; y2
    push 16                     ; w2
    push 16                     ; h2
    call RectOverlap
    test al, al
    jz   .skip
    mov  word [di + EN_ACTIVE], 0
    push PTS_SHELL_KILL
    call AddScore
.skip:
    add  di, EN_SIZE
    loop .next
    pop  si
    pop  di
    pop  cx
    pop  ax
    pop  bp
    ret  2
DrawEnemies:
    push ax
    push cx
    push si
    mov  si, enemies
    mov  cx, EN_MAX
.next:
    cmp  word [si + EN_ACTIVE], 0
    je   .skip
    mov  ax, [si + EN_X]
    sub  ax, [camera_x]
    cmp  ax, -16
    jle  .skip
    cmp  ax, SCREEN_W
    jge  .skip
    push ax
    mov  ax, [si + EN_Y]
    sub  ax, 16
    push ax
    cmp  word [si + EN_STATE], 2
    jne  .not_flat
    push flat_sprite
    push 0
    jmp  .go
.not_flat:
    cmp  word [si + EN_STATE], 3
    jb   .by_type
    push shell_sprite
    push 0
    jmp  .go
.by_type:
    cmp  word [si + EN_TYPE], 0
    jne  .beetle
    push walker_sprite
    push 0
    jmp  .go
.beetle:
    push beetle_sprite          
    xor  ax, ax
    cmp  word [si + EN_DIR], 0
    jle  .flip_ok
    inc  ax                     
.flip_ok:
    push ax
.go:
    call DrawSprite
.skip:
    add  si, EN_SIZE
    loop .next
    pop  si
    pop  cx
    pop  ax
    ret 
DrawScene:
    push COL_SKY
    call ClearBuffer
    call DrawMap
    call DrawMushrooms
    call DrawEnemies
    call DrawMario
    call DrawHUD
    push 0                      ; x
    push 192                    ; y
    push 320                    ; width
    push 8                      ; height
    push 0                      ; colour = black
    call fillrect               
    call WaitVRetrace
    call CopyBufferToScreen
    ret
StatePlaying:
    push ax
    cmp  byte [key_table + KEY_P], 0
    jne  .p_down
    mov  byte [key_lock], 0
    jmp  .not_pause
.p_down:
    cmp  byte [key_lock], 0
    jne  .not_pause
    mov  byte [key_lock], 1
    mov  byte [game_state], ST_PAUSED
    pop  ax
    ret
.not_pause:
    cmp  byte [key_table + DBG_TIME], 0
    je   .no_dbg1
    mov  word [time_left], 5
.no_dbg1:
    cmp  byte [key_table + DBG_COINS], 0
    je   .no_dbg2
    mov  byte [coins], 99
.no_dbg2:
    cmp  byte [key_table + DBG_SUPER], 0
    je   .no_dbg3
    push 1
    call SetForm
.no_dbg3:
    cmp  byte [key_table + DBG_SMALL], 0
    je   .no_dbg4
    push 0
    call SetForm
.no_dbg4:
    call MarioHorizontal
    call MarioCollideX
    mov  ax, [mario_y]
    mov  [prev_y], ax
    call MarioVertical
    call MarioCollideY
    call UpdateMushrooms
    call UpdateEnemies
    call MarioVsEnemies
    call CollectCoin
    call UpdateInvuln
    call UpdateClock
    call CheckFlag
    call UpdateCamera
    call DrawScene
    pop  ax
    ret
StateDying:
    push ax
    mov  ax, [mario_vy]
    add  ax, GRAVITY
    cmp  ax, FALL_MAX
    jle  .vy_ok
    mov  ax, FALL_MAX
.vy_ok:
    mov  [mario_vy], ax
    add  [mario_yf], al
    mov  al, ah
    cbw
    adc  [mario_y], ax          
    call DrawScene
    dec  word [state_timer]
    jnz  .done
    dec  byte [lives]
    jz   .gameover
    mov  byte [game_state], ST_LIFELOST
    mov  word [state_timer], 60 ; ~2 s
    jmp  .done
.gameover:
    mov  byte [game_state], ST_GAMEOVER
.done:
    pop  ax
    ret
StateLifeLost:
    push ax
    push 0
    call ClearBuffer
    push 124
    push 48
    push txt_world11
    push 15
    call DrawText
    push 112
    push 88
    push hero_small
    push 0
    call DrawSprite
    push 144
    push 92
    push txt_x
    push 15
    call DrawText
    xor  ax, ax
    mov  al, [lives]
    push 164
    push 92
    push ax
    push 2
    call DrawNumber
    push 120
    push 124
    push txt_liveslft
    push 14
    call DrawText
    call WaitVRetrace
    call CopyBufferToScreen
    dec  word [state_timer]
    jnz  .done
    call ResetLevel
    mov  byte [game_state], ST_PLAYING
.done:
    pop  ax
    ret
StateGameOver:
    push 0
    call ClearBuffer
    push 40                     
    push 40
    push 240
    push 2
    push 4
    call fillrect
    push 40
    push 118
    push 240
    push 2
    push 4
    call fillrect
    push 40
    push 40
    push 2
    push 80
    push 4
    call fillrect
    push 278
    push 40
    push 2
    push 80
    push 4
    call fillrect

    push 124                    ; GAME OVER
    push 56
    push txt_gameover
    push 4
    call DrawText
    push 100                    ; FINAL SCORE
    push 76
    push txt_final
    push 15
    call DrawText
    push 212                    ; score number
    push 76
    call DrawScore
    push 112                    ; PRESS ENTER
    push 100
    push txt_enter
    push 10
    call DrawText

    call WaitVRetrace
    call CopyBufferToScreen
    cmp  byte [key_table + KEY_ENTER], 0
    je   .done
    mov  byte [key_lock], 1     
    mov  byte [menu_sel], 0
    mov  byte [game_state], ST_TITLE
.done:
    ret
StateTitle:
    push ax
    push COL_SKY
    call ClearBuffer
    push 0                      
    push 160
    push 320
    push 4
    push 50
    call fillrect
    push 0                      
    push 164
    push 320
    push 28
    push 49
    call fillrect
    push 48
    push 144
    push hero_small
    push 0
    call DrawSprite
    push 256
    push 144
    push walker_sprite
    push 0
    call DrawSprite
    push 88                     
    push 92
    push 144
    push 44
    push 0
    call fillrect

    push 108
    push 40
    push txt_title
    push 4
    call DrawText
    push 132
    push 56
    push txt_engine
    push 15
    call DrawText
    push 112
    push 100
    push txt_start
    push 14
    call DrawText
    push 112
    push 116
    push txt_exit
    push 14
    call DrawText

    mov  ax, 100
    cmp  byte [menu_sel], 0
    je   .arrow
    mov  ax, 116
.arrow:
    push 96
    push ax
    push font_arrow
    push 15
    call DrawGlyph
    push 36
    push 176
    push txt_team
    push 15
    call DrawText
    call WaitVRetrace
    call CopyBufferToScreen

    ; ---- input (edge detect) ----
    mov  al, [key_table + KEY_UP]
    or   al, [key_table + KEY_DOWN]
    or   al, [key_table + KEY_ENTER]
    or   al, [key_table + KEY_P]
    jnz  .some_key
    mov  byte [key_lock], 0     
    jmp  .done
.some_key:
    cmp  byte [key_lock], 0
    jne  .done                  
    mov  byte [key_lock], 1
    cmp  byte [key_table + KEY_UP], 0
    jne  .up
    cmp  byte [key_table + KEY_DOWN], 0
    jne  .down
    cmp  byte [key_table + KEY_ENTER], 0
    jne  .enter
    jmp  .done
.up:
    mov  byte [menu_sel], 0
    jmp  .done
.down:
    mov  byte [menu_sel], 1
    jmp  .done
.enter:
    cmp  byte [menu_sel], 0
    jne  .exit
    call NewGame               
    jmp  .done
.exit:
    mov  byte [quit_flag], 1
.done:
    pop  ax
    ret
StatePaused:
    push ax
    push 88                   
    push 80
    push 144
    push 48
    push 0
    call fillrect
    push 136
    push 88
    push txt_paused
    push 14
    call DrawText
    push 92
    push 104
    push txt_resume
    push 15
    call DrawText
    call WaitVRetrace
    call CopyBufferToScreen
    cmp  byte [key_table + KEY_P], 0
    jne  .p_down
    mov  byte [key_lock], 0
    jmp  .done
.p_down:
    cmp  byte [key_lock], 0
    jne  .done
    mov  byte [key_lock], 1
    mov  byte [game_state], ST_PLAYING
.done:
    pop  ax
    ret
SaveEnemies:
    push ax
    push cx
    push si
    push di
    push es
    mov  ax, ds
    mov  es, ax
    mov  si, enemies
    mov  di, enemies_orig
    mov  cx, EN_MAX * EN_SIZE
    cld
    rep  movsb
    pop  es
    pop  di
    pop  si
    pop  cx
    pop  ax
    ret
ResetLevel:
    push ax
    push cx
    push si
    push di
    push es
    call ResetMap
    mov  ax, ds
    mov  es, ax
    cld
    mov  si, enemies_orig
    mov  di, enemies
    mov  cx, EN_MAX * EN_SIZE
    rep  movsb                 
    mov  di, mushrooms
    mov  cx, MUSH_MAX * MU_SIZE
    xor  al, al
    rep  stosb                  ; mushrooms clean
    push 0
    call SetForm                ; Small, HP 1
    mov  word [mario_x], 32
    mov  byte [mario_xf], 0
    mov  word [mario_y], 160
    mov  byte [mario_yf], 0
    mov  word [prev_y], 160
    mov  word [mario_vx], 0
    mov  word [mario_vy], 0
    mov  word [camera_x], 0
    mov  word [time_left], 300
    mov  byte [tick_acc], 0
    mov  word [invuln_timer], 0
    mov  byte [stomp_chain], 0
    mov  byte [on_ground], 0
    mov  byte [jump_lock], 0
    mov  byte [facing], 0
    pop  es
    pop  di
    pop  si
    pop  cx
    pop  ax
    ret
NewGame:
    mov  word [score_lo], 0
    mov  word [score_hi], 0
    mov  byte [coins], 0
    mov  byte [lives], 3
    call ResetLevel
    mov  byte [game_state], ST_PLAYING
    ret
DrawHeart:
    push bp
    mov  bp, sp
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es

    mov  es, [fb_seg]
    mov  ax, [bp+6]
    mov  di, ax
    shl  ax, 8
    shl  di, 6
    add  di, ax
    add  di, [bp+8]
    mov  si, heart_bitmap
    mov  ah, [bp+4]             ; AH = colour
    xor  dx, dx
.row_loop:
    mov  bx, dx
    mov  al, [bx + si]
    push di
    mov  cx, 8
.col_loop:
    shl  al, 1
    jnc  .skip
    mov  [es:di], ah
.skip:
    inc  di
    dec  cx
    jnz  .col_loop
    pop  di
    add  di, 320
    inc  dx
    cmp  dx, 8
    jb   .row_loop

    pop  es
    pop  di
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    pop  bp
    ret  6
CheckFlag:
    cmp  byte [game_state], ST_PLAYING
    jne  .skip
    push ax
    push bx
    mov  ax, [mario_x]
    add  ax, 14
    cmp  ax, FLAG_X
    jl   .done                
    ; ---- feet ki row se points ----
    mov  bx, [mario_y]
    dec  bx
    shr  bx, 4                  ; row
    cmp  bx, 2
    jae  .row_lo
    mov  bx, 2                
.row_lo:
    cmp  bx, 9
    jbe  .row_ok
    mov  bx, 9
.row_ok:
    shl  bx, 1
    mov  ax, [flag_pts + bx]
    mov  [win_pts], ax
    push ax
    call AddScore               
    mov  byte [game_state], ST_WIN
    mov  word [state_timer], 60 ; ~2 s: slide (30) + walk (30)
    mov  word [mario_vx], 0
    mov  word [mario_vy], 0
    mov  word [invuln_timer], 0
    mov  ax, FLAG_X
    sub  ax, 6                  
    mov  [mario_x], ax
.done:
    pop  bx
    pop  ax
.skip:
    ret
StateWin:
    push ax
    cmp  word [state_timer], 30
    jbe  .walk
    cmp  word [mario_y], POLE_BASE_Y
    jge  .draw
    add  word [mario_y], 4
    cmp  word [mario_y], POLE_BASE_Y
    jle  .draw
    mov  word [mario_y], POLE_BASE_Y
    jmp  .draw
.walk:
    mov  word [mario_y], 160    
.walk_x:
    cmp  word [mario_x], FLAG_X + 24
    jge  .draw
    inc  word [mario_x]         
.draw:
    call UpdateCamera
    call DrawScene
    dec  word [state_timer]
    jnz  .done
    call CalcBonus
    mov  byte [game_state], ST_COMPLETE
.done:
    pop  ax
    ret
CalcBonus:
    push ax
    push dx
    mov  ax, [score_lo]
    mov  [pre_lo], ax           
    mov  ax, [score_hi]
    mov  [pre_hi], ax
    mov  ax, [time_left]
    mov  dx, 50
    mul  dx
    mov  [bonus_lo], ax
    push ax
    call AddScore
    pop  dx
    pop  ax
    ret
StateComplete:
    push ax
    push 0
    call ClearBuffer
    push 96
    push 16
    push txt_complete
    push 14
    call DrawText

    push 64                    
    push 48
    push txt_score
    push 15
    call DrawText
    push word [score_lo]        
    push word [score_hi]
    mov  ax, [pre_lo]
    mov  [score_lo], ax
    mov  ax, [pre_hi]
    mov  [score_hi], ax
    push 176
    push 48
    call DrawScore
    pop  word [score_hi]        
    pop  word [score_lo]

    push 64
    push 68
    push txt_coins
    push 15
    call DrawText
    xor  ax, ax
    mov  al, [coins]
    push 176
    push 68
    push ax
    push 2
    call DrawNumber

    push 64
    push 88
    push txt_timeleft
    push 15
    call DrawText
    push 176
    push 88
    push word [time_left]
    push 3
    call DrawNumber

    push 64
    push 108
    push txt_bonus
    push 15
    call DrawText
    push 176
    push 108
    push word [bonus_lo]
    push 5
    call DrawNumber

    push 64                     ; FINAL SCORE
    push 128
    push txt_final
    push 14
    call DrawText
    push 176
    push 128
    call DrawScore

    push 96
    push 164
    push txt_enter
    push 10
    call DrawText

    call WaitVRetrace
    call CopyBufferToScreen
    cmp  byte [key_table + KEY_ENTER], 0
    je   .done
    mov  byte [key_lock], 1
    mov  byte [game_state], ST_TITLE
    mov  byte [menu_sel], 0
.done:
    pop  ax
    ret
InitPalette:
    push ax
    push bx
    push cx
    push dx
    push si
    mov  si, pal_table
.next:
    mov  bl, [si]
    cmp  bl, 0xFF
    je   .done
    xor  bh, bh
    mov  dh, [si+1]             ; red
    mov  ch, [si+2]             ; green
    mov  cl, [si+3]             ; blue
    mov  ax, 0x1010             ; set one DAC register
    int  0x10
    add  si, 4
    jmp  .next
.done:
    pop  si
    pop  dx
    pop  cx
    pop  bx
    pop  ax
    ret
HitsEnemy:
    push bp
    mov  bp, sp
    push bx
    push cx
    push si
    push di
    mov  si, [bp+6]
    mov  di, enemies
    mov  cx, EN_MAX
.next:
    cmp  di, si
    je   .skip
    cmp  word [di + EN_ACTIVE], 0
    je   .skip
    cmp  word [di + EN_STATE], 1
    jne  .skip
    mov  bx, [di + EN_X]
    sub  bx, [bp+4]
    jns  .px
    neg  bx
.px:
    cmp  bx, 14
    jae  .skip
    mov  bx, [di + EN_Y]
    sub  bx, [si + EN_Y]
    jns  .py
    neg  bx
.py:
    cmp  bx, 12
    jae  .skip
    mov  al, 1
    jmp  .out
.skip:
    add  di, EN_SIZE
    loop .next
    xor  al, al
.out:
    pop  di
    pop  si
    pop  cx
    pop  bx
    pop  bp
    ret  4
fb_seg: dw 0
map_orig:
    ; ---- row 0 (HUD) ----
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S     ; cols 0-19
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S     ; cols 20-39
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S     ; cols 40-59
    ; ---- row 1 ----
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S
    ; ---- row 2 (flag pole top) ----
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,F,S,S
    ; ---- row 3 ----
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,F,S,S
    ; ---- row 4 ----
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,F,S,S
    ; ---- row 5 ----
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,F,S,S
    ; ---- row 6 (blocks, stair top) ----
       db S,S,S,S,S,S,S,S,B,B,B,Q,B,M,B,S,S,S,S,S
    db S,S,S,S,S,S,S,S,S,S,M,S,S,S,S,S,B,Q,B,Q
       db B,S,S,S,B,B,B,S,S,S,S,S,T,S,S,S,S,F,S,S
    ; ---- row 7 (coins, pipe 2 top, stairs) ----
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S
        db C,C,C,S,S,S,S,S,S,S,S,S,S,PIPE_TL,PIPE_TR,S,S,S,S,S
    db S,S,C,C,S,C,C,C,S,S,S,T,T,S,S,S,S,F,S,S
    ; ---- row 8 (pipe 1 top, pipe 2 body, stairs, coins) ----
        db S,S,S,S,C,S,C,S,S,S,S,S,S,S,S,S,S,S,S,S
    db S,S,S,S,S,S,PIPE_TL,PIPE_TR,S,S,S,S,S,PBL,PBR,S,S,S,S,S
    db S,S,S,S,S,S,S,S,S,S,T,T,T,S,S,S,S,F,CW,CW
    ; ---- row 9 (Mario yahan khara hota hai) ----
    db S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S,S
    db S,S,S,S,S,S,PBL,PBR,S,S,S,S,S,PBL,PBR,S,S,S,S,S
    db S,S,S,S,S,S,S,S,S,T,T,T,T,S,S,S,S,T,CD,CW
    ; ---- row 10 (ground, pit 1 cols 20-22, pit 2 cols 42-43) ----
    db G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G
    db S,S,S,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G
    db G,G,S,S,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G
    ; ---- row 11 (same as row 10) ----
    db G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G
    db S,S,S,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G
    db G,G,S,S,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G,G
map_work:    times MAP_SIZE db 0
camera_x: dw 0
row_base: dw 0
spr_col dw 0
old_kb_off dw 0
old_kb_seg dw 0
key_table:                      ; 128 bytes, 1 = held
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
old_tm_off: dw 0
old_tm_seg: dw 0
ticks:      dw 0 
pit_acc     dw 0
prev_y dw 160
stomped db 0
chain_pts dw 100,200,400,500,800,1000,2000,4000,5000,8000
; ---- hero data ----
mario_x      dw 32              ; world x (whole pixels)
mario_xf     db 0               ; x fraction
mario_y      dw 160             ; world y of FEET (whole pixels)
mario_yf     db 0
mario_vx     dw 0               ; 8.8 signed
mario_vy     dw 0               ; 8.8 signed
on_ground    db 0
facing       db 0               ; 0 = right, 1 = left
jump_lock    db 0
form         db 0               ; 0 = Small, 1 = Super
hp           db 1
stomp_chain  db 0
invuln_timer dw 0
mario_h      dw 16
cam_off dw 0
font_digits:
    db 0x3C,0x66,0x6E,0x76,0x66,0x66,0x3C,0x00   ; 0
    db 0x18,0x38,0x18,0x18,0x18,0x18,0x7E,0x00   ; 1
    db 0x3C,0x66,0x06,0x0C,0x18,0x30,0x7E,0x00   ; 2
    db 0x3C,0x66,0x06,0x1C,0x06,0x66,0x3C,0x00   ; 3
    db 0x0C,0x1C,0x3C,0x6C,0x7E,0x0C,0x0C,0x00   ; 4
    db 0x7E,0x60,0x7C,0x06,0x06,0x66,0x3C,0x00   ; 5
    db 0x3C,0x60,0x7C,0x66,0x66,0x66,0x3C,0x00   ; 6
    db 0x7E,0x06,0x0C,0x18,0x30,0x30,0x30,0x00   ; 7
    db 0x3C,0x66,0x66,0x3C,0x66,0x66,0x3C,0x00   ; 8
    db 0x3C,0x66,0x66,0x3E,0x06,0x0C,0x38,0x00   ; 9
score_lo  dw 0
score_hi  dw 0
coins     db 0
lives     db 3
time_left dw 300
tick_acc  db 0
tmp_lo dw 0
tmp_hi dw 0
mushrooms:   times MUSH_MAX * MU_SIZE db 0
mush_sprite:                    ; original design
    db 0,0,0,0,0,0,5,5,5,5,0,0,0,0,0,0
    db 0,0,0,0,5,5,5,5,5,5,5,5,0,0,0,0
    db 0,0,0,5,5,15,15,5,5,5,5,5,5,0,0,0
    db 0,0,5,5,5,15,15,5,5,5,5,5,5,5,0,0
    db 0,5,5,5,5,5,5,5,5,15,15,5,5,5,5,0
    db 0,5,5,5,5,5,5,5,5,15,15,5,5,5,5,0
    db 5,5,15,5,5,5,5,5,5,5,5,5,5,15,5,5
    db 5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
    db 0,5,5,5,5,5,5,5,5,5,5,5,5,5,5,0
    db 0,0,0,0,7,7,7,7,7,7,7,7,0,0,0,0
    db 0,0,0,7,7,8,7,7,7,7,8,7,7,0,0,0
    db 0,0,0,7,7,8,7,7,7,7,8,7,7,0,0,0
    db 0,0,0,7,7,7,7,7,7,7,7,7,7,0,0,0
    db 0,0,0,7,7,7,7,8,8,7,7,7,7,0,0,0
    db 0,0,0,0,7,7,7,7,7,7,7,7,0,0,0,0
    db 0,0,0,0,0,7,7,7,7,7,7,0,0,0,0,0
enemies:                        ; active, type, state, x, y, dir, vy ; yf, pad
    dw 1,0,0,176,160,-1,0       ; Goomba 1
    db 0,0
    dw 1,0,0,272,160,-1,0       ; Goomba 2
    db 0,0
    dw 1,0,0,576,160,-1,0       ; Goomba 3
    db 0,0
    dw 1,0,0,752,160,-1,0       ; Goomba 4
    db 0,0
    dw 1,1,0,480,160,-1,0       ; Koopa 1
    db 0,0
    dw 1,1,0,624,160,-1,0       ; Koopa 2
    db 0,0
walker_sprite:                  
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,2,2,2,0,0,2,2,2,0,0,0,0
    db 0,0,0,2,15,15,15,2,2,15,15,15,2,0,0,0
    db 0,0,0,2,15,1,15,2,2,15,1,15,2,0,0,0
    db 0,0,0,2,10,10,10,10,10,10,10,10,2,0,0,0
    db 0,0,2,10,10,10,10,10,10,10,10,10,10,2,0,0
    db 0,2,10,10,10,10,10,10,10,10,10,10,10,10,2,0
    db 0,2,10,10,2,10,10,10,10,10,10,2,10,10,2,0
    db 2,10,10,10,10,10,10,10,10,10,10,10,10,10,10,2
    db 2,10,10,10,10,10,10,10,10,10,10,10,10,10,10,2
    db 2,10,10,10,10,2,2,2,2,2,2,10,10,10,10,2
    db 2,10,10,10,10,10,10,10,10,10,10,10,10,10,10,2
    db 0,2,10,10,10,10,10,10,10,10,10,10,10,10,2,0
    db 0,0,2,2,10,10,10,10,10,10,10,10,2,2,0,0
    db 0,0,0,0,2,2,2,2,2,2,2,2,0,0,0,0
beetle_sprite:                  ; original
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,1,1,1,1,1,1,0,0,0,0
    db 0,0,0,0,0,1,3,3,11,11,3,3,1,0,0,0
    db 0,0,0,0,1,3,3,11,11,3,3,3,3,1,0,0
    db 0,0,0,1,3,3,1,3,3,1,3,3,3,3,1,0
    db 0,0,0,1,3,1,3,3,3,3,1,3,3,3,1,0
    db 0,0,0,1,3,3,3,1,3,3,3,3,1,3,1,0
    db 0,14,14,1,1,3,3,3,3,3,3,3,3,1,1,0
    db 14,14,15,14,1,1,1,1,1,1,1,1,1,1,0,0
    db 14,14,1,14,14,14,14,14,14,14,14,14,14,0,0,0
    db 0,14,14,14,14,14,14,14,14,14,14,14,0,0,0,0
    db 0,0,0,14,14,14,14,14,14,14,14,0,0,0,0,0
    db 0,0,0,6,6,0,0,0,0,0,6,6,0,0,0,0
    db 0,0,6,6,6,0,0,0,0,6,6,6,0,0,0,0
    db 0,0,6,6,6,0,0,0,0,6,6,6,0,0,0,0
    db 0,6,6,6,0,0,0,0,0,0,6,6,6,0,0,0
flat_sprite:                   
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,2,2,2,2,2,2,0,0,0,0,0
    db 0,0,2,2,2,10,10,10,10,10,10,2,2,2,0,0
    db 0,2,10,10,15,1,10,10,10,10,1,15,10,10,2,0
    db 2,10,10,10,10,10,10,10,10,10,10,10,10,10,10,2
    db 2,10,10,10,10,10,2,2,2,2,10,10,10,10,10,2
    db 0,2,2,2,2,2,2,2,2,2,2,2,2,2,2,0
shell_sprite:                
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    db 0,0,0,0,0,1,1,1,1,1,1,0,0,0,0,0
    db 0,0,0,0,1,3,3,11,11,3,3,1,0,0,0,0
    db 0,0,0,1,3,3,11,11,3,3,3,3,1,0,0,0
    db 0,0,1,3,3,1,3,3,3,1,3,3,3,1,0,0
    db 0,1,3,3,1,3,3,3,3,3,1,3,3,3,1,0
    db 1,3,3,3,3,3,3,3,3,3,3,3,3,3,3,1
    db 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1
    db 0,14,14,14,14,14,14,14,14,14,14,14,14,14,14,0
    db 0,0,14,14,14,14,14,14,14,14,14,14,14,14,0,0
    db 0,0,0,0,14,14,14,14,14,14,14,14,0,0,0,0
game_state   db 0
state_timer  dw 0
state_table  dw StatePlaying, StateDying, StateLifeLost, StateGameOver, StateTitle, StatePaused, StateWin, StateComplete
heart_bitmap db 0x66,0xFF,0xFF,0xFF,0x7E,0x3C,0x18,0x00
enemies_orig times EN_MAX * EN_SIZE db 0
font_letters:
    db 0x18,0x3C,0x66,0x66,0x7E,0x66,0x66,0x00   ; A
    db 0x7C,0x66,0x66,0x7C,0x66,0x66,0x7C,0x00   ; B
    db 0x3C,0x66,0x60,0x60,0x60,0x66,0x3C,0x00   ; C
    db 0x78,0x6C,0x66,0x66,0x66,0x6C,0x78,0x00   ; D
    db 0x7E,0x60,0x60,0x78,0x60,0x60,0x7E,0x00   ; E
    db 0x7E,0x60,0x60,0x78,0x60,0x60,0x60,0x00   ; F
    db 0x3C,0x66,0x60,0x6E,0x66,0x66,0x3E,0x00   ; G
    db 0x66,0x66,0x66,0x7E,0x66,0x66,0x66,0x00   ; H
    db 0x3C,0x18,0x18,0x18,0x18,0x18,0x3C,0x00   ; I
    db 0x1E,0x0C,0x0C,0x0C,0x0C,0x6C,0x38,0x00   ; J
    db 0x66,0x6C,0x78,0x70,0x78,0x6C,0x66,0x00   ; K
    db 0x60,0x60,0x60,0x60,0x60,0x60,0x7E,0x00   ; L
    db 0x63,0x77,0x7F,0x6B,0x63,0x63,0x63,0x00   ; M
    db 0x66,0x76,0x7E,0x7E,0x6E,0x66,0x66,0x00   ; N
    db 0x3C,0x66,0x66,0x66,0x66,0x66,0x3C,0x00   ; O
    db 0x7C,0x66,0x66,0x7C,0x60,0x60,0x60,0x00   ; P
    db 0x3C,0x66,0x66,0x66,0x6A,0x6C,0x36,0x00   ; Q
    db 0x7C,0x66,0x66,0x7C,0x6C,0x66,0x66,0x00   ; R
    db 0x3C,0x66,0x60,0x3C,0x06,0x66,0x3C,0x00   ; S
    db 0x7E,0x18,0x18,0x18,0x18,0x18,0x18,0x00   ; T
    db 0x66,0x66,0x66,0x66,0x66,0x66,0x3C,0x00   ; U
    db 0x66,0x66,0x66,0x66,0x66,0x3C,0x18,0x00   ; V
    db 0x63,0x63,0x63,0x6B,0x7F,0x77,0x63,0x00   ; W
    db 0x66,0x66,0x3C,0x18,0x3C,0x66,0x66,0x00   ; X
    db 0x66,0x66,0x66,0x3C,0x18,0x18,0x18,0x00   ; Y
    db 0x7E,0x06,0x0C,0x18,0x30,0x60,0x7E,0x00   ; Z
font_arrow:
    db 0x00,0x60,0x30,0x18,0x30,0x60,0x00,0x00
menu_sel     db 0               ; 0 = START, 1 = EXIT
key_lock     db 0               ; ek press = ek action (edge detect)
quit_flag    db 0
txt_title    db "SUPER MARIO", 0
txt_engine   db "ENGINE", 0
txt_start    db "START GAME", 0
txt_exit     db "EXIT", 0
txt_paused   db "PAUSED", 0
txt_resume   db "PRESS P TO RESUME", 0
txt_gameover db "GAME OVER", 0
txt_final    db "FINAL SCORE", 0
txt_enter    db "PRESS ENTER", 0
flag_pts     dw 0,0,5000,5000,2000,800,400,400,100,100
win_pts      dw 0                
bonus_lo     dw 0
txt_complete db "LEVEL COMPLETE", 0
txt_score    db "SCORE", 0
txt_coins    db "COINS", 0
txt_timeleft db "TIME LEFT", 0
txt_bonus    db "TIME BONUS", 0
pre_lo dw 0
pre_hi dw 0
blit_w        dw 0
txt_world11   db "WORLD 1-1", 0
txt_worldlbl  db "WORLD", 0
txt_w11       db "1-1", 0
txt_time      db "TIME", 0
txt_lives     db "LIVES", 0
txt_hp        db "HP", 0
txt_x         db "X", 0
txt_liveslft  db "LIVES LEFT", 0
txt_team db "ABDUR REHMAN - SAMEER - WAJEEHA", 0
%include "art.asm"