; Disassembly of ~/git/asm-atari-2600/ROMs/roms-collections/HC ROMS/BY COMPANY/Atari - Sears/Combat - Tank-Plus.bin
; Disassembled Fri Mar 15 03:06:13 2024
; Using Stella 6.7
;
; ROM properties name : Combat (1977) (Atari)
; ROM properties MD5  : 4c8832ed387bbafc055320c05205bc08
; Bankswitch type     : 2K* (2K) 
;
; Legend: *  = CODE not yet run (tentative code)
;         D  = DATA directive (referenced in some way)
;         G  = GFX directive, shown as '#' (stored in player, missile, ball)
;         P  = PGFX directive, shown as '*' (stored in playfield)
;         C  = COL directive, shown as color constants (stored in player color)
;         CP = PCOL directive, shown as color constants (stored in playfield color)
;         CB = BCOL directive, shown as color constants (stored in background color)
;         A  = AUD directive (stored in audio registers)
;         i  = indexed accessed only
;         c  = used by code executed in RAM
;         s  = used by stack
;         !  = page crossed, 1 cycle penalty

    processor 6502


;-----------------------------------------------------------
;      Color constants
;-----------------------------------------------------------

BLACK            = $00
YELLOW           = $10
BROWN            = $20
ORANGE           = $30
RED              = $40
MAUVE            = $50
VIOLET           = $60
PURPLE           = $70
BLUE             = $80
BLUE_CYAN        = $90
CYAN             = $a0
CYAN_GREEN       = $b0
GREEN            = $c0
GREEN_YELLOW     = $d0
GREEN_BEIGE      = $e0
BEIGE            = $f0


;-----------------------------------------------------------
;      TIA and IO constants accessed
;-----------------------------------------------------------

CXM0P           = $00  ; (R)
;CXM1P          = $01  ; (Ri)
CXP0FB          = $02  ; (R)
;CXP1FB         = $03  ; (Ri)
CXM0FB          = $04  ; (R)
;CXM1FB         = $05  ; (Ri)
CXPPMM          = $07  ; (R)
INPT4           = $0c  ; (R)
;INPT5          = $0d  ; (Ri)

VSYNC           = $00  ; (W)
VBLANK          = $01  ; (W)
WSYNC           = $02  ; (W)
NUSIZ0          = $04  ; (W)
NUSIZ1          = $05  ; (W)
COLUP0          = $06  ; (W)
COLUP1          = $07  ; (W)
;COLUPF         = $08  ; (Wi)
;COLUBK         = $09  ; (Wi)
CTRLPF          = $0a  ; (W)
REFP0           = $0b  ; (W)
;REFP1          = $0c  ; (Wi)
PF0             = $0d  ; (W)
PF1             = $0e  ; (W)
PF2             = $0f  ; (W)
RESP0           = $10  ; (W)
RESP1           = $11  ; (W)
AUDC0           = $15  ; (W)
;AUDC1          = $16  ; (Wi)
AUDF0           = $17  ; (W)
;AUDF1          = $18  ; (Wi)
AUDV0           = $19  ; (W)
;AUDV1          = $1a  ; (Wi)
GRP0            = $1b  ; (W)
GRP1            = $1c  ; (W)
ENAM0           = $1d  ; (W)
ENAM1           = $1e  ; (W)
HMP0            = $20  ; (W)
HMP1            = $21  ; (W)
;HMM0           = $22  ; (Wi)
;HMM1           = $23  ; (Wi)
VDELP0          = $25  ; (W)
;VDELP1         = $26  ; (Wi)
RESMP0          = $28  ; (W)
RESMP1          = $29  ; (W)
HMOVE           = $2a  ; (W)
HMCLR           = $2b  ; (W)
CXCLR           = $2c  ; (W)

SWCHA           = $0280
SWCHB           = $0282
SWBCNT          = $0283
INTIM           = $0284
TIM64T          = $0296


;-----------------------------------------------------------
;      RIOT RAM (zero-page) labels
;-----------------------------------------------------------

ram_80          = $80
ram_81          = $81
ram_82          = $82
ram_83          = $83
ram_84          = $84
ram_85          = $85
ram_86          = $86
ram_87          = $87
ram_88          = $88
ram_89          = $89
;                 $8a  (i)
ram_8B          = $8b
;                 $8c  (i)
ram_8D          = $8d
;                 $8e  (i)
;                 $8f  (i)
;                 $90  (i)
ram_91          = $91
;                 $92  (i)
ram_93          = $93
;                 $94  (i)
ram_95          = $95
ram_96          = $96
ram_97          = $97
;                 $98  (i)
ram_99          = $99
ram_9A          = $9a
ram_9B          = $9b
;                 $9c  (i)
ram_9D          = $9d
;                 $9e  (i)
ram_9F          = $9f
;                 $a0  (i)
ram_A1          = $a1
ram_A2          = $a2
ram_A3          = $a3
ram_A4          = $a4
ram_A5          = $a5
ram_A6          = $a6
ram_A7          = $a7
ram_A8          = $a8
;                 $a9  (i)
ram_AA          = $aa
;                 $ab  (i)
ram_AC          = $ac

;                 $ae  (i)
;                 $af  (i)
ram_B0          = $b0
ram_B1          = $b1
ram_B2          = $b2

ram_B4          = $b4
ram_B5          = $b5
ram_B6          = $b6
ram_B7          = $b7
ram_B8          = $b8
ram_B9          = $b9
ram_BA          = $ba
ram_BB          = $bb
ram_BC          = $bc
ram_BD          = $bd
;                 $be  (i)
;                 $bf  (i)
;                 $c0  (i)
;                 $c1  (i)
;                 $c2  (i)
;                 $c3  (i)
;                 $c4  (i)
;                 $c5  (i)
;                 $c6  (i)
;                 $c7  (i)
;                 $c8  (i)
;                 $c9  (i)
;                 $ca  (i)
;                 $cb  (i)
;                 $cc  (i)

ram_D1          = $d1
ram_D2          = $d2
ram_D3          = $d3
ram_D4          = $d4
ram_D5          = $d5
ram_D6          = $d6
ram_D7          = $d7
ram_D8          = $d8
;                 $d9  (i)
;                 $da  (i)
ram_DB          = $db
ram_DC          = $dc
ram_DD          = $dd
ram_DE          = $de
ram_DF          = $df
ram_E0          = $e0
ram_E1          = $e1
ram_E2          = $e2
ram_E3          = $e3
ram_E4          = $e4
;                 $e5  (i)

