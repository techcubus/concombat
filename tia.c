/*
 * tia.c — Terminal TIA emulator implementation
 */
#include "tia.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>
#include <math.h>
#include <unistd.h>
#include <termios.h>
#include <fcntl.h>
#include <sys/ioctl.h>

/* -----------------------------------------------------------------------
 * NTSC palette (computed at init time)
 * --------------------------------------------------------------------- */
uint8_t TIA_PAL_R[128];
uint8_t TIA_PAL_G[128];
uint8_t TIA_PAL_B[128];

static uint8_t clamp8(double v)
{
    if (v < 0) return 0;
    if (v > 255) return 255;
    return (uint8_t)v;
}

static void init_palette(void)
{
    /* Atari 2600 NTSC palette via YIQ model.
       Reg value v: bits 7-4 = hue (0-15), bits 3-1 = luma (0-7).
       Index i = v >> 1, so hue = i >> 3, luma = i & 7.            */
    for (int i = 0; i < 128; i++) {
        int hue  = (i >> 3) & 0xF;
        int luma = i & 0x7;
        double Y = luma * 32.0 + 16.0;   /* 16..240 */

        if (hue == 0) {
            uint8_t g = clamp8(Y);
            TIA_PAL_R[i] = TIA_PAL_G[i] = TIA_PAL_B[i] = g;
        } else {
            /* Phase offset chosen to match Stella/Altirra palette visually */
            double angle = ((hue - 1) * 24.0 - 90.0) * M_PI / 180.0;
            double sat   = 80.0;  /* chroma amplitude */
            double I = cos(angle) * sat;
            double Q = sin(angle) * sat;
            TIA_PAL_R[i] = clamp8(Y + 0.956*I + 0.621*Q);
            TIA_PAL_G[i] = clamp8(Y - 0.272*I - 0.647*Q);
            TIA_PAL_B[i] = clamp8(Y - 1.106*I + 1.703*Q);
        }
    }
}

/* -----------------------------------------------------------------------
 * Terminal control
 * --------------------------------------------------------------------- */
static struct termios g_old_term;
static int g_term_init = 0;

void tia_init(void)
{
    init_palette();

    tcgetattr(STDIN_FILENO, &g_old_term);
    struct termios raw = g_old_term;
    raw.c_iflag &= ~(IXON | ICRNL | BRKINT | INPCK | ISTRIP);
    raw.c_lflag &= ~(ECHO | ICANON | ISIG | IEXTEN);
    raw.c_oflag &= ~OPOST;
    raw.c_cflag |= CS8;
    raw.c_cc[VMIN]  = 0;
    raw.c_cc[VTIME] = 0;
    tcsetattr(STDIN_FILENO, TCSANOW, &raw);

    /* Make stdin non-blocking */
    int flags = fcntl(STDIN_FILENO, F_GETFL, 0);
    fcntl(STDIN_FILENO, F_SETFL, flags | O_NONBLOCK);

    /* Hide cursor, clear screen */
    write(STDOUT_FILENO, "\033[?25l\033[2J", 10);
    g_term_init = 1;
}

void tia_shutdown(void)
{
    if (!g_term_init) return;
    /* Show cursor, reset attributes, move to bottom */
    write(STDOUT_FILENO, "\033[?25h\033[0m\033[99;1H\r\n", 20);
    tcsetattr(STDIN_FILENO, TCSANOW, &g_old_term);
    int flags = fcntl(STDIN_FILENO, F_GETFL, 0);
    fcntl(STDIN_FILENO, F_SETFL, flags & ~O_NONBLOCK);
    g_term_init = 0;
}

/* -----------------------------------------------------------------------
 * Key input
 * --------------------------------------------------------------------- */
int tia_getkey(void)
{
    unsigned char buf[4];
    int n = (int)read(STDIN_FILENO, buf, 1);
    if (n <= 0) return -1;

    if (buf[0] == 0x1B) {  /* escape sequence */
        n = (int)read(STDIN_FILENO, buf + 1, 2);
        if (n < 2) return 0x1B;
        if (buf[1] == '[') {
            switch (buf[2]) {
                case 'A': return TIA_KEY_UP;
                case 'B': return TIA_KEY_DOWN;
                case 'C': return TIA_KEY_RIGHT;
                case 'D': return TIA_KEY_LEFT;
            }
        }
        return 0x1B;
    }
    return buf[0];
}

/* -----------------------------------------------------------------------
 * Framebuffer helpers
 * --------------------------------------------------------------------- */
void tia_clear(TIA *tia)
{
    uint8_t bk = tia->COLUBK;
    for (int y = 0; y < TIA_H; y++)
        memset(tia->fb[y], bk, TIA_W);
}

