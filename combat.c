/*
 * Combat (1977) — Atari 2600
 * Ported from 6502 assembly disassembly; TIA register model
 * rendered via Unicode braille to a raw terminal.
 *
 * Original: Atari, 1977.  Disassembly: Combat - Tank-Plus.bin
 *
 * Controls:
 *   Player 1: A/D = turn, W = forward, S = reverse, SPACE = fire
 *   Player 2: Left/Right = turn, Up = forward, Down = reverse, Enter = fire
 *   G = cycle game variant   R = reset   P = pause/resume   Q = quit
 *
 * Build: gcc -o combat combat.c tia.c -lm
 */

#include "tia.h"
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <time.h>
#include <unistd.h>
#include <signal.h>

/* -----------------------------------------------------------------------
 * Field dimensions (in "game units" — floating-point logical space).
 * These map to TIA_W × TIA_H pixels via G2TX / G2TY.
 * --------------------------------------------------------------------- */
#define FIELD_W     78.0f
#define FIELD_H     22.0f
#define MAX_SHOTS    4
#define MAX_WALLS   20
#define TICK_US     33333   /* ~30 fps */

/* Convert game units to TIA pixels */
#define G2TX(x)  ((int)((x) * TIA_W / FIELD_W))
#define G2TY(y)  ((int)((y) * TIA_H / FIELD_H))

/* Directions: 0=right,1=up-right,2=up,3=up-left,4=left,5=down-left,6=down,7=down-right */
#define DIR_COUNT  8
static const int DIR_DX[DIR_COUNT] = { 1, 1, 0,-1,-1,-1, 0, 1};
static const int DIR_DY[DIR_COUNT] = { 0,-1,-1,-1, 0, 1, 1, 1};

/* Score limit */
#define SCORE_MAX  15

/* Game variant flags */
#define GV_PLANE     0x80
#define GV_2SHOT     0x08
#define GV_RICOCHET  0x40
#define GV_INVIS     0x20

/* -----------------------------------------------------------------------
 * Sprite bitmaps — ROM data as-is from $f64f (tanks) and $f68f (biplanes).
 * 8 directions × 8 scanline rows (top→bottom); bit 7 = leftmost pixel.
 * --------------------------------------------------------------------- */
static const uint8_t TANK_GFX[DIR_COUNT][8] = {
    {0x00,0xfc,0xfc,0x38,0x3f,0x38,0xfc,0xfc},  /* 0: right     */
    {0x1c,0x78,0xfb,0x7c,0x1c,0x1f,0x3e,0x18},  /* 1: up-right  */
    {0x19,0x3a,0x7c,0xff,0xdf,0x0e,0x1c,0x18},  /* 2: up        */
    {0x24,0x64,0x79,0xff,0xff,0x4e,0x0e,0x04},  /* 3: up-left   */
    {0x08,0x08,0x6b,0x7f,0x7f,0x7f,0x63,0x63},  /* 4: left      */
    {0x24,0x26,0x9e,0xff,0xff,0x72,0x70,0x20},  /* 5: down-left */
    {0x98,0x5c,0x3e,0xff,0xfb,0x70,0x38,0x18},  /* 6: down      */
    {0x38,0x1e,0xdf,0x3e,0x38,0xf8,0x7c,0x18},  /* 7: down-right*/
};

static const uint8_t PLANE_GFX[DIR_COUNT][8] = {
    {0x60,0x70,0x78,0xff,0x78,0x70,0x60,0x00},  /* 0: right     */
    {0x00,0xc1,0xfe,0x7c,0x78,0x30,0x30,0x30},  /* 1: up-right  */
    {0x00,0x03,0x06,0xfc,0xfc,0x3c,0x0c,0x0c},  /* 2: up        */
    {0x02,0x04,0x0c,0x1c,0xfc,0xfc,0x1e,0x06},  /* 3: up-left   */
    {0x10,0x10,0x10,0x38,0x7c,0xfe,0xfe,0x10},  /* 4: left      */
    {0x40,0x20,0x30,0x38,0x3f,0x3f,0x78,0x60},  /* 5: down-left */
    {0x40,0x60,0x3f,0x1f,0x1e,0x1e,0x18,0x18},  /* 6: down      */
    {0x00,0x83,0x7f,0x3e,0x1e,0x0c,0x0c,0x0c},  /* 7: down-right*/
};