;                 $fa  (s)
;                 $fb  (s)
;                 $fc  (s)
;                 $fd  (s)
;                 $fe  (s)
;                 $ff  (s)


;-----------------------------------------------------------
;      User Defined Labels
;-----------------------------------------------------------

StirTimer       = $8a
Start           = $f000
MLOOP           = $f014
VCNTL           = $f032
GSGRCK          = $f157


;***********************************************************
;      Bank 0
;***********************************************************

    SEG     CODE
    ORG     $f000

Start
    sei                             ;2        
    cld                             ;2        
    ldx     #$ff                    ;2        
    txs                             ;2        
    ldx     #$5d                    ;2        
    jsr     Lf5bd                   ;6        
    lda     #$10                    ;2        
    sta     SWBCNT                  ;4        
    sta     ram_88                  ;3        
    jsr     Lf1a3                   ;6   =  31
MLOOP
    jsr     VCNTL                   ;6        
    jsr     GSGRCK                  ;6        
    jsr     Lf572                   ;6        
    jsr     Lf2da                   ;6        
    jsr     Lf444                   ;6        
    jsr     Lf214                   ;6        
    jsr     Lf2a9                   ;6        
    jsr     Lf1f2                   ;6        
    jsr     Lf054                   ;6        
    jmp     MLOOP                   ;3   =  57
    
VCNTL
    inc     ram_86                  ;5        
    sta     HMCLR                   ;3        
    lda     #$02                    ;2        
    sta     WSYNC                   ;3   =  13
;---------------------------------------
    sta     VBLANK                  ;3        
    sta     WSYNC                   ;3   =   6
;---------------------------------------
    sta     WSYNC                   ;3   =   3
;---------------------------------------
    sta     WSYNC                   ;3   =   3
;---------------------------------------
    sta     VSYNC                   ;3        
    sta     WSYNC                   ;3   =   6
;---------------------------------------
    sta     WSYNC                   ;3   =   3
;---------------------------------------
    lda     #$00                    ;2        
    sta     WSYNC                   ;3   =   5
;---------------------------------------
    sta     VSYNC                   ;3        
    lda     #$2b                    ;2        
    sta     TIM64T                  ;4        
    rts                             ;6   =  15
    
Lf054
    lda     #$20                    ;2        
    sta     StirTimer+$2a           ;3        
    sta     WSYNC                   ;3   =   8
;---------------------------------------
    sta     HMOVE                   ;3   =   3
Lf05c
    lda     INTIM                   ;4        
    bne     Lf05c                   ;2/3      
    sta     WSYNC                   ;3   =   9
;---------------------------------------
    sta     CXCLR                   ;3        
    sta     VBLANK                  ;3        
    tsx                             ;2        
    stx     StirTimer+$49           ;3        
    lda     #$02                    ;2        
    sta     CTRLPF                  ;3        
    ldx     StirTimer+$52           ;3   =  19
Lf070
    sta     WSYNC                   ;3   =   3
;---------------------------------------
    dex                             ;2        
    bne     Lf070                   ;2/3      
    lda     StirTimer+$52           ;3        
    cmp     #$0e                    ;2        
    beq     Lf0cd                   ;2/3      
    ldx     #$05                    ;2        
    lda     #$00                    ;2        
    sta     StirTimer+$54           ;3        
    sta     StirTimer+$55           ;3   =  21
Lf083
    sta     WSYNC                   ;3   =   3
;---------------------------------------
    lda     StirTimer+$54           ;3        
    sta     PF1                     ;3        
    ldy     StirTimer+$58           ;3        
    lda     Lf5c5,y                 ;4        
    and     #$f0                    ;2        
    sta     StirTimer+$54           ;3        
    ldy     StirTimer+$56           ;3        
    lda     Lf5c5,y                 ;4        
    and     #$0f                    ;2        
    ora     StirTimer+$54           ;3        
    sta     StirTimer+$54           ;3        
    lda     StirTimer+$55           ;3        
    sta     PF1                     ;3        
    ldy     StirTimer+$59           ;3        
    lda     Lf5c5,y                 ;4        
    and     #$f0                    ;2        
    sta     StirTimer+$55           ;3        
    ldy     StirTimer+$57           ;3        
    lda     Lf5c5,y                 ;4        
    and     ram_87                  ;3        
    sta     WSYNC                   ;3   =  64
;---------------------------------------
    ora     StirTimer+$55           ;3        
    sta     StirTimer+$55           ;3        
    lda     StirTimer+$54           ;3        
    sta     PF1                     ;3        
    dex                             ;2        
    bmi     Lf0cd                   ;2/3      
    inc     StirTimer+$56           ;5        
    inc     StirTimer+$58           ;5        
    inc     StirTimer+$57           ;5        
    inc     StirTimer+$59           ;5        
    lda     StirTimer+$55           ;3        
    sta     PF1                     ;3        
    jmp     Lf083                   ;3   =  45
    
Lf0cd
    lda     #$00                    ;2        
    sta     PF1                     ;3        
    sta     WSYNC                   ;3   =   8
;---------------------------------------
    lda     #$05                    ;2        
    sta     CTRLPF                  ;3        
    lda     StirTimer+$4c           ;3        
    sta     COLUP0                  ;3        
    lda     StirTimer+$4d           ;3        
    sta     COLUP1                  ;3   =  17
Lf0df
    ldx     #$1e                    ;2        
    txs                             ;2        
    sec                             ;2        
    lda     StirTimer+$1a           ;3        
    sbc     StirTimer+$2a           ;3        
    and     #$fe                    ;2        
    tax                             ;2        
    and     #$f0                    ;2        
    beq     Lf0f2                   ;2/3      
    lda     #$00                    ;2        
    beq     Lf0f4                   ;2/3 =  24
Lf0f2
    lda     StirTimer+$33,x         ;4   =   4
Lf0f4
    sta     WSYNC                   ;3   =   3
;---------------------------------------
    sta     GRP0                    ;3        
    lda     StirTimer+$1d           ;3        
    eor     StirTimer+$2a           ;3        
    and     #$fe                    ;2        
    php                             ;3        
    lda     StirTimer+$1c           ;3        
    eor     StirTimer+$2a           ;3        
    and     #$fe                    ;2        
    php                             ;3        
    lda     StirTimer+$2a           ;3        
    bpl     Lf10c                   ;2/3      
    eor     #$f8                    ;2   =  32
Lf10c
    cmp     #$20                    ;2        
    bcc     Lf114                   ;2/3      
    lsr                             ;2        
    lsr                             ;2        
    lsr                             ;2        
    tay                             ;2   =  12