void tia_fill_rect(TIA *tia, int x1, int y1, int x2, int y2, uint8_t col)
{
    if (x1 > x2) { int t = x1; x1 = x2; x2 = t; }
    if (y1 > y2) { int t = y1; y1 = y2; y2 = t; }
    if (x1 < 0) x1 = 0;
    if (y1 < 0) y1 = 0;
    if (x2 >= TIA_W) x2 = TIA_W - 1;
    if (y2 >= TIA_H) y2 = TIA_H - 1;
    for (int y = y1; y <= y2; y++)
        memset(tia->fb[y] + x1, col, x2 - x1 + 1);
}

/* -----------------------------------------------------------------------
 * Playfield bit lookup
 * Returns 1 if the playfield register pattern has a set bit at pixel x.
 * --------------------------------------------------------------------- */
static int pf_bit(int x, uint8_t PF0, uint8_t PF1, uint8_t PF2, uint8_t CTRLPF)
{
    /* Normalise to left-half equivalent (0-79) */
    int half = x;
    if (x >= TIA_W / 2) {
        if (CTRLPF & CTRLPF_MIRROR)
            half = TIA_W - 1 - x;  /* mirror */
        else
            half = x - TIA_W / 2;  /* repeat */
    }

    /* Each bit covers 4 pixels */
    int slot = half / 4;  /* 0-19 */
    switch (slot) {
        /* PF0: D4-D7, D4 leftmost (bits 4-7 → slots 0-3) */
        case  0: return (PF0 >> 4) & 1;
        case  1: return (PF0 >> 5) & 1;
        case  2: return (PF0 >> 6) & 1;
        case  3: return (PF0 >> 7) & 1;
        /* PF1: D7-D0, D7 leftmost (slots 4-11) */
        case  4: return (PF1 >> 7) & 1;
        case  5: return (PF1 >> 6) & 1;
        case  6: return (PF1 >> 5) & 1;
        case  7: return (PF1 >> 4) & 1;
        case  8: return (PF1 >> 3) & 1;
        case  9: return (PF1 >> 2) & 1;
        case 10: return (PF1 >> 1) & 1;
        case 11: return (PF1 >> 0) & 1;
        /* PF2: D0-D7, D0 leftmost (slots 12-19) */
        case 12: return (PF2 >> 0) & 1;
        case 13: return (PF2 >> 1) & 1;
        case 14: return (PF2 >> 2) & 1;
        case 15: return (PF2 >> 3) & 1;
        case 16: return (PF2 >> 4) & 1;
        case 17: return (PF2 >> 5) & 1;
        case 18: return (PF2 >> 6) & 1;
        case 19: return (PF2 >> 7) & 1;
    }
    return 0;
}

/* -----------------------------------------------------------------------
 * Player sprite bit lookup.
 * Returns the sprite bitmap bit (0 or 1) for pixel x, given player
 * horizontal position resp, NUSIZ, and REFP.  Returns -1 if not covered.
 * --------------------------------------------------------------------- */
static int player_pixel(int x, int resp, uint8_t nusiz, uint8_t refp,
                         const uint8_t *grp, int row)
{
    int size_mode = nusiz & 0x07;
    int width, scale;

    switch (size_mode) {
        case NUSIZ_2X: width = 16; scale = 2; break;
        case NUSIZ_4X: width = 32; scale = 4; break;
        default:       width =  8; scale = 1; break;
    }

    /* Multi-copy offsets (in 8-pixel units) relative to resp */
    int offsets[3] = {0, 0, 0};
    int ncopies = 1;
    switch (size_mode) {
        case NUSIZ_2CLOSE: offsets[1] = 16;  ncopies = 2; break;
        case NUSIZ_2MED:   offsets[1] = 32;  ncopies = 2; break;
        case NUSIZ_2WIDE:  offsets[1] = 64;  ncopies = 2; break;
        case NUSIZ_3CLOSE: offsets[1] = 16; offsets[2] = 32; ncopies = 3; break;
        case NUSIZ_3MED:   offsets[1] = 32; offsets[2] = 64; ncopies = 3; break;
        default: break;
    }

    for (int c = 0; c < ncopies; c++) {
        int x0 = resp + offsets[c];
        if (x < x0 || x >= x0 + width) continue;

        int bit_idx = (x - x0) / scale;  /* 0-7 */
        if (refp & REFP_REFLECT)
            bit_idx = 7 - bit_idx;
        /* TIA sprite: bit 7 is leftmost */
        return (grp[row] >> (7 - bit_idx)) & 1;
    }
    return -1;
}