/* -----------------------------------------------------------------------
 * Data structures (same logical model as before)
 * --------------------------------------------------------------------- */
typedef struct {
    float x, y;
    int   dir;
    int   score;
    int   shoot_cd;
    int   alive;
    int   flash;
} Player;

typedef struct {
    float x, y;
    float dx, dy;
    int   active;
    int   owner;
    int   bounces;
    int   age;
} Shot;

typedef struct {
    int x1, y1, x2, y2;
} Wall;

typedef struct {
    int    game_variant;
    int    variant_idx;
    Player p[2];
    Shot   shots[MAX_SHOTS];
    Wall   walls[MAX_WALLS];
    int    n_walls;
    int    frame;
    int    game_over;
    int    paused;
    float  speed;
    float  shot_speed;
} GameState;

/* -----------------------------------------------------------------------
 * Wall layouts (derived from ROM PF0/PF1/PF2 playfield data)
 * Coordinates in game units.
 * --------------------------------------------------------------------- */
typedef struct { int x1,y1,x2,y2; } WallDef;

static const WallDef LAYOUT0[] = {{0,0,0,0}};
static const int     LAYOUT0_N = 0;

static const WallDef LAYOUT1[] = {
    {FIELD_W/2-1,  2, FIELD_W/2-1, FIELD_H-3},
    {5, FIELD_H/2, FIELD_W-6, FIELD_H/2},
};
static const int LAYOUT1_N = 2;

static const WallDef LAYOUT2[] = {
    {10, 4, 10, 10}, {10, 4, 30, 4}, {30, 4, 30, 10},
    {FIELD_W-11, 4, FIELD_W-11, 10},
    {FIELD_W-31, 4, FIELD_W-11, 4},
    {FIELD_W-31, 4, FIELD_W-31, 10},
    {FIELD_W/2-5, FIELD_H/2-2, FIELD_W/2+5, FIELD_H/2-2},
};
static const int LAYOUT2_N = 7;

static const WallDef LAYOUT3[] = {
    {15, 2, 15, FIELD_H/2-2}, {15, FIELD_H/2+2, 15, FIELD_H-3},
    {FIELD_W-16, 2, FIELD_W-16, FIELD_H/2-2},
    {FIELD_W-16, FIELD_H/2+2, FIELD_W-16, FIELD_H-3},
    {FIELD_W/2-8, FIELD_H/2, FIELD_W/2+8, FIELD_H/2},
};
static const int LAYOUT3_N = 5;

/* -----------------------------------------------------------------------
 * Variant table
 * --------------------------------------------------------------------- */
typedef struct {
    const char *name;
    int   flags;
    int   layout;
    float speed;
    float shot_speed;
    int   max_bounces;
} Variant;

static const Variant VARIANTS[] = {
    {"Tank - Open Field",            0,                    0, 0.4f, 0.8f, 0},
    {"Tank - Open (2-Shot)",         GV_2SHOT,             0, 0.4f, 0.8f, 0},
    {"Tank - Ricochet",              GV_RICOCHET,          0, 0.4f, 0.8f, 3},
    {"Tank - Ricochet (2-Shot)",     GV_RICOCHET|GV_2SHOT, 0, 0.4f, 0.8f, 3},
    {"Tank - Maze",                  0,                    2, 0.4f, 0.8f, 0},
    {"Tank - Maze (Ricochet)",       GV_RICOCHET,          2, 0.4f, 0.8f, 3},
    {"Tank - Maze (2-Shot)",         GV_2SHOT,             2, 0.4f, 0.8f, 0},
    {"Tank - Maze (Rico+2)",         GV_RICOCHET|GV_2SHOT, 2, 0.4f, 0.8f, 3},
    {"Tank - Channels",              0,                    3, 0.4f, 0.8f, 0},
    {"Tank - Channels (Ricochet)",   GV_RICOCHET,          3, 0.4f, 0.8f, 3},
    {"Tank - Channels (2-Shot)",     GV_2SHOT,             3, 0.4f, 0.8f, 0},
    {"Biplane",                      GV_PLANE,             0, 0.7f, 1.0f, 0},
    {"Biplane (2-Shot)",             GV_PLANE|GV_2SHOT,    0, 0.7f, 1.0f, 0},
    {"Jet Fighter",                  GV_PLANE,             0, 1.0f, 1.4f, 0},
    {"Jet Fighter (2-Shot)",         GV_PLANE|GV_2SHOT,    0, 1.0f, 1.4f, 0},
};
#define N_VARIANTS 15