Lf114
    lda     StirTimer+$1b           ;3        
    sec                             ;2        
    sbc     StirTimer+$2a           ;3        
    inc     StirTimer+$2a           ;5        
    nop                             ;2        
    ora     #$01                    ;2        
    tax                             ;2        
    and     #$f0                    ;2        
    beq     Lf127                   ;2/3      
    lda     #$00                    ;2        
    beq     Lf129                   ;2/3 =  27
Lf127
    lda     StirTimer+$33,x         ;4   =   4
Lf129
    bit     ram_82                  ;3        
    sta     GRP1                    ;3        
    bmi     Lf13b                   ;2/3      
    lda     (StirTimer+$2b),y       ;5        
    sta     PF0                     ;3        
    lda     (StirTimer+$2d),y       ;5        
    sta     PF1                     ;3        
    lda     (StirTimer+$2f),y       ;5        
    sta     PF2                     ;3   =  32
Lf13b
    inc     StirTimer+$2a           ;5        
    lda     StirTimer+$2a           ;3        
    eor     #$ec                    ;2        
    bne     Lf0df                   ;2/3!     
    ldx     StirTimer+$49           ;3        
    txs                             ;2        
    sta     ENAM0                   ;3        
    sta     ENAM1                   ;3        
    sta     GRP0                    ;3        
    sta     GRP1                    ;3        
    sta     GRP0                    ;3        
    sta     PF0                     ;3        
    sta     PF1                     ;3        
    sta     PF2                     ;3        
    rts                             ;6   =  47
    
GSGRCK
    lda     SWCHB                   ;4        
    lsr                             ;2        
    bcs     Lf170                   ;2/3      
    lda     #$0f                    ;2        
    sta     ram_87                  ;3        
    lda     #$ff                    ;2        
    sta     ram_88                  ;3        
    lda     #$80                    ;2        
    sta     StirTimer+$53           ;3        
    ldx     #$e6                    ;2        
    jsr     Lf5bd                   ;6        
    beq     Lf1d0                   ;2/3 =  33
Lf170
    ldy     #$02                    ;2        
    lda     StirTimer+$53           ;3        
    and     ram_88                  ;3        
    cmp     #$f0                    ;2        
    bcc     Lf182                   ;2/3      
    lda     ram_86                  ;3         *
    and     #$30                    ;2         *
    bne     Lf182                   ;2/3       *
    ldy     #$0e                    ;2   =  21 *
Lf182
    sty     StirTimer+$52           ;3        
    lda     ram_86                  ;3        
    and     #$3f                    ;2        
    bne     Lf192                   ;2/3      
    sta     ram_89                  ;3        
    inc     StirTimer+$53           ;5        
    bne     Lf192                   ;2/3      
    sta     ram_88                  ;3   =  23
Lf192
    lda     SWCHB                   ;4        
    and     #$02                    ;2        
    beq     Lf19d                   ;2/3      
    sta     ram_89                  ;3        
    bne     Lf1f1                   ;2/3 =  13
Lf19d
    bit     ram_89                  ;3         *
    bmi     Lf1f1                   ;2/3       *
    inc     ram_80                  ;5   =  10 *
Lf1a3
    ldx     #$df                    ;2   =   2
Lf1a5
    jsr     Lf5bd                   ;6        
    lda     #$ff                    ;2        
    sta     ram_89                  ;3        
    ldy     ram_80                  ;3        
    lda     Lf7d8,y                 ;4        
    sta     StirTimer+$19           ;3        
    eor     #$ff                    ;2        
    bne     Lf1bb                   ;2/3      
    ldx     #$dd                    ;2         *
    bne     Lf1a5                   ;2/3 =  29 *
Lf1bb
    lda     ram_81                  ;3        
    sed                             ;2        
    clc                             ;2        
    adc     #$01                    ;2        
    sta     ram_81                  ;3        
    sta     StirTimer+$17           ;3        
    cld                             ;2        
    bit     StirTimer+$19           ;3        
    bpl     Lf1d0                   ;2/3      
    inc     ram_85                  ;5         *
    bvc     Lf1d0                   ;2/3       *
    inc     ram_85                  ;5   =  34 *
Lf1d0
    jsr     Lf525                   ;6        
    lda     #$32                    ;2        
    sta     StirTimer+$1b           ;3        
    lda     #$86                    ;2        
    sta     StirTimer+$1a           ;3        
    bit     StirTimer+$19           ;3        
    bmi     Lf1f1                   ;2/3      
    sta     StirTimer+$1b           ;3        
    sta     RESP1                   ;3        
    lda     #$08                    ;2        
    sta     StirTimer+$c            ;3        
    lda     #$20                    ;2        
    sta     HMP0                    ;3        
    sta     HMP1                    ;3        
    sta     WSYNC                   ;3   =  43
;---------------------------------------
    sta     HMOVE                   ;3   =   3
Lf1f1
    rts                             ;6   =   6
    
Lf1f2
    ldx     #$01                    ;2   =   2
Lf1f4
    lda     StirTimer+$17,x         ;4        
    and     #$0f                    ;2        
    sta     StirTimer+$48           ;3        
    asl                             ;2        
    asl                             ;2        
    clc                             ;2        
    adc     StirTimer+$48           ;3        
    sta     StirTimer+$56,x         ;4        
    lda     StirTimer+$17,x         ;4        
    and     #$f0                    ;2        
    lsr                             ;2        
    lsr                             ;2        
    sta     StirTimer+$48           ;3        
    lsr                             ;2        
    lsr                             ;2        
    clc                             ;2        
    adc     StirTimer+$48           ;3        
    sta     StirTimer+$58,x         ;4        
    dex                             ;2        
    bpl     Lf1f4                   ;2/3!     
    rts                             ;6   =  58
    
Lf214
    bit     ram_83                  ;3        
    bvc     Lf21c                   ;2/3      
    lda     #$30                    ;2         *
    bpl     Lf21e                   ;2/3 =   9 *
Lf21c
    lda     #$20                    ;2   =   2
Lf21e
    sta     StirTimer+$27           ;3        
    ldx     #$03                    ;2        
    jsr     Lf254                   ;6        
    dex                             ;2        
    jsr     Lf254                   ;6        
    dex                             ;2   =  21
