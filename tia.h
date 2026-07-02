/*
 * tia.h — Terminal TIA emulator
 *
 * Models the Atari 2600 TIA chip registers and composites them
 * to a 160×96 pixel framebuffer rendered with Unicode braille chars
 * (2×4 pixels per terminal cell → 80×24 character output + 1 HUD row).
 *
 * Non-standard extensions vs real TIA:
 *   - GRP0/GRP1 are 8-row arrays, not single-scanline registers
 *   - POSP0/POSP1/POSM0/POSM1 give explicit Y position (real TIA uses timing)
 *   - Walls drawn directly into fb before tia_render() is called
 */
#pragma once
#include <stdint.h>

#define TIA_W    160   /* pixels wide  */
#define TIA_H     96   /* pixels tall  */
#define CHAR_W   (TIA_W / 2)   /* 80 braille chars wide */
#define CHAR_H   (TIA_H / 4)   /* 24 braille chars tall */
#define HUD_ROW   0             /* terminal row for score/status */
#define GAME_ROW  1             /* first terminal row of game field */

/* Atari 2600 NTSC palette (128 entries).
   Register value v maps to index v>>1.
   Computed at tia_init() time via NTSC YIQ model. */
extern uint8_t TIA_PAL_R[128];
extern uint8_t TIA_PAL_G[128];
extern uint8_t TIA_PAL_B[128];

/* Color register values (from Combat ROM constants) */
#define COL_BLACK       0x00
#define COL_YELLOW      0x1C   /* bright gold  */
#define COL_BROWN       0x20
#define COL_ORANGE      0x38
#define COL_RED         0x44
#define COL_VIOLET      0x68
#define COL_BLUE        0x8C   /* mid blue     */
#define COL_CYAN        0xA8
#define COL_GREEN       0xC6   /* bright green */
#define COL_WHITE       0x0E
#define COL_LGRAY       0x0A
#define COL_DGRAY       0x06

/* NUSIZ player/missile register (bits 0-2 = player, bits 4-5 = missile size) */
#define NUSIZ_1X        0x00   /* 1 copy, normal width (8px) */
#define NUSIZ_2CLOSE    0x01
#define NUSIZ_2MED      0x02
#define NUSIZ_3CLOSE    0x03
#define NUSIZ_2WIDE     0x04
#define NUSIZ_2X        0x05   /* 1 copy, double width (16px) */
#define NUSIZ_3MED      0x06
#define NUSIZ_4X        0x07   /* 1 copy, quad width  (32px) */

#define NUSIZ_M1PX      0x00   /* missile: 1 pixel */
#define NUSIZ_M2PX      0x10   /* missile: 2 pixels */
#define NUSIZ_M4PX      0x20   /* missile: 4 pixels */
#define NUSIZ_M8PX      0x30   /* missile: 8 pixels */

/* CTRLPF bits */
#define CTRLPF_MIRROR   0x01   /* right half mirrors left */
#define CTRLPF_SCORE    0x02   /* left PF=COLUP0, right PF=COLUP1 */
#define CTRLPF_PRI      0x04   /* PF/ball over players/missiles */

/* REFP bit */
#define REFP_REFLECT    0x08

typedef struct {
    /* --- Color registers (Atari reg values: even 0x00-0xFE) --- */
    uint8_t  COLUBK;    /* background                       */
    uint8_t  COLUPF;    /* playfield                        */
    uint8_t  COLUP0;    /* player 0 / missile 0             */
    uint8_t  COLUP1;    /* player 1 / missile 1             */

    /* --- Playfield --- */
    uint8_t  PF0, PF1, PF2;
    uint8_t  CTRLPF;

    /* --- Player 0 --- */
    uint8_t  GRP0[8];   /* 8 sprite rows, top→bottom        */
    uint8_t  REFP0;     /* REFP_REFLECT to mirror           */
    uint8_t  NUSIZ0;    /* size/copies (NUSIZ_* constants)  */
    int16_t  RESP0;     /* horizontal pixel pos (0-159)     */
    int16_t  POSP0;     /* vertical pixel pos  (extension)  */

    /* --- Player 1 --- */
    uint8_t  GRP1[8];
    uint8_t  REFP1;
    uint8_t  NUSIZ1;
    int16_t  RESP1;
    int16_t  POSP1;

    /* --- Missile 0 --- */
    uint8_t  ENAM0;     /* bit 1: enable                    */
    int16_t  RESM0;     /* horizontal pixel pos             */
    int16_t  POSM0;     /* vertical pixel pos  (extension)  */

    /* --- Missile 1 --- */
    uint8_t  ENAM1;
    int16_t  RESM1;
    int16_t  POSM1;

    /* --- Framebuffer ---
       Colour register values (0x00-0xFE even), or 0xFF = unset (draw BG).
       Game writes walls here before calling tia_render().               */
    uint8_t  fb[TIA_H][TIA_W];
} TIA;

/* -----------------------------------------------------------------------
 * Terminal / display API
 * --------------------------------------------------------------------- */

/* Set up raw terminal, compute NTSC palette, hide cursor. */
void tia_init(void);

/* Restore terminal state and show cursor. */
void tia_shutdown(void);

/* Non-blocking key read.  Returns -1 if no key available.
   Arrow keys returned as TIA_KEY_* constants.              */
int  tia_getkey(void);

#define TIA_KEY_UP    256
#define TIA_KEY_DOWN  257
#define TIA_KEY_LEFT  258
#define TIA_KEY_RIGHT 259
#define TIA_KEY_ENTER 260

/* Fill fb with COLUBK (call before drawing walls). */
void tia_clear(TIA *tia);

/* Write col×row rectangle of colour directly into fb.
   Coordinates in TIA pixels.  Clips to frame.         */
void tia_fill_rect(TIA *tia, int x1, int y1, int x2, int y2, uint8_t col);

/* Composite TIA sprite/missile registers onto fb (call after tia_clear). */
void tia_composite(TIA *tia);

/* Render current fb to terminal as braille with 24-bit ANSI colour. */
void tia_flush(TIA *tia);

/* Convenience: tia_composite() + tia_flush(). */
void tia_render(TIA *tia);

/* Draw text on the HUD row (row 0) at terminal column col. */
void tia_hud(int col, const char *fmt, ...);

/* Erase the HUD row. */
void tia_hud_clear(void);