/* -----------------------------------------------------------------------
 * Forward declarations
 * --------------------------------------------------------------------- */
static void init_game(GameState *gs, int variant_idx);
static void handle_input(GameState *gs, int ch);
static void update_game(GameState *gs);
static void draw_game(GameState *gs, TIA *tia);
static int  point_in_wall(float x, float y, GameState *gs);
static int  shot_hits_wall(Shot *s, GameState *gs, float *nx, float *ny);
static void fire_shot(GameState *gs, int player);
static int  shots_for_player(GameState *gs, int p);

/* -----------------------------------------------------------------------
 * Signal handler for clean shutdown
 * --------------------------------------------------------------------- */
static volatile int g_quit = 0;
static void on_signal(int sig) { (void)sig; g_quit = 1; }

/* -----------------------------------------------------------------------
 * main
 * --------------------------------------------------------------------- */
int main(void)
{
    srand((unsigned)time(NULL));

    signal(SIGINT,  on_signal);
    signal(SIGTERM, on_signal);

    tia_init();

    TIA tia;
    memset(&tia, 0, sizeof(tia));
    tia.COLUBK  = COL_BLACK;
    tia.COLUPF  = COL_WHITE;
    tia.COLUP0  = COL_YELLOW;
    tia.COLUP1  = COL_BLUE;
    tia.CTRLPF  = CTRLPF_MIRROR | CTRLPF_PRI;
    tia.NUSIZ0  = NUSIZ_1X;
    tia.NUSIZ1  = NUSIZ_1X;

    GameState gs;
    init_game(&gs, 0);

    while (!g_quit) {
        int ch = tia_getkey();
        if (ch == 'q' || ch == 'Q') break;

        handle_input(&gs, ch);
        if (!gs.paused && !gs.game_over)
            update_game(&gs);

        draw_game(&gs, &tia);
        usleep(TICK_US);
    }

    tia_shutdown();
    return 0;
}

/* -----------------------------------------------------------------------
 * Game initialisation
 * --------------------------------------------------------------------- */
static void init_game(GameState *gs, int variant_idx)
{
    if (variant_idx < 0) variant_idx = 0;
    if (variant_idx >= N_VARIANTS) variant_idx = N_VARIANTS - 1;

    memset(gs, 0, sizeof(*gs));
    gs->variant_idx  = variant_idx;
    const Variant *v = &VARIANTS[variant_idx];
    gs->game_variant = v->flags;
    gs->speed        = v->speed;
    gs->shot_speed   = v->shot_speed;

    gs->p[0].x = 8.0f;  gs->p[0].y = FIELD_H / 2.0f;
    gs->p[0].dir = 0;  gs->p[0].alive = 1;

    gs->p[1].x = FIELD_W - 9.0f;  gs->p[1].y = FIELD_H / 2.0f;
    gs->p[1].dir = 4;  gs->p[1].alive = 1;

    const WallDef *wd;
    int nw;
    switch (v->layout) {
        case 1:  wd = LAYOUT1; nw = LAYOUT1_N; break;
        case 2:  wd = LAYOUT2; nw = LAYOUT2_N; break;
        case 3:  wd = LAYOUT3; nw = LAYOUT3_N; break;
        default: wd = LAYOUT0; nw = LAYOUT0_N; break;
    }
    gs->n_walls = nw > MAX_WALLS ? MAX_WALLS : nw;
    for (int i = 0; i < gs->n_walls; i++) {
        gs->walls[i].x1 = wd[i].x1; gs->walls[i].y1 = wd[i].y1;
        gs->walls[i].x2 = wd[i].x2; gs->walls[i].y2 = wd[i].y2;
    }
}

/* -----------------------------------------------------------------------
 * Input handling
 * --------------------------------------------------------------------- */