Lf22a
    lda     StirTimer+$3,x          ;4        
    and     #$08                    ;2        
    lsr                             ;2        
    lsr                             ;2        
    stx     StirTimer+$47           ;3        
    clc                             ;2        
    adc     StirTimer+$47           ;3        
    tay                             ;2        
    lda.wy  StirTimer+$1e,y         ;4        
    sec                             ;2        
    bmi     Lf23d                   ;2/3      
    clc                             ;2   =  30
Lf23d
    rol                             ;2        
    sta.wy  StirTimer+$1e,y         ;5        
    bcc     Lf250                   ;2/3      
    lda     StirTimer+$22,x         ;4        
    and     #$01                    ;2        
    asl                             ;2        
    asl                             ;2        
    asl                             ;2        
    asl                             ;2        
    sta     StirTimer+$27           ;3        
    jsr     Lf254                   ;6   =  32
Lf250
    dex                             ;2        
    beq     Lf22a                   ;2/3      
    rts                             ;6   =  10
    
Lf254
    inc     StirTimer+$22,x         ;6        
    lda     StirTimer+$b,x          ;4        
    and     #$0f                    ;2        
    clc                             ;2        
    adc     StirTimer+$27           ;3        
    tay                             ;2        
    lda     Lf5f7,y                 ;4        
    sta     StirTimer+$26           ;3        
    bit     ram_82                  ;3        
    bvs     Lf27a                   ;2/3      
    lda     StirTimer+$b,x          ;4        
    sec                             ;2        
    sbc     #$02                    ;2        
    and     #$03                    ;2        
    bne     Lf27a                   ;2/3      
    lda     StirTimer+$22,x         ;4        
    and     #$03                    ;2        
    bne     Lf27a                   ;2/3      
    lda     #$08                    ;2        
    sta     StirTimer+$26           ;3   =  56
Lf27a
    lda     StirTimer+$26           ;3   =   3
Lf27c
    sta     HMP0,x                  ;4        
    and     #$0f                    ;2        
    sec                             ;2        
    sbc     #$08                    ;2        
    sta     StirTimer+$4a           ;3        
    clc                             ;2        
    adc     StirTimer+$1a,x         ;4        
    bit     StirTimer+$19           ;3        
    bmi     Lf290                   ;2/3      
    cpx     #$02                    ;2        
    bcs     Lf2a0                   ;2/3 =  28
Lf290
    cmp     #$db                    ;2        
    bcs     Lf298                   ;2/3      
    cmp     #$25                    ;2        
    bcs     Lf2a0                   ;2/3 =   8
Lf298
    lda     #$d9                    ;2         *
    bit     StirTimer+$4a           ;3         *
    bmi     Lf2a0                   ;2/3       *
    lda     #$28                    ;2   =   9 *
Lf2a0
    sta     StirTimer+$1a,x         ;4        
    cpx     #$02                    ;2        
    bcs     Lf2a8                   ;2/3      
    sta     VDELP0,x                ;4   =  12
Lf2a8
    rts                             ;6   =   6
    
Lf2a9
    lda     #$01                    ;2        
    and     ram_86                  ;3        
    tax                             ;2        
    lda     StirTimer+$b,x          ;4        
    sta     REFP0,x                 ;4        
    and     #$0f                    ;2        
    tay                             ;2        
    bit     ram_83                  ;3        
    bpl     Lf2bb                   ;2/3      
    sty     StirTimer+$d,x          ;4   =  28
Lf2bb
    txa                             ;2        
    eor     #$0e                    ;2        
    tax                             ;2        
    tya                             ;2        
    asl                             ;2        
    asl                             ;2        
    asl                             ;2        
    cmp     #$3f                    ;2        
    clc                             ;2        
    bmi     Lf2cb                   ;2/3      
    sec                             ;2        
    eor     #$47                    ;2   =  24
Lf2cb
    tay                             ;2   =   2
Lf2cc
    lda     (StirTimer+$31),y       ;5        
    sta     StirTimer+$33,x         ;4        
    bcc     Lf2d4                   ;2/3      
    dey                             ;2        
    dey                             ;2   =  15
Lf2d4
    iny                             ;2        
    dex                             ;2        
    dex                             ;2        
    bpl     Lf2cc                   ;2/3      
    rts                             ;6   =  14
    
Lf2da
    lda     StirTimer               ;3        
    sec                             ;2        
    sbc     #$02                    ;2        
    bcc     Lf30c                   ;2/3!     
    sta     StirTimer               ;3        
    cmp     #$02                    ;2        
    bcc     Lf30b                   ;2/3!     
    and     #$01                    ;2        
    tax                             ;2        
    inc     StirTimer+$b,x          ;6        
    lda     StirTimer+$4e,x         ;4        
    sta     StirTimer+$4c,x         ;4        
    lda     StirTimer               ;3        
    cmp     #$f7                    ;2        
    bcc     Lf2f9                   ;2/3      
    jsr     Lf508                   ;6   =  47
Lf2f9
    lda     StirTimer               ;3        
    bpl     Lf30b                   ;2/3!     
    lsr                             ;2        
    lsr                             ;2        
    lsr                             ;2   =  11
Lf300
    sta     AUDV0,x                 ;4        
    lda     #$08                    ;2        
    sta     AUDC0,x                 ;4        
    lda     Lf7fe,x                 ;4        
    sta     AUDF0,x                 ;4   =  18
Lf30b
    rts                             ;6   =   6
    
Lf30c
    ldx     #$01                    ;2        
    lda     SWCHB                   ;4        
    sta     StirTimer+$4b           ;3        
    lda     SWCHA                   ;4   =  13
Lf316
    bit     ram_88                  ;3        
    bmi     Lf31c                   ;2/3      
    lda     #$ff                    ;2   =   7
Lf31c
    eor     #$ff                    ;2        
    and     #$0f                    ;2        
    sta     StirTimer+$48           ;3        
    ldy     ram_85                  ;3        
    lda     Lf70f,y                 ;4        
    clc                             ;2        
    adc     StirTimer+$48           ;3        
    tay                             ;2        
    lda     Lf712,y                 ;4        
    and     #$0f                    ;2        
    sta     StirTimer+$47           ;3        
    beq     Lf338                   ;2/3      
    cmp     StirTimer+$7,x          ;4        
    bne     Lf33c                   ;2/3 =  38
Lf338
    dec     StirTimer+$9,x          ;6        
    bne     Lf349                   ;2/3 =   8
Lf33c
    sta     StirTimer+$7,x          ;4        
    lda     #$0f                    ;2        
    sta     StirTimer+$9,x          ;4        
    lda     StirTimer+$47           ;3        
    clc                             ;2        
    adc     StirTimer+$b,x          ;4        
    sta     StirTimer+$b,x          ;4   =  23
