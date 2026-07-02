# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build & Run

```bash
gcc -o combat combat.c tia.c -lm
./combat
```

Requires only libm (no ncurses). The compiled binary `combat` is in the repo (not gitignored).

## Architecture

Port of Atari Combat (1977) from the 6502 assembly disassembly in `reference/Combat (1977) (Atari).asm`. Three source files:

- `combat.c` — all game logic
- `tia.c` — TIA emulation + terminal renderer
- `tia.h` — TIA register struct and public API

**Game loop** (`main`): `tia_getkey()` → `handle_input` → `update_game` → `draw_game` → `usleep(33333)` at ~30 fps.

**Core structs** in `GameState`:
- `Player` — position (float x/y in game units 0..78 × 0..22), direction (0–7), score, shoot cooldown, hit flash timer
- `Shot` — position, velocity (float dx/dy), owner, ricochet bounce count, age
- `Wall` — axis-aligned segment (x1,y1)→(x2,y2) in game units

**Coordinate spaces**: game logic uses floating-point game units. `G2TX`/`G2TY` macros (`x * TIA_W/FIELD_W`) convert to TIA pixel space (160×96) when setting registers.

## TIA emulation (`tia.h` / `tia.c`)

**Framebuffer**: 160×96 pixel array (`TIA.fb`), rendered to terminal as 80×24 Unicode braille characters (U+2800–U+28FF, 2×4 pixels per cell) with 24-bit ANSI colour. HUD occupies terminal row 0; game field occupies rows 1–24.

**Registers modelled** (real TIA names): `COLUBK`, `COLUPF`, `COLUP0/1`, `PF0/1/2`, `CTRLPF`, `GRP0/1[8]`, `REFP0/1`, `NUSIZ0/1`, `RESP0/1`, `ENAM0/1`, `RESM0/1`. Non-standard extensions: `POSP0/1`, `POSM0/1` (explicit Y position — real TIA uses CPU timing).

**Compositor** (`tia_composite`): per-pixel pass over fb, priority order BG → PF registers → missiles → player sprites. `CTRLPF_PRI` gives PF priority over sprites. Sprite rows are stretched `SPRITE_VSCALE=2` vertically so the 8-row GRP bitmaps occupy 16 TIA pixel rows (4 braille rows) for legible shapes.

**Braille encoding**: each 2×4 pixel block → one braille character. Background colour (`COLUBK`) is always chosen as the cell background when present; the most common non-background colour becomes the foreground. Braille dots mark pixels matching the foreground colour.

**`draw_game` layer order**:
1. `tia_clear()` — fill fb with `COLUBK`
2. Set TIA registers (sprite data, positions, colours, missiles)
3. `tia_composite()` — composite sprites onto fb
4. `tia_fill_rect()` — draw border and walls *on top* of sprites
5. `tia_flush()` — write braille output to terminal
6. `tia_hud()` — score and status on row 0

**NTSC palette**: 128 entries computed at `tia_init()` via YIQ colour model. Register value `v` (even, 0x00–0xFE) maps to `TIA_PAL_*[v>>1]`. Hue = `(v>>4)&0xF`, luma = `(v>>1)&7`.

**Terminal I/O**: `termios` raw mode set in `tia_init()`; escape sequences decoded in `tia_getkey()` for arrow keys (`TIA_KEY_UP/DOWN/LEFT/RIGHT`).

## Sprite bitmaps

`TANK_GFX[8][8]` and `PLANE_GFX[8][8]` in `combat.c` — 8 directions × 8 scanline rows from ROM at `$f64f` (tanks) and `$f68f` (biplanes), used as-is (top→bottom). Bit 7 of each byte is the leftmost pixel. Sprites render at `NUSIZ_2X` (16px wide) × 16px tall after vertical scaling.

## Variants

15 entries in `VARIANTS[]`, each specifying `GV_*` flags (plane, 2-shot, ricochet), wall layout index (0–3), movement speed, shot speed, max bounces. `G` key cycles; `R` resets.

## Collision

`point_in_wall`: integer AABB against all wall segments in game units. `shot_hits_wall`: probes x, y, and diagonal next-positions to determine wall normal for ricochet reflection. Shot-vs-player: radius² < 2.0 in game units.
