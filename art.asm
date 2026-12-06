; ============================================================
; art.asm : hero sprites, tile sprites, palette, dash glyph
;
; Included at the end of mario.asm with:  %include "art.asm"
;
; Every sprite is stored row by row, one 'db' line per pixel row,
; 16 bytes per row. Each byte is a palette colour index.
;   - Colour index 0 (c_tp) is transparent: DrawSprite skips it.
;   - Tiles are drawn with DrawTileBlit, so they are opaque.
;   - Small Mario and enemies are 16x16 (256 bytes).
;   - Super Mario is two 16x16 halves (top and legs) drawn
;     one above the other, so he is 16x32 on screen.
; No macros are used: every row is written out in full.
; ============================================================

; ------------------------------------------------------------
; Colour names (indexes into the VGA DAC palette)
; Entries 40..56 are programmed by InitPalette from pal_table.
; Entries 14 and 15 come from the default VGA palette.
; ------------------------------------------------------------
c_tp equ 0            ; transparent / black
c_bk equ 0            ; black (castle door)
c_sk equ 40           ; skin
c_rd equ 41           ; Mario red
c_bu equ 42           ; Mario blue
c_sh equ 43           ; shoe brown
c_hr equ 44           ; hair brown
c_bo equ 45           ; brick orange
c_bm equ 46           ; mortar / dark outline
c_qg equ 47           ; "?" block gold
c_qd equ 48           ; "?" block dark gold
c_dt equ 49           ; dirt
c_gr equ 50           ; grass
c_pl equ 51           ; pipe light green
c_pd equ 52           ; pipe dark green
c_sn equ 53           ; stair block tan
c_sd equ 54           ; stair block dark edge
c_sy equ 55           ; sky (same as COL_SKY)
c_pm equ 56           ; pipe middle green
c_yl equ 14           ; yellow (default VGA palette)
c_wh equ 15           ; white  (default VGA palette)

; ------------------------------------------------------------
; Palette table read by InitPalette.
; Each entry: colour index, red, green, blue (each 0..63).
; 0xFF marks the end of the table.
; ------------------------------------------------------------
pal_table:
    db 40,63,47,32      ; skin
    db 41,58,10,6       ; red
    db 42,8,16,56       ; blue
    db 43,28,14,4       ; shoe brown
    db 44,22,10,2       ; hair brown
    db 45,50,22,8       ; brick orange
    db 46,14,6,2        ; mortar
    db 47,63,46,8       ; gold
    db 48,40,22,4       ; dark gold
    db 49,46,26,8       ; dirt
    db 50,12,46,8       ; grass
    db 51,20,63,20      ; pipe light
    db 52,4,30,6        ; pipe dark
    db 53,50,38,18      ; stair tan
    db 54,24,16,6       ; stair dark
    db 55,23,37,63      ; sky blue
    db 56,10,50,14      ; pipe middle
    db 0xFF             ; end of table

; ------------------------------------------------------------
; 8x8 bitmap of the '-' character (used by DrawText for "1-1")
; Each byte is one row, bit 7 = leftmost pixel.
; ------------------------------------------------------------
font_dash:
    db 0x00,0x00,0x00,0x7E,0x00,0x00,0x00,0x00

; ============================================================
; Small Mario (16x16)
; ============================================================