Lf349
    inc     StirTimer+$3,x          ;6        
    bmi     Lf36b                   ;2/3      
    lda     Lf712,y                 ;4        
    lsr                             ;2        
    lsr                             ;2        
    lsr                             ;2        
    lsr                             ;2        
    bit     StirTimer+$4b           ;3        
    bmi     Lf37b                   ;2/3 =  25
Lf358
    sta     StirTimer+$1,x          ;4        
    asl                             ;2        
    tay                             ;2        
    lda     Lf637,y                 ;4        
    sta     StirTimer+$1e,x         ;4        
    iny                             ;2        
    lda     Lf637,y                 ;4        
    sta     StirTimer+$20,x         ;4        
    lda     #$f0                    ;2        
    sta     StirTimer+$3,x          ;4   =  32
Lf36b
    jsr     Lf380                   ;6        
    lda     SWCHA                   ;4        
    lsr                             ;2        
    lsr                             ;2        
    lsr                             ;2        
    lsr                             ;2        
    asl     StirTimer+$4b           ;5        
    dex                             ;2        
    beq     Lf316                   ;2/3      
    rts                             ;6   =  33
    
Lf37b
    sec                             ;2         *
    sbc     ram_85                  ;3         *
    bpl     Lf358                   ;2/3 =   7 *
Lf380
    lda     StirTimer+$19           ;3        
    bmi     Lf38c                   ;2/3      
    and     #$01                    ;2        
    beq     Lf38c                   ;2/3      
    lda     StirTimer+$51           ;3         *
    sta     StirTimer+$4c,x         ;4   =  16 *
Lf38c
    lda     StirTimer+$f,x          ;4        
    beq     Lf3b7                   ;2/3      
    lda     StirTimer+$4e,x         ;4        
    sta     StirTimer+$4c,x         ;4        
    lda     StirTimer+$f,x          ;4        
    cmp     #$07                    ;2        
    bcc     Lf3ae                   ;2/3      
    bit     StirTimer+$4b           ;3        
    bpl     Lf3a2                   ;2/3      
    cmp     #$1c                    ;2         *
    bcc     Lf3ae                   ;2/3 =  31 *
Lf3a2
    cmp     #$30                    ;2        
    bcc     Lf3c5                   ;2/3      
    cmp     #$37                    ;2        
    bcs     Lf3cb                   ;2/3      
    bit     ram_83                  ;3        
    bvc     Lf3cb                   ;2/3 =  13
Lf3ae
    lda     #$00                    ;2        
    sta     StirTimer+$f,x          ;4        
    lda     #$ff                    ;2   =   8
Lf3b4
    sta     RESMP0,x                ;4        
    rts                             ;6   =  10
    
Lf3b7
    bit     ram_88                  ;3        
    bpl     Lf3bf                   ;2/3      
    lda     INPT4|$30,x             ;4        
    bpl     Lf3f6                   ;2/3 =  11
Lf3bf
    jsr     Lf410                   ;6        
    jmp     Lf3ae                   ;3   =   9
    
Lf3c5
    jsr     Lf410                   ;6        
    jmp     Lf3de                   ;3   =   9
    
Lf3cb
    lda     StirTimer+$15,x         ;4        
    beq     Lf3d9                   ;2/3      
    jsr     Lf410                   ;6         *
    lda     #$30                    ;2         *
    sta     StirTimer+$f,x          ;4         *
    jmp     Lf3de                   ;3   =  21 *
    
Lf3d9
    lda     StirTimer+$f,x          ;4        
    jsr     Lf300                   ;6   =  10
Lf3de
    lda     ram_86                  ;3        
    and     #$03                    ;2        
    beq     Lf3f0                   ;2/3      
    bit     ram_84                  ;3        
    bvs     Lf3f2                   ;2/3      
    bit     ram_82                  ;3        
    bvc     Lf3f0                   ;2/3      
    and     #$01                    ;2         *
    bne     Lf3f2                   ;2/3 =  21 *
Lf3f0
    dec     StirTimer+$f,x          ;6   =   6
Lf3f2
    lda     #$00                    ;2        
    beq     Lf3b4                   ;2/3 =   4
Lf3f6
    lda     #$3f                    ;2        
    sta     StirTimer+$f,x          ;4        
    sec                             ;2        
    lda     StirTimer+$1a,x         ;4        
    sbc     #$06                    ;2        
    sta     StirTimer+$1c,x         ;4        
    lda     StirTimer+$b,x          ;4        
    sta     StirTimer+$d,x          ;4        
    lda     #$1f                    ;2        
    sta     StirTimer+$11,x         ;4        
    lda     #$00                    ;2        
    sta     StirTimer+$13,x         ;4        
    jmp     Lf3cb                   ;3   =  41
    
Lf410
    lda     StirTimer+$15,x         ;4        
    beq     Lf421                   ;2/3      
    lda     #$04                    ;2         *
    sta     AUDC0,x                 ;4         *
    lda     #$07                    ;2         *
    sta     AUDV0,x                 ;4         *
    lda     StirTimer+$11,x         ;4         *
    sta     AUDF0,x                 ;4         *
    rts                             ;6   =  32 *
    
Lf421
    ldy     ram_85                  ;3        
    lda     Lf733,y                 ;4        
    and     ram_88                  ;3        
    sta     AUDV0,x                 ;4        
    lda     Lf736,y                 ;4        
    sta     AUDC0,x                 ;4        
    clc                             ;2        
    lda     #$00                    ;2   =  26
Lf432
    dey                             ;2        
    bmi     Lf439                   ;2/3      
    adc     #$0c                    ;2         *
    bpl     Lf432                   ;2/3 =   8 *
Lf439
    adc     StirTimer+$1,x          ;4        
    tay                             ;2        
    txa                             ;2        
    asl                             ;2        
    adc     Lf739,y                 ;4        
    sta     AUDF0,x                 ;4        
    rts                             ;6   =  24
    
Lf444
    ldx     #$01                    ;2   =   2
Lf446
    lda     CXM0P|$30,x             ;4        
    bpl     Lf476                   ;2/3      
    bit     ram_84                  ;3        
    bvc     Lf454                   ;2/3      
    lda     StirTimer+$11,x         ;4         *
    cmp     #$1f                    ;2         *
    beq     Lf476                   ;2/3 =  19 *