static void handle_input(GameState *gs, int ch)
{
    if (ch < 0) return;

    switch (ch) {
        case 'r': case 'R': init_game(gs, gs->variant_idx); return;
        case 'g': case 'G': init_game(gs, (gs->variant_idx + 1) % N_VARIANTS); return;
        case 'p': case 'P': gs->paused = !gs->paused; return;
    }
    if (gs->game_over) return;

    /* Player 1: WASD + space */
    switch (ch) {
        case 'a': case 'A':
            gs->p[0].dir = (gs->p[0].dir + 1) % DIR_COUNT; break;
        case 'd': case 'D':
            gs->p[0].dir = (gs->p[0].dir + DIR_COUNT - 1) % DIR_COUNT; break;
        case 'w': case 'W': {
            float nx = gs->p[0].x + DIR_DX[gs->p[0].dir] * gs->speed;
            float ny = gs->p[0].y + DIR_DY[gs->p[0].dir] * gs->speed;
            if (nx > 1 && nx < FIELD_W-2 && ny > 1 && ny < FIELD_H-1 &&
                !point_in_wall(nx, ny, gs)) {
                gs->p[0].x = nx; gs->p[0].y = ny;
            }
            break;
        }
        case 's': case 'S': {
            float nx = gs->p[0].x - DIR_DX[gs->p[0].dir] * gs->speed;
            float ny = gs->p[0].y - DIR_DY[gs->p[0].dir] * gs->speed;
            if (nx > 1 && nx < FIELD_W-2 && ny > 1 && ny < FIELD_H-1 &&
                !point_in_wall(nx, ny, gs)) {
                gs->p[0].x = nx; gs->p[0].y = ny;
            }
            break;
        }
        case ' ': fire_shot(gs, 0); break;
    }

    /* Player 2: arrows + enter */
    switch (ch) {
        case TIA_KEY_LEFT:
            gs->p[1].dir = (gs->p[1].dir + 1) % DIR_COUNT; break;
        case TIA_KEY_RIGHT:
            gs->p[1].dir = (gs->p[1].dir + DIR_COUNT - 1) % DIR_COUNT; break;
        case TIA_KEY_UP: {
            float nx = gs->p[1].x + DIR_DX[gs->p[1].dir] * gs->speed;
            float ny = gs->p[1].y + DIR_DY[gs->p[1].dir] * gs->speed;
            if (nx > 1 && nx < FIELD_W-2 && ny > 1 && ny < FIELD_H-1 &&
                !point_in_wall(nx, ny, gs)) {
                gs->p[1].x = nx; gs->p[1].y = ny;
            }
            break;
        }
        case TIA_KEY_DOWN: {
            float nx = gs->p[1].x - DIR_DX[gs->p[1].dir] * gs->speed;
            float ny = gs->p[1].y - DIR_DY[gs->p[1].dir] * gs->speed;
            if (nx > 1 && nx < FIELD_W-2 && ny > 1 && ny < FIELD_H-1 &&
                !point_in_wall(nx, ny, gs)) {
                gs->p[1].x = nx; gs->p[1].y = ny;
            }
            break;
        }
        case TIA_KEY_ENTER: case '\r': case '\n':
            fire_shot(gs, 1); break;
    }
}

/* -----------------------------------------------------------------------
 * Collision helpers
 * --------------------------------------------------------------------- */
static int point_in_wall(float x, float y, GameState *gs)
{
    int ix = (int)x, iy = (int)y;
    for (int w = 0; w < gs->n_walls; w++) {
        Wall *wl = &gs->walls[w];
        int x1 = wl->x1 < wl->x2 ? wl->x1 : wl->x2;
        int x2 = wl->x1 < wl->x2 ? wl->x2 : wl->x1;
        int y1 = wl->y1 < wl->y2 ? wl->y1 : wl->y2;
        int y2 = wl->y1 < wl->y2 ? wl->y2 : wl->y1;
        if (ix >= x1 && ix <= x2 && iy >= y1 && iy <= y2) return 1;
    }
    return 0;
}

static int shot_hits_wall(Shot *s, GameState *gs, float *nx, float *ny)
{
    if (point_in_wall(s->x + s->dx, s->y, gs)) { *nx=-1; *ny=0; return 1; }
    if (point_in_wall(s->x, s->y + s->dy, gs)) { *nx=0; *ny=-1; return 1; }
    if (point_in_wall(s->x + s->dx, s->y + s->dy, gs)) { *nx=-1; *ny=-1; return 1; }
    return 0;
}