hero_small:                      ; standing pose
    db c_tp,c_tp,c_tp,c_tp,c_tp,c_rd,c_rd,c_rd,c_rd,c_rd,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_hr,c_hr,c_hr,c_sk,c_sk,c_hr,c_sk,c_tp,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_hr,c_sk,c_hr,c_sk,c_sk,c_sk,c_hr,c_sk,c_sk,c_sk,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_hr,c_sk,c_hr,c_hr,c_sk,c_sk,c_sk,c_hr,c_sk,c_sk,c_sk,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_hr,c_hr,c_sk,c_sk,c_sk,c_sk,c_hr,c_hr,c_hr,c_hr,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_tp,c_sk,c_sk,c_sk,c_sk,c_sk,c_sk,c_sk,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_rd,c_rd,c_bu,c_rd,c_rd,c_rd,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_rd,c_rd,c_rd,c_bu,c_rd,c_rd,c_bu,c_rd,c_rd,c_rd,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_rd,c_rd,c_rd,c_rd,c_bu,c_bu,c_bu,c_bu,c_rd,c_rd,c_rd,c_rd,c_tp,c_tp
    db c_tp,c_tp,c_sk,c_sk,c_rd,c_bu,c_yl,c_bu,c_bu,c_yl,c_bu,c_rd,c_sk,c_sk,c_tp,c_tp
    db c_tp,c_tp,c_sk,c_sk,c_sk,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_sk,c_sk,c_sk,c_tp,c_tp
    db c_tp,c_tp,c_sk,c_sk,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_sk,c_sk,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_tp,c_tp,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_sh,c_sh,c_sh,c_tp,c_tp,c_tp,c_tp,c_sh,c_sh,c_sh,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_sh,c_sh,c_sh,c_sh,c_tp,c_tp,c_tp,c_tp,c_sh,c_sh,c_sh,c_sh,c_tp,c_tp

hero_small_run:                      ; running pose (alternates with standing while moving)
    db c_tp,c_tp,c_tp,c_tp,c_tp,c_rd,c_rd,c_rd,c_rd,c_rd,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_hr,c_hr,c_hr,c_sk,c_sk,c_hr,c_sk,c_tp,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_hr,c_sk,c_hr,c_sk,c_sk,c_sk,c_hr,c_sk,c_sk,c_sk,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_hr,c_sk,c_hr,c_hr,c_sk,c_sk,c_sk,c_hr,c_sk,c_sk,c_sk,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_hr,c_hr,c_sk,c_sk,c_sk,c_sk,c_hr,c_hr,c_hr,c_hr,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_tp,c_sk,c_sk,c_sk,c_sk,c_sk,c_sk,c_sk,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_rd,c_rd,c_bu,c_rd,c_rd,c_rd,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_rd,c_rd,c_rd,c_bu,c_rd,c_rd,c_bu,c_rd,c_rd,c_rd,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_rd,c_rd,c_rd,c_rd,c_bu,c_bu,c_bu,c_bu,c_rd,c_rd,c_rd,c_rd,c_tp,c_tp
    db c_tp,c_tp,c_sk,c_sk,c_rd,c_bu,c_yl,c_bu,c_bu,c_yl,c_bu,c_rd,c_sk,c_sk,c_tp,c_tp
    db c_tp,c_tp,c_sk,c_sk,c_sk,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_sk,c_sk,c_sk,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_sk,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_sk,c_sk,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_bu,c_bu,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_sh,c_sh,c_sh,c_sh,c_tp,c_tp,c_tp,c_tp,c_tp,c_sh,c_sh,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_sh,c_sh,c_sh,c_tp,c_tp,c_tp,c_tp,c_tp,c_sh,c_sh,c_sh,c_sh,c_tp

hero_small_jump:                      ; jumping pose (arm raised, legs tucked)
    db c_tp,c_tp,c_tp,c_tp,c_tp,c_rd,c_rd,c_rd,c_rd,c_rd,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_hr,c_hr,c_hr,c_sk,c_sk,c_hr,c_sk,c_tp,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_hr,c_sk,c_hr,c_sk,c_sk,c_sk,c_hr,c_sk,c_sk,c_sk,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_hr,c_sk,c_hr,c_hr,c_sk,c_sk,c_sk,c_hr,c_sk,c_sk,c_sk,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_hr,c_hr,c_sk,c_sk,c_sk,c_sk,c_hr,c_hr,c_hr,c_hr,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_tp,c_sk,c_sk,c_sk,c_sk,c_sk,c_sk,c_sk,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_rd,c_rd,c_bu,c_rd,c_rd,c_rd,c_tp,c_sk,c_sk,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_rd,c_rd,c_rd,c_bu,c_rd,c_rd,c_bu,c_rd,c_rd,c_sk,c_sk,c_tp,c_tp
    db c_tp,c_tp,c_sk,c_sk,c_rd,c_rd,c_bu,c_bu,c_bu,c_bu,c_rd,c_rd,c_rd,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_sk,c_sk,c_rd,c_bu,c_yl,c_bu,c_bu,c_yl,c_bu,c_rd,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp
    db c_tp,c_tp,c_sh,c_sh,c_bu,c_bu,c_bu,c_tp,c_tp,c_bu,c_bu,c_bu,c_sh,c_sh,c_tp,c_tp
    db c_tp,c_tp,c_sh,c_sh,c_sh,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_sh,c_sh,c_sh,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp

; ============================================================
; Super Mario (16x32) = top half + legs half
; DrawMario draws the top at (feet - 32) and the legs 16 px lower.
; ============================================================

hero_super_top:                      ; upper half: cap, face, shirt and arms (16 rows)
    db c_tp,c_tp,c_tp,c_tp,c_tp,c_rd,c_rd,c_rd,c_rd,c_rd,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_hr,c_hr,c_hr,c_sk,c_sk,c_hr,c_sk,c_tp,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_hr,c_sk,c_hr,c_sk,c_sk,c_sk,c_hr,c_sk,c_sk,c_sk,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_hr,c_sk,c_hr,c_hr,c_sk,c_sk,c_sk,c_hr,c_sk,c_sk,c_sk,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_hr,c_sk,c_hr,c_hr,c_sk,c_sk,c_sk,c_hr,c_sk,c_sk,c_sk,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_hr,c_hr,c_sk,c_sk,c_sk,c_sk,c_hr,c_hr,c_hr,c_hr,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_tp,c_sk,c_sk,c_sk,c_sk,c_sk,c_sk,c_sk,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_tp,c_sk,c_sk,c_sk,c_sk,c_sk,c_sk,c_sk,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_rd,c_rd,c_bu,c_rd,c_rd,c_rd,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_rd,c_rd,c_rd,c_bu,c_rd,c_rd,c_bu,c_rd,c_rd,c_rd,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_rd,c_rd,c_rd,c_rd,c_bu,c_bu,c_bu,c_bu,c_rd,c_rd,c_rd,c_rd,c_tp,c_tp
    db c_tp,c_tp,c_sk,c_sk,c_rd,c_bu,c_yl,c_bu,c_bu,c_yl,c_bu,c_rd,c_sk,c_sk,c_tp,c_tp
    db c_tp,c_tp,c_sk,c_sk,c_sk,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_sk,c_sk,c_sk,c_tp,c_tp
    db c_tp,c_tp,c_sk,c_sk,c_sk,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_sk,c_sk,c_sk,c_tp,c_tp

hero_super_topj:                      ; upper half in the air: one arm raised (16 rows)
    db c_tp,c_tp,c_tp,c_tp,c_tp,c_rd,c_rd,c_rd,c_rd,c_rd,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_rd,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_hr,c_hr,c_hr,c_sk,c_sk,c_hr,c_sk,c_tp,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_hr,c_sk,c_hr,c_sk,c_sk,c_sk,c_hr,c_sk,c_sk,c_sk,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_hr,c_sk,c_hr,c_hr,c_sk,c_sk,c_sk,c_hr,c_sk,c_sk,c_sk,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_hr,c_sk,c_hr,c_hr,c_sk,c_sk,c_sk,c_hr,c_sk,c_sk,c_sk,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_hr,c_hr,c_sk,c_sk,c_sk,c_sk,c_hr,c_hr,c_hr,c_hr,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_tp,c_sk,c_sk,c_sk,c_sk,c_sk,c_sk,c_sk,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_tp,c_sk,c_sk,c_sk,c_sk,c_sk,c_sk,c_sk,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_rd,c_rd,c_bu,c_rd,c_rd,c_rd,c_tp,c_sk,c_sk,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_rd,c_rd,c_rd,c_bu,c_rd,c_rd,c_bu,c_rd,c_rd,c_sk,c_sk,c_tp,c_tp
    db c_tp,c_tp,c_sk,c_sk,c_rd,c_rd,c_bu,c_bu,c_bu,c_bu,c_rd,c_rd,c_rd,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_sk,c_sk,c_rd,c_bu,c_yl,c_bu,c_bu,c_yl,c_bu,c_rd,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp

hero_super_legs:                      ; lower half standing: trousers and shoes (16 rows)
    db c_tp,c_tp,c_sk,c_sk,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_sk,c_sk,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_sh,c_sh,c_sh,c_sh,c_sh,c_tp,c_tp,c_sh,c_sh,c_sh,c_sh,c_sh,c_tp,c_tp
    db c_tp,c_tp,c_sh,c_sh,c_sh,c_sh,c_sh,c_sh,c_tp,c_sh,c_sh,c_sh,c_sh,c_sh,c_sh,c_tp

hero_super_legr:                      ; lower half running: legs slightly apart (16 rows)
    db c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp
    db c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp
    db c_tp,c_tp,c_sh,c_sh,c_sh,c_sh,c_tp,c_tp,c_tp,c_tp,c_sh,c_sh,c_sh,c_sh,c_tp,c_tp
    db c_tp,c_tp,c_sh,c_sh,c_sh,c_sh,c_tp,c_tp,c_tp,c_tp,c_sh,c_sh,c_sh,c_sh,c_tp,c_tp

hero_super_legj:                      ; lower half jumping: wide open legs (16 rows)
    db c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp
    db c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp
    db c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu
    db c_tp,c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu
    db c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu
    db c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu
    db c_tp,c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu
    db c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu
    db c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu
    db c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu
    db c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu
    db c_bu,c_bu,c_bu,c_bu,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_bu,c_bu,c_bu,c_bu
    db c_sh,c_sh,c_sh,c_sh,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_sh,c_sh,c_sh,c_sh,c_sh
    db c_sh,c_sh,c_sh,c_sh,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_tp,c_sh,c_sh,c_sh,c_sh,c_sh

; ============================================================
; Tile sprites (16x16, opaque)
; ============================================================

; Lookup table indexed by tile code (see the tile code EQUs in mario.asm).
; DrawMap reads the sprite address with: [tile_sprites + code*2]
; Code 0 = sky (nothing drawn). Code 13 (castle wall) reuses the
; brick sprite and code 14 is the castle door.
tile_sprites:
    dw 0, spr_ground, spr_brick, spr_q, spr_q, spr_empty
    dw spr_ptl, spr_ptr, spr_pbl, spr_pbr, spr_stair
    dw spr_coin, spr_pole, spr_brick, spr_cdoor

spr_ground:                      ; ground with grass on top (map row 10)
    db c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr
    db c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr,c_gr
    db c_gr,c_gr,c_gr,c_dt,c_gr,c_gr,c_gr,c_gr,c_gr,c_dt,c_gr,c_gr,c_gr,c_gr,c_dt,c_gr
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt

spr_dirt:                      ; plain dirt (map row 11, below the grass)
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt
    db c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt

spr_brick:                      ; brick: orange bricks with dark mortar lines
    db c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bm,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bm,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bm,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo
    db c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm
    db c_bo,c_bo,c_bo,c_bm,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bm,c_bo,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bm,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bm,c_bo,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bm,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bm,c_bo,c_bo,c_bo,c_bo
    db c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm
    db c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bm,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bm,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bm,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo
    db c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm
    db c_bo,c_bo,c_bo,c_bm,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bm,c_bo,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bm,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bm,c_bo,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bm,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bm,c_bo,c_bo,c_bo,c_bo
    db c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm

spr_q:                      ; "?" block (used for both the coin and mushroom blocks)
    db c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd
    db c_qd,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qd
    db c_qd,c_qg,c_qg,c_qg,c_qg,c_qg,c_bm,c_bm,c_bm,c_bm,c_qg,c_qg,c_qg,c_qg,c_qg,c_qd
    db c_qd,c_qg,c_qg,c_qg,c_qg,c_bm,c_bm,c_qg,c_qg,c_bm,c_bm,c_qg,c_qg,c_qg,c_qg,c_qd
    db c_qd,c_qg,c_qg,c_qg,c_qg,c_bm,c_bm,c_qg,c_qg,c_bm,c_bm,c_qg,c_qg,c_qg,c_qg,c_qd
    db c_qd,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_bm,c_bm,c_qg,c_qg,c_qg,c_qg,c_qg,c_qd
    db c_qd,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_bm,c_bm,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qd
    db c_qd,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_bm,c_bm,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qd
    db c_qd,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_bm,c_bm,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qd
    db c_qd,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qd
    db c_qd,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_bm,c_bm,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qd
    db c_qd,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_bm,c_bm,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qd
    db c_qd,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qd
    db c_qd,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qd
    db c_qd,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qg,c_qd
    db c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd

spr_empty:                      ; empty block (after a '?' block is hit)
    db c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd
    db c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd
    db c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd
    db c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd
    db c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd
    db c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd
    db c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd
    db c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd
    db c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd
    db c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd
    db c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd
    db c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd
    db c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd
    db c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd
    db c_sd,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_dt,c_sd
    db c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd

spr_stair:                      ; stair block: tan face, dark right and bottom edge
    db c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn
    db c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sd
    db c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sd
    db c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sd
    db c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sd
    db c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sd
    db c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sd
    db c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sd
    db c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sd
    db c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sd
    db c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sd
    db c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sd
    db c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sd
    db c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sd
    db c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sn,c_sd
    db c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd,c_sd

spr_ptl:                      ; pipe top-left (rim)
    db c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd
    db c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd

spr_ptr:                      ; pipe top-right (rim)
    db c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd
    db c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd,c_pd

spr_pbl:                      ; pipe body-left (sky shows through the first pixel)
    db c_sy,c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_sy,c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_sy,c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_sy,c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_sy,c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_sy,c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_sy,c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_sy,c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_sy,c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_sy,c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_sy,c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_sy,c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_sy,c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_sy,c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_sy,c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl
    db c_sy,c_pd,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl

spr_pbr:                      ; pipe body-right (sky shows through the last pixel)
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd,c_sy
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd,c_sy
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd,c_sy
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd,c_sy
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd,c_sy
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd,c_sy
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd,c_sy
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd,c_sy
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd,c_sy
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd,c_sy
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd,c_sy
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd,c_sy
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd,c_sy
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd,c_sy
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd,c_sy
    db c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pl,c_pm,c_pm,c_pm,c_pm,c_pm,c_pm,c_pd,c_sy

spr_coin:                      ; round coin on a sky background
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_qd,c_yl,c_yl,c_yl,c_yl,c_yl,c_yl,c_qd,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_qd,c_yl,c_yl,c_qg,c_qg,c_yl,c_yl,c_qd,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_qd,c_yl,c_yl,c_qg,c_qg,c_yl,c_yl,c_qd,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_qd,c_yl,c_yl,c_qg,c_qg,c_yl,c_yl,c_qd,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_qd,c_yl,c_yl,c_qg,c_qg,c_yl,c_yl,c_qd,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_qd,c_yl,c_yl,c_qg,c_qg,c_yl,c_yl,c_qd,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_qd,c_yl,c_yl,c_qg,c_qg,c_yl,c_yl,c_qd,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_qd,c_yl,c_yl,c_qg,c_qg,c_yl,c_yl,c_qd,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_qd,c_yl,c_yl,c_qg,c_qg,c_yl,c_yl,c_qd,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_qd,c_yl,c_yl,c_qg,c_qg,c_yl,c_yl,c_qd,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_qd,c_yl,c_yl,c_yl,c_yl,c_yl,c_yl,c_qd,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_qd,c_qd,c_qd,c_qd,c_qd,c_qd,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy

spr_pole:                      ; flag pole: middle section
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy

spr_flagtop:                      ; flag pole: gold ball and white flag at the top
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_qg,c_qg,c_qg,c_qg,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_qg,c_qg,c_qg,c_qg,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_wh,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_wh,c_wh,c_wh,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_wh,c_wh,c_wh,c_wh,c_wh,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_wh,c_wh,c_wh,c_wh,c_wh,c_wh,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_wh,c_wh,c_wh,c_wh,c_wh,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_wh,c_wh,c_wh,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_wh,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy
    db c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_pd,c_pl,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy,c_sy

spr_cdoor:                      ; castle door (black arch inside the brick wall)
    db c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo
    db c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm,c_bm
    db c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bo,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bo,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bo,c_bo,c_bo
    db c_bo,c_bo,c_bo,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bk,c_bo,c_bo,c_bo