Lf454
    inc     StirTimer+$b,x          ;6        
    inc     StirTimer+$d,x          ;6        
    sed                             ;2        
    lda     StirTimer+$17,x         ;4        
    clc                             ;2        
    adc     #$01                    ;2        
    sta     StirTimer+$17,x         ;4        
    cld                             ;2        
    txa                             ;2        
    clc                             ;2        
    adc     #$fd                    ;2        
    sta     StirTimer               ;3        
    lda     #$ff                    ;2        
    sta     RESMP0                  ;3        
    sta     RESMP1                  ;3        
    lda     #$00                    ;2        
    sta     AUDV0,x                 ;4        
    sta     StirTimer+$f            ;3        
    sta     StirTimer+$10           ;3        
    rts                             ;6   =  63
    
Lf476
    bit     StirTimer+$19           ;3        
    bpl     Lf47d                   ;2/3      
    jmp     Lf501                   ;3   =   8 *
    
Lf47d
    lda     StirTimer+$15,x         ;4        
    beq     Lf48b                   ;2/3      
    cmp     #$04                    ;2         *
    inc     StirTimer+$15,x         ;6         *
    bcc     Lf48b                   ;2/3       *
    lda     #$00                    ;2         *
    sta     StirTimer+$15,x         ;4   =  22 *
Lf48b
    lda     CXM0FB|$30,x            ;4        
    bmi     Lf496                   ;2/3      
    lda     #$00                    ;2        
    sta     StirTimer+$13,x         ;4        
    jmp     Lf4d6                   ;3   =  15
    
Lf496
    bit     ram_82                  ;3        
    bvc     Lf4d0                   ;2/3      
    lda     StirTimer+$13,x         ;4         *
    bne     Lf4b7                   ;2/3       *
    inc     StirTimer+$15,x         ;6         *
    dec     StirTimer+$11,x         ;6         *
    lda     StirTimer+$d,x          ;4         *
    sta     StirTimer+$28,x         ;4         *
    eor     #$ff                    ;2         *
    sta     StirTimer+$d,x          ;4         *
    inc     StirTimer+$d,x          ;6         *
    lda     StirTimer+$d,x          ;4         *
    and     #$03                    ;2         *
    bne     Lf4b4                   ;2/3       *
    inc     StirTimer+$d,x          ;6   =  57 *
Lf4b4
    jmp     Lf4d4                   ;3   =   3 *
    
Lf4b7
    cmp     #$01                    ;2         *
    beq     Lf4c6                   ;2/3       *
    cmp     #$03                    ;2         *
    bcc     Lf4d4                   ;2/3       *
    bne     Lf4d4                   ;2/3       *
    lda     StirTimer+$28,x         ;4         *
    jmp     Lf4c8                   ;3   =  17 *
    
Lf4c6
    lda     StirTimer+$d,x          ;4   =   4 *
Lf4c8
    clc                             ;2         *
    adc     #$08                    ;2         *
    sta     StirTimer+$d,x          ;4         *
    jmp     Lf4d4                   ;3   =  11 *
    
Lf4d0
    lda     #$01                    ;2        
    sta     StirTimer+$f,x          ;4   =   6
Lf4d4
    inc     StirTimer+$13,x         ;6   =   6
Lf4d6
    lda     CXP0FB|$30,x            ;4        
    bmi     Lf4de                   ;2/3      
    lda     CXPPMM|$30              ;3        
    bpl     Lf4e7                   ;2/3 =  11
Lf4de
    lda     StirTimer               ;3        
    cmp     #$02                    ;2        
    bcc     Lf4ed                   ;2/3      
    jsr     Lf508                   ;6   =  13
Lf4e7
    lda     #$03                    ;2        
    sta     StirTimer+$5a,x         ;4        
    bne     Lf501                   ;2/3!=   8
Lf4ed
    dec     StirTimer+$5a,x         ;6         *
    bmi     Lf4f7                   ;2/3       *
    lda     StirTimer+$1,x          ;4         *
    beq     Lf501                   ;2/3!      *
    bne     Lf4f9                   ;2/3 =  16 *
Lf4f7
    inc     StirTimer+$b,x          ;6   =   6 *
Lf4f9
    lda     StirTimer+$b,x          ;4         *
    clc                             ;2         *
    adc     #$08                    ;2         *
    jsr     Lf50f                   ;6   =  14 *
Lf501
    dex                             ;2        
    bmi     Lf507                   ;2/3      
    jmp     Lf446                   ;3   =   7
    
Lf507
    rts                             ;6   =   6
    
Lf508
    txa                             ;2        
    eor     #$01                    ;2        
    tay                             ;2        
    lda.wy  StirTimer+$d,y          ;4   =  10
Lf50f
    and     #$0f                    ;2        
    tay                             ;2        
    lda     Lf627,y                 ;4        
    jsr     Lf27c                   ;6        
    lda     #$00                    ;2        
    sta     StirTimer+$1e,x         ;4        
    sta     StirTimer+$20,x         ;4        
    sta     StirTimer+$3,x          ;4        
    lda     StirTimer+$4e,x         ;4        
    sta     StirTimer+$4c,x         ;4        
    rts                             ;6   =  42
    
Lf525
    ldx     ram_85                  ;3        
    lda     Lf7c6,x                 ;4        
    sta     StirTimer+$31           ;3        
    lda     Lf7c9,x                 ;4        
    sta     StirTimer+$32           ;3        
    lda     StirTimer+$19           ;3        
    lsr                             ;2        
    lsr                             ;2        
    and     #$03                    ;2        
    tax                             ;2        
    lda     StirTimer+$19           ;3        
    bpl     Lf546                   ;2/3      
    and     #$08                    ;2         *
    beq     Lf544                   ;2/3       *
    ldx     #$03                    ;2         *
    bpl     Lf548                   ;2/3 =  41 *
Lf544
    lda     #$80                    ;2   =   2 *
Lf546
    sta     ram_82                  ;3   =   3
Lf548
    lda     StirTimer+$19           ;3        
    asl                             ;2        
    asl                             ;2        
    bit     StirTimer+$19           ;3        
    bmi     Lf556                   ;2/3      
    sta     WSYNC                   ;3   =  15
;---------------------------------------
    sta     ram_84                  ;3        
    and     #$80                    ;2   =   5
Lf556
    sta     ram_83                  ;3        
    lda     #$f7                    ;2        
    sta     StirTimer+$2c           ;3        
    sta     StirTimer+$2e           ;3        
    sta     StirTimer+$30           ;3        
    lda     Lf7cc,x                 ;4        
    sta     RESP0                   ;3        
    sta     StirTimer+$2b           ;3        
    lda     Lf7d0,x                 ;4        
    sta     StirTimer+$2d           ;3        
    lda     Lf7d4,x                 ;4        
    sta     StirTimer+$2f           ;3        
    rts                             ;6   =  44
    
