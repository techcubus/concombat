# concombat

Terminal port of Atari's Combat (1977) for the Atari 2600, converted from a 6502 assembly disassembly. Renders via a custom TIA emulator that outputs Unicode braille characters to a raw terminal, giving a 160×96 pixel effective resolution over an 80×24 character field.

## Build

```bash
gcc -o combat combat.c tia.c -lm
./combat
```

No dependencies beyond libc and libm. Requires a terminal with 24-bit ANSI colour support and Unicode braille block (U+2800–U+28FF).

## Controls

| Player 1 | Player 2 | Action |
|----------|----------|--------|
| W | ↑ | Move forward |
| S | ↓ | Move reverse |
| A | ← | Turn left |
| D | → | Turn right |
| Space | Enter | Fire |

| Key | Action |
|-----|--------|
| G | Cycle game variant |
| R | Reset |
| P | Pause / resume |
| Q | Quit |

## Game variants

15 variants mapped from the original 27, selectable with G:

- **Tank** — open field, maze, and channel layouts; with ricochet and/or 2-shot options
- **Biplane** — faster movement, screen-wrap instead of wall collision
- **Jet Fighter** — higher speed biplane variant

First to 15 hits wins.

## How it works

The renderer models real Atari 2600 TIA chip registers (`GRP0/1`, `RESP/POSP`, `NUSIZ`, `ENAM`, `CTRLPF`, `PF0-2`, `COLUP0/1/BK`). Each frame the game sets these registers and calls `tia_composite()`, which runs a per-pixel priority pass (background → playfield → missiles → sprites) into a 160×96 framebuffer. The framebuffer is then encoded as braille characters with 24-bit ANSI foreground/background colour and written to the terminal in a single `write()` call.

The Atari NTSC colour palette (128 entries) is computed at startup via the YIQ colour model.

Sprite bitmaps are extracted directly from ROM data at `$f64f` (tanks) and `$f68f` (biplanes). They are rendered at 2× horizontal (NUSIZ_2X = 16px wide) and 2× vertical scale to produce 16×16 pixel sprites legible at braille resolution.

## Known issues

- **Sprite shapes are rough.** The 8×8 ROM bitmaps were designed for NTSC TV display. At braille resolution (8×4 braille cells after 2× scaling) there is limited detail. The direction-to-bitmap mapping and top/bottom orientation of the ROM data has not been fully verified against original hardware.
- **2-shot variants only show one bullet per player.** The compositor maps one TIA missile register per player; the second active shot is dropped visually (it still exists in game logic and can hit).
- **NTSC palette is approximate.** The YIQ phase offset is tuned by eye. Yellows and blues in particular may not match original hardware colours.
- **Jet fighter sprites not implemented.** The jet GFX data at `$f6cf` in ROM is not yet extracted; jet variants fall back to the biplane bitmaps.
- **No audio.** The original TIA audio registers (AUDC/AUDF/AUDV) are not emulated.

## Possible enhancements

- **Verify and fix sprite bitmaps.** Cross-reference rendered output against Combat screenshots or emulator output to confirm bitmap orientation and direction mapping; redesign bitmaps optimised for braille resolution if needed.
- **Half-block fallback.** Add a `▄`/`▀` rendering path (1×2 pixels per cell) for terminals without braille font support. Half-blocks are in Unicode 1.0 and supported everywhere.
- **Dynamic terminal sizing.** Scale the 160×96 logical field to the actual terminal size via `TIOCGWINSZ` + `SIGWINCH`, with a minimum of 80×25 and aspect-ratio clamping. At minimum size the field is wide and squat relative to original hardware — letterboxing or field rescaling would be needed.
- **Fix second missile.** Track a second missile register pair (extended non-TIA fields) to render both shots in 2-shot variants.
- **Jet fighter sprites.** Extract and add `JET_GFX[8][8]` from ROM at `$f6cf`.
- **Tune NTSC palette.** Compare against a reference palette (e.g. Stella or Altirra) and adjust the YIQ phase and saturation constants.
- **Invisible tank variant.** `GV_INVIS` flag is defined but not implemented in the renderer.