/* -----------------------------------------------------------------------
 * Composite sprites / PF on top of existing fb contents.
 * Each sprite row is stretched 2× vertically so that an 8-row sprite
 * occupies 16 TIA pixel rows = 4 braille character rows (one full cell
 * per two sprite rows), making the shapes legible.
 * --------------------------------------------------------------------- */
#define SPRITE_VSCALE 2   /* vertical stretch factor for player sprites */

void tia_composite(TIA *tia)
{
    uint8_t bk = tia->COLUBK;

    for (int y = 0; y < TIA_H; y++) {
        for (int x = 0; x < TIA_W; x++) {
            uint8_t col = tia->fb[y][x];  /* may already have wall data */

            /* Playfield (if not already set by wall pre-draw) */
            if (col == bk && pf_bit(x, tia->PF0, tia->PF1, tia->PF2, tia->CTRLPF)) {
                if (tia->CTRLPF & CTRLPF_SCORE)
                    col = (x < TIA_W / 2) ? tia->COLUP0 : tia->COLUP1;
                else
                    col = tia->COLUPF;
            }

            int pf_priority = (tia->CTRLPF & CTRLPF_PRI) && (col != bk);

            if (!pf_priority) {
                /* Missile 0 */
                if ((tia->ENAM0 & 0x02) && x == tia->RESM0 &&
                    y >= tia->POSM0 && y < tia->POSM0 + 4)
                    col = tia->COLUP0;

                /* Missile 1 */
                if ((tia->ENAM1 & 0x02) && x == tia->RESM1 &&
                    y >= tia->POSM1 && y < tia->POSM1 + 4)
                    col = tia->COLUP1;

                /* Player 0 (SPRITE_VSCALE rows per GRP row) */
                int sp0_h = 8 * SPRITE_VSCALE;
                if (y >= tia->POSP0 && y < tia->POSP0 + sp0_h) {
                    int row = (y - tia->POSP0) / SPRITE_VSCALE;
                    int bit = player_pixel(x, tia->RESP0, tia->NUSIZ0,
                                           tia->REFP0, tia->GRP0, row);
                    if (bit > 0) col = tia->COLUP0;
                }

                /* Player 1 */
                int sp1_h = 8 * SPRITE_VSCALE;
                if (y >= tia->POSP1 && y < tia->POSP1 + sp1_h) {
                    int row = (y - tia->POSP1) / SPRITE_VSCALE;
                    int bit = player_pixel(x, tia->RESP1, tia->NUSIZ1,
                                           tia->REFP1, tia->GRP1, row);
                    if (bit > 0) col = tia->COLUP1;
                }
            }

            tia->fb[y][x] = col;
        }
    }
}

/* -----------------------------------------------------------------------
 * Braille rendering
 *
 * Braille dot layout (Unicode U+2800 + bitmask):
 *   col→  0       1
 * row 0: dot1=0x01  dot4=0x08
 * row 1: dot2=0x02  dot5=0x10
 * row 2: dot3=0x04  dot6=0x20
 * row 3: dot7=0x40  dot8=0x80
 *
 * UTF-8 for U+2800..U+28FF:
 *   byte0 = 0xE2
 *   byte1 = 0xA0 | (codepoint_offset >> 6)
 *   byte2 = 0x80 | (codepoint_offset & 0x3F)
 * --------------------------------------------------------------------- */

static const uint8_t BRAILLE_BIT[4][2] = {
    {0x01, 0x08},
    {0x02, 0x10},
    {0x04, 0x20},
    {0x40, 0x80},
};

/* Append ANSI 24-bit fg colour sequence to buf, return bytes written. */
static int ansi_fg(char *buf, uint8_t r, uint8_t g, uint8_t b)
{
    return sprintf(buf, "\033[38;2;%d;%d;%dm", r, g, b);
}

/* Append ANSI 24-bit bg colour sequence to buf, return bytes written. */
static int ansi_bg(char *buf, uint8_t r, uint8_t g, uint8_t b)
{
    return sprintf(buf, "\033[48;2;%d;%d;%dm", r, g, b);
}