Lf572
    lda     StirTimer+$19           ;3        
    and     #$87                    ;2        
    bmi     Lf57a                   ;2/3      
    lda     #$00                    ;2   =   9
Lf57a
    asl                             ;2        
    tax                             ;2        
    lda     Lf75d,x                 ;4        
    sta     NUSIZ0                  ;3        
    lda     Lf75e,x                 ;4        
    sta     NUSIZ1                  ;3        
    lda     StirTimer+$19           ;3        
    and     #$c0                    ;2        
    lsr                             ;2        
    lsr                             ;2        
    lsr                             ;2        
    lsr                             ;2        
    tay                             ;2        
    lda     ram_88                  ;3        
    sta     SWCHB                   ;4        
    eor     #$ff                    ;2        
    and     StirTimer+$53           ;3        
    sta     StirTimer+$47           ;3        
    ldx     #$ff                    ;2        
    lda     SWCHB                   ;4        
    and     #$08                    ;2        
    bne     Lf5a7                   ;2/3      
    ldy     #$10                    ;2         *
    ldx     #$0f                    ;2   =  62 *
Lf5a7
    stx     StirTimer+$48           ;3        
    ldx     #$03                    ;2   =   5
Lf5ab
    lda     Lf765,y                 ;4        
    eor     StirTimer+$47           ;3        
    and     StirTimer+$48           ;3        
    sta     COLUP0,x                ;4        
    sta     StirTimer+$4c,x         ;4        
    sta     StirTimer+$4e,x         ;4        
    iny                             ;2        
    dex                             ;2        
    bpl     Lf5ab                   ;2/3      
    rts                             ;6   =  34
    
Lf5bd
    lda     #$00                    ;2   =   2
Lf5bf
    inx                             ;2        
    sta     StirTimer+$18,x         ;4        
    bne     Lf5bf                   ;2/3      
    rts                             ;6   =  14
    
Lf5c5
    .byte   $0e,$0a,$0a,$0a,$0e,$22,$22,$22 ; $f5c5 (D)
    .byte   $22,$22,$ee,$22,$ee,$88,$ee,$ee ; $f5cd (D)
    .byte   $22,$66,$22,$ee,$aa,$aa,$ee,$22 ; $f5d5 (D)
    .byte   $22,$ee,$88,$ee,$22,$ee,$ee,$88 ; $f5dd (D)
    .byte   $ee,$aa,$ee,$ee,$22,$22,$22,$22 ; $f5e5 (D)
    .byte   $ee                             ; $f5ed (D)
    .byte   $aa,$ee,$aa,$ee,$ee,$aa,$ee,$22 ; $f5ee (*)
    .byte   $ee                             ; $f5f6 (*)
Lf5f7
    .byte   $f8,$f7                         ; $f5f7 (D)
    .byte   $f6,$06,$06,$06                 ; $f5f9 (*)
    .byte   $16,$17,$18,$19                 ; $f5fd (D)
    .byte   $1a,$0a,$0a,$0a,$fa             ; $f601 (*)
    .byte   $f9,$f8,$f7                     ; $f606 (D)
    .byte   $f6,$f6,$06,$16                 ; $f609 (*)
    .byte   $16,$17,$18,$19                 ; $f60d (D)
    .byte   $1a,$1a,$0a,$fa,$fa             ; $f611 (*)
    .byte   $f9,$e8,$e6,$e4,$f4,$04,$14,$24 ; $f616 (D)
    .byte   $26,$28,$2a,$2c,$1c,$0c,$fc,$ec ; $f61e (D)
    .byte   $ea                             ; $f626 (D)
Lf627
    .byte   $c8                             ; $f627 (*)
    .byte   $c4                             ; $f628 (D)
    .byte   $c0,$e0,$00,$20,$40,$44         ; $f629 (*)
    .byte   $48,$4c                         ; $f62f (D)
    .byte   $4f,$2f,$0f,$ef,$cf,$cc         ; $f631 (*)
Lf637
    .byte   $00,$00,$80,$80                 ; $f637 (D)
    .byte   $84,$20,$88,$88,$92,$48,$a4,$a4 ; $f63b (*)
    .byte   $a9,$52,$aa,$aa,$d5,$aa,$da,$da ; $f643 (*)
    .byte   $db,$6d,$ee,$ee                 ; $f64b (*)
    .byte   $00,$fc,$fc,$38,$3f,$38,$fc,$fc ; $f64f (D)
    .byte   $1c,$78,$fb,$7c,$1c,$1f,$3e,$18 ; $f657 (D)
    .byte   $19,$3a,$7c,$ff,$df,$0e,$1c,$18 ; $f65f (D)
    .byte   $24,$64,$79,$ff,$ff,$4e,$0e,$04 ; $f667 (D)
    .byte   $08,$08,$6b,$7f,$7f,$7f,$63,$63 ; $f66f (D)
    .byte   $24,$26,$9e,$ff,$ff,$72,$70,$20 ; $f677 (D)
    .byte   $98,$5c,$3e,$ff,$fb,$70,$38,$18 ; $f67f (D)
    .byte   $38,$1e,$df,$3e,$38,$f8,$7c,$18 ; $f687 (D)
    .byte   $60,$70,$78,$ff,$78,$70,$60,$00 ; $f68f (*)
    .byte   $00,$c1,$fe,$7c,$78,$30,$30,$30 ; $f697 (*)
    .byte   $00,$03,$06,$fc,$fc,$3c,$0c,$0c ; $f69f (*)
    .byte   $02,$04,$0c,$1c,$fc,$fc,$1e,$06 ; $f6a7 (*)
    .byte   $10,$10,$10,$38,$7c,$fe,$fe,$10 ; $f6af (*)
    .byte   $40,$20,$30,$38,$3f,$3f,$78,$60 ; $f6b7 (*)
    .byte   $40,$60,$3f,$1f,$1e,$1e,$18,$18 ; $f6bf (*)
    .byte   $00,$83,$7f,$3e,$1e,$0c,$0c,$0c ; $f6c7 (*)
    .byte   $00,$8e,$84,$ff,$ff,$04,$0e,$00 ; $f6cf (*)
    .byte   $00,$0e,$04,$8f,$7f,$72,$07,$00 ; $f6d7 (*)
    .byte   $10,$36,$2e,$0c,$1f,$b2,$e0,$40 ; $f6df (*)
    .byte   $24,$2c,$5d,$1a,$1a,$30,$f0,$60 ; $f6e7 (*)
    .byte   $18,$5a,$7e,$5a,$18,$18,$18,$78 ; $f6ef (*)
    .byte   $34,$36,$5a,$78,$2c,$0c,$06,$0c ; $f6f7 (*)
    .byte   $08,$6c,$70,$b8,$dc,$4e,$07,$06 ; $f6ff (*)
    .byte   $38,$10,$f0,$7c,$4f,$e3,$02,$00 ; $f707 (*)