static int shots_for_player(GameState *gs, int p)
{
    int n = 0;
    for (int i = 0; i < MAX_SHOTS; i++)
        if (gs->shots[i].active && gs->shots[i].owner == p) n++;
    return n;
}

static void fire_shot(GameState *gs, int player)
{
    int max = (gs->game_variant & GV_2SHOT) ? 2 : 1;
    if (shots_for_player(gs, player) >= max) return;
    if (gs->p[player].shoot_cd > 0) return;

    for (int i = 0; i < MAX_SHOTS; i++) {
        if (!gs->shots[i].active) {
            int d = gs->p[player].dir;
            gs->shots[i].active  = 1;
            gs->shots[i].owner   = player;
            gs->shots[i].x       = gs->p[player].x + DIR_DX[d] * 1.5f;
            gs->shots[i].y       = gs->p[player].y + DIR_DY[d] * 1.5f;
            gs->shots[i].dx      = DIR_DX[d] * gs->shot_speed;
            gs->shots[i].dy      = DIR_DY[d] * gs->shot_speed;
            gs->shots[i].bounces = (gs->game_variant & GV_RICOCHET) ?
                                    VARIANTS[gs->variant_idx].max_bounces : 0;
            gs->shots[i].age     = 0;
            gs->p[player].shoot_cd = 8;
            break;
        }
    }
}

/* -----------------------------------------------------------------------
 * Game update
 * --------------------------------------------------------------------- */
static void update_game(GameState *gs)
{
    gs->frame++;

    for (int p = 0; p < 2; p++) {
        if (gs->p[p].shoot_cd > 0) gs->p[p].shoot_cd--;
        if (gs->p[p].flash > 0)    gs->p[p].flash--;
    }

    for (int i = 0; i < MAX_SHOTS; i++) {
        Shot *s = &gs->shots[i];
        if (!s->active) continue;
        s->age++;
        if (s->age > 80) { s->active = 0; continue; }

        float nx, ny;
        if (shot_hits_wall(s, gs, &nx, &ny)) {
            if (s->bounces > 0) {
                if (nx != 0) s->dx = -s->dx;
                if (ny != 0) s->dy = -s->dy;
                s->bounces--;
            } else { s->active = 0; continue; }
        }

        float newx = s->x + s->dx, newy = s->y + s->dy;
        if (newx <= 1.0f || newx >= FIELD_W - 2.0f) {
            if (s->bounces > 0) { s->dx = -s->dx; s->bounces--; }
            else { s->active = 0; continue; }
        }
        if (newy <= 1.0f || newy >= FIELD_H - 1.0f) {
            if (s->bounces > 0) { s->dy = -s->dy; s->bounces--; }
            else { s->active = 0; continue; }
        }
        s->x += s->dx;  s->y += s->dy;

        for (int p = 0; p < 2; p++) {
            if (s->owner == p) continue;
            float ddx = s->x - gs->p[p].x, ddy = s->y - gs->p[p].y;
            if (ddx*ddx + ddy*ddy < 2.0f) {
                s->active = 0;
                gs->p[s->owner].score++;
                gs->p[p].flash = 15;
                gs->p[p].x = (p == 0) ? 8.0f : FIELD_W - 9.0f;
                gs->p[p].y = FIELD_H / 2.0f + (rand() % 5 - 2);
                gs->p[p].dir = (p == 0) ? 0 : 4;
                if (gs->p[s->owner].score >= SCORE_MAX) gs->game_over = 1;
                break;
            }
        }
    }

    /* Plane mode: auto-drift + wrap */
    if (gs->game_variant & GV_PLANE) {
        for (int p = 0; p < 2; p++) {
            float nx = gs->p[p].x + DIR_DX[gs->p[p].dir] * gs->speed * 0.5f;
            float ny = gs->p[p].y + DIR_DY[gs->p[p].dir] * gs->speed * 0.5f;
            if (nx < 1) nx = FIELD_W - 3;
            if (nx > FIELD_W-2) nx = 2;
            if (ny < 1) ny = FIELD_H - 2;
            if (ny > FIELD_H-1) ny = 2;
            gs->p[p].x = nx; gs->p[p].y = ny;
        }
    }
}