void tia_flush(TIA *tia)
{
    /* Worst-case: ~35 bytes per cell × 80×24 = 67200 + HUD + cursor = 80KB */
    static char outbuf[131072];
    int len = 0;

    /* Move cursor to game field start (1-based terminal coords) */
    len += sprintf(outbuf + len, "\033[%dH", GAME_ROW + 1);

    /* track last emitted fg/bg colours to skip redundant escape codes */
    uint8_t cur_fr = 0xFF, cur_fg = 0xFF, cur_fb = 0xFF;
    uint8_t cur_br = 0xFF, cur_bg = 0xFF, cur_bb = 0xFF;

    for (int cy = 0; cy < CHAR_H; cy++) {
        for (int cx = 0; cx < CHAR_W; cx++) {
            int px0 = cx * 2;
            int py0 = cy * 4;

            /* Count colours in this 2×4 block */
            uint8_t colours[8];
            int     counts[8];
            int     nc = 0;

            for (int dy = 0; dy < 4; dy++) {
                for (int dx = 0; dx < 2; dx++) {
                    uint8_t c = tia->fb[py0 + dy][px0 + dx];
                    int found = 0;
                    for (int k = 0; k < nc; k++) {
                        if (colours[k] == c) { counts[k]++; found = 1; break; }
                    }
                    if (!found && nc < 8) {
                        colours[nc] = c; counts[nc] = 1; nc++;
                    }
                }
            }

            uint8_t fg_col, bg_col;
            if (nc == 1) {
                fg_col = bg_col = colours[0];
            } else {
                /* bg = COLUBK if present (keeps background clean);
                   otherwise the most-common colour.
                   fg = most common colour that isn't bg.           */
                int bgi = -1;
                for (int k = 0; k < nc; k++) {
                    if (colours[k] == tia->COLUBK) { bgi = k; break; }
                }
                if (bgi < 0) {
                    bgi = 0;
                    for (int k = 1; k < nc; k++)
                        if (counts[k] > counts[bgi]) bgi = k;
                }
                int fgi = -1;
                for (int k = 0; k < nc; k++) {
                    if (k == bgi) continue;
                    if (fgi < 0 || counts[k] > counts[fgi]) fgi = k;
                }
                bg_col = colours[bgi];
                fg_col = (fgi >= 0) ? colours[fgi] : bg_col;
            }

            /* Map palette index (even reg value) to palette array index */
            uint8_t fg_idx = fg_col >> 1;
            uint8_t bg_idx = bg_col >> 1;
            uint8_t fg_r = TIA_PAL_R[fg_idx], fg_g = TIA_PAL_G[fg_idx], fg_b = TIA_PAL_B[fg_idx];
            uint8_t bg_r = TIA_PAL_R[bg_idx], bg_g = TIA_PAL_G[bg_idx], bg_b = TIA_PAL_B[bg_idx];

            /* Only emit colour codes when they change */
            if (fg_r != cur_fr || fg_g != cur_fg || fg_b != cur_fb) {
                len += ansi_fg(outbuf + len, fg_r, fg_g, fg_b);
                cur_fr = fg_r; cur_fg = fg_g; cur_fb = fg_b;
            }
            if (bg_r != cur_br || bg_g != cur_bg || bg_b != cur_bb) {
                len += ansi_bg(outbuf + len, bg_r, bg_g, bg_b);
                cur_br = bg_r; cur_bg = bg_g; cur_bb = bg_b;  /* NOLINT */
            }

            if (fg_col == bg_col) {
                /* Solid colour — space character */
                outbuf[len++] = ' ';
            } else {
                /* Braille dots mark pixels whose colour matches fg_col */
                uint8_t bits = 0;
                for (int dy = 0; dy < 4; dy++) {
                    for (int dx = 0; dx < 2; dx++) {
                        if (tia->fb[py0 + dy][px0 + dx] == fg_col)
                            bits |= BRAILLE_BIT[dy][dx];
                    }
                }

                if (bits == 0) {
                    outbuf[len++] = ' ';
                } else {
                    /* UTF-8 encode U+2800 + bits */
                    outbuf[len++] = 0xE2;
                    outbuf[len++] = 0xA0 | (bits >> 6);
                    outbuf[len++] = 0x80 | (bits & 0x3F);
                }
            }
        }
        /* End of row: reset colours and newline */
        len += sprintf(outbuf + len, "\033[0m\r\n");
        cur_fr = cur_fg = cur_fb = 0xFF;
        cur_br = cur_bg = cur_bb = 0xFF;  /* NOLINT */
    }

    write(STDOUT_FILENO, outbuf, len);
}

void tia_render(TIA *tia)
{
    tia_composite(tia);
    tia_flush(tia);
}

/* -----------------------------------------------------------------------
 * HUD (row 0 of terminal, above game field)
 * --------------------------------------------------------------------- */
void tia_hud_clear(void)
{
    write(STDOUT_FILENO, "\033[1;1H\033[2K", 10);
}

void tia_hud(int col, const char *fmt, ...)
{
    char buf[256];
    va_list ap;
    va_start(ap, fmt);
    int n = vsnprintf(buf, sizeof(buf), fmt, ap);
    va_end(ap);
    if (n <= 0) return;

    char esc[64];
    int elen = sprintf(esc, "\033[1;%dH\033[0m\033[37m", col + 1);
    write(STDOUT_FILENO, esc, elen);
    write(STDOUT_FILENO, buf, n);
}