Lf70f
    .byte   $00                             ; $f70f (D)
    .byte   $0b,$16                         ; $f710 (*)
Lf712
    .byte   $00,$10                         ; $f712 (D)
    .byte   $00,$ff                         ; $f714 (*)
    .byte   $01,$11                         ; $f716 (D)
    .byte   $01,$ff                         ; $f718 (*)
    .byte   $0f,$1f                         ; $f71a (D)
    .byte   $0f,$50,$5f,$51,$ff,$30,$3f,$31 ; $f71c (*)
    .byte   $ff,$70,$7f,$71,$90,$b0,$70,$ff ; $f724 (*)
    .byte   $91,$b1,$71,$ff,$9f,$bf,$7f     ; $f72c (*)
Lf733
    .byte   $08                             ; $f733 (D)
    .byte   $02,$02                         ; $f734 (*)
Lf736
    .byte   $02                             ; $f736 (D)
    .byte   $03,$08                         ; $f737 (*)
Lf739
    .byte   $1d,$05                         ; $f739 (D)
    .byte   $00,$00,$00,$00,$00,$00,$00,$00 ; $f73b (*)
    .byte   $00,$00,$00,$00,$1d,$1d,$16,$16 ; $f743 (*)
    .byte   $0f,$0f,$00,$00,$00,$00,$00,$00 ; $f74b (*)
    .byte   $00,$00,$00,$12,$10,$10,$0c,$0c ; $f753 (*)
    .byte   $07,$07                         ; $f75b (*)
Lf75d
    .byte   $00                             ; $f75d (D)
Lf75e
    .byte   $00                             ; $f75e (D)
    .byte   $01,$01,$00,$03,$27,$03         ; $f75f (*)
Lf765
    .byte   $ea,$3c,$82,$44                 ; $f765 (D)
    .byte   $32,$2c,$8a,$da,$80,$9c,$da,$3a ; $f769 (*)
    .byte   $64,$a8,$da,$4a,$08,$04,$00,$0e ; $f771 (*)
    
    .byte   %11110000 ; |****    |            $f779 (P)
    .byte   %00010000 ; |   *    |            $f77a (P)
    .byte   %00010000 ; |   *    |            $f77b (P)
    .byte   %00010000 ; |   *    |            $f77c (P)
    .byte   %00010000 ; |   *    |            $f77d (P)
    .byte   %00010000 ; |   *    |            $f77e (P)
    .byte   %00010000 ; |   *    |            $f77f (P)
    .byte   %00010000 ; |   *    |            $f780 (P)
    .byte   %00010000 ; |   *    |            $f781 (P)
    .byte   %00010000 ; |   *    |            $f782 (P)
    .byte   %00010000 ; |   *    |            $f783 (P)
    .byte   %00010000 ; |   *    |            $f784 (P)
    
    .byte   $ff,$00,$00,$00,$38,$00,$00,$00 ; $f785 (*)
    .byte   $60,$20,$20,$23,$ff,$80,$80,$00 ; $f78d (*)
    .byte   $00,$00,$1c,$04,$00,$00,$00,$00 ; $f795 (*)
    
    .byte   %11111111 ; |********|            $f79d (P)
    .byte   %00000000 ; |        |            $f79e (P)
    .byte   %00000000 ; |        |            $f79f (P)
    .byte   %00000000 ; |        |            $f7a0 (P)
    .byte   %00000000 ; |        |            $f7a1 (P)
    .byte   %00000000 ; |        |            $f7a2 (P)
    .byte   %00000000 ; |        |            $f7a3 (P)
    .byte   %00000000 ; |        |            $f7a4 (P)
    .byte   %00000000 ; |        |            $f7a5 (P)
    .byte   %00000000 ; |        |            $f7a6 (P)
    .byte   %00000000 ; |        |            $f7a7 (P)
    .byte   %00000000 ; |        |            $f7a8 (P)
    
    .byte   $00,$07,$1f,$3f,$7f,$ff,$00,$00 ; $f7a9 (*)
    .byte   $00,$00,$00,$00,$00,$00,$60,$20 ; $f7b1 (*)
    .byte   $21,$ff,$00,$00,$00,$80,$80,$80 ; $f7b9 (*)
    .byte   $80,$00,$00,$00,$07             ; $f7c1 (*)
Lf7c6
    .byte   $4f                             ; $f7c6 (D)
    .byte   $cf,$8f                         ; $f7c7 (*)
Lf7c9
    .byte   $f6                             ; $f7c9 (D)
    .byte   $f6,$f6                         ; $f7ca (*)
Lf7cc
    .byte   $75                             ; $f7cc (*)
    .byte   $75                             ; $f7cd (D)
    .byte   $75,$9a                         ; $f7ce (*)
Lf7d0
    .byte   $81                             ; $f7d0 (*)
    .byte   $99                             ; $f7d1 (D)
    .byte   $aa,$9d                         ; $f7d2 (*)
Lf7d4
    .byte   $8d                             ; $f7d4 (*)
    .byte   $99                             ; $f7d5 (D)
    .byte   $b6,$9d                         ; $f7d6 (*)
Lf7d8
    .byte   $24                             ; $f7d8 (D)
    .byte   $28,$08,$20,$00,$48,$40,$54,$58 ; $f7d9 (*)
    .byte   $25,$29,$49,$55,$59,$a8,$88,$98 ; $f7e1 (*)
    .byte   $90,$a1,$83,$e8,$c8,$e0,$c0,$e9 ; $f7e9 (*)
    .byte   $e2,$c1,$23,$45,$00,$00,$00,$00 ; $f7f1 (*)
    .byte   $00,$00,$00                     ; $f7f9 (*)
    .byte   $00,$f0                         ; $f7fc (D)
Lf7fe
    .byte   $23                             ; $f7fe (D)
    .byte   $45                             ; $f7ff (*)