/* -----------------------------------------------------------------------
 * Drawing
 * --------------------------------------------------------------------- */
/* Sprite dimensions after SPRITE_VSCALE and NUSIZ_2X are applied:
 *   16 pixels wide (NUSIZ_2X) × 16 pixels tall (8 rows × 2x vertical)
 * Centre by subtracting half of each: 8 horizontal, 8 vertical.         */
#define SPR_HALF_W  8
#define SPR_HALF_H  8

static void draw_game(GameState *gs, TIA *tia)
{
    /* 1. Background */
    tia_clear(tia);

    /* 2. Set TIA sprite registers for both players */
    const uint8_t (*sprites)[8] = (gs->game_variant & GV_PLANE) ? PLANE_GFX : TANK_GFX;

    for (int p = 0; p < 2; p++) {
        int flash_on = gs->p[p].flash & 1;
        uint8_t base_col = (p == 0) ? COL_YELLOW : COL_BLUE;
        uint8_t col = flash_on ? COL_RED : base_col;

        int tx = G2TX(gs->p[p].x) - SPR_HALF_W;
        int ty = G2TY(gs->p[p].y) - SPR_HALF_H;

        if (p == 0) {
            memcpy(tia->GRP0, sprites[gs->p[p].dir], 8);
            tia->RESP0  = tx;
            tia->POSP0  = ty;
            tia->COLUP0 = col;
            tia->REFP0  = 0;
            tia->NUSIZ0 = NUSIZ_2X;
        } else {
            memcpy(tia->GRP1, sprites[gs->p[p].dir], 8);
            tia->RESP1  = tx;
            tia->POSP1  = ty;
            tia->COLUP1 = col;
            tia->REFP1  = 0;
            tia->NUSIZ1 = NUSIZ_2X;
        }
    }

    /* 3. Missiles (first active shot per player) */
    tia->ENAM0 = 0;
    tia->ENAM1 = 0;
    for (int i = 0; i < MAX_SHOTS; i++) {
        Shot *s = &gs->shots[i];
        if (!s->active) continue;
        if (s->owner == 0 && !(tia->ENAM0 & 0x02)) {
            tia->ENAM0 = 0x02;
            tia->RESM0 = G2TX(s->x);
            tia->POSM0 = G2TY(s->y);
        }
        if (s->owner == 1 && !(tia->ENAM1 & 0x02)) {
            tia->ENAM1 = 0x02;
            tia->RESM1 = G2TX(s->x);
            tia->POSM1 = G2TY(s->y);
        }
    }

    /* 4. Composite sprites onto cleared fb */
    tia_composite(tia);

    /* 5. Border and walls drawn AFTER composite so they appear over sprites */
    tia_fill_rect(tia, 0, 0, TIA_W-1, 1, COL_WHITE);
    tia_fill_rect(tia, 0, TIA_H-2, TIA_W-1, TIA_H-1, COL_WHITE);
    tia_fill_rect(tia, 0, 0, 1, TIA_H-1, COL_WHITE);
    tia_fill_rect(tia, TIA_W-2, 0, TIA_W-1, TIA_H-1, COL_WHITE);

    for (int w = 0; w < gs->n_walls; w++) {
        Wall *wl = &gs->walls[w];
        int tx1 = G2TX(wl->x1), ty1 = G2TY(wl->y1);
        int tx2 = G2TX(wl->x2), ty2 = G2TY(wl->y2);
        if (tx1 == tx2)
            tia_fill_rect(tia, tx1-1, ty1, tx1+1, ty2, COL_WHITE);
        else
            tia_fill_rect(tia, tx1, ty1-1, tx2, ty1+1, COL_WHITE);
    }

    /* 6. Flush to terminal */
    tia_flush(tia);

    /* 7. HUD */
    tia_hud_clear();
    tia_hud(0,  "P1:%2d", gs->p[0].score);
    tia_hud(7,  "%-34s", VARIANTS[gs->variant_idx].name);
    tia_hud(72, "P2:%2d", gs->p[1].score);

    if (gs->game_over) {
        int winner = (gs->p[0].score >= SCORE_MAX) ? 1 : 2;
        tia_hud(30, "** PLAYER %d WINS **  R=replay", winner);
    } else if (gs->paused) {
        tia_hud(36, "[ PAUSED ]");
    }
}
