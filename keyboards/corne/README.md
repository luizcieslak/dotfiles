# Corne Choc Pro BT (Keebart, ZMK)

ZMK config for the [Keebart Corne Choc Pro BT](https://keebart.com/products/corne-wireless) (46 keys), using the board definitions from [Keebart/zmk-config](https://github.com/Keebart/zmk-config) (pinned in `config/west.yml`), ported from the Vial layout in [`crkbdv4.vil`](../../crkbdv4.vil).
GitHub Actions ([`corne-zmk.yml`](../../.github/workflows/corne-zmk.yml)) builds the firmware on every change under `keyboards/corne/`.

## Layers

```
Base (macOS by default)
Tab   Q  W  E  R  T  [      ]        Y  U  I  O  P  Bspc
Shft  A  S  D  F  G  Esc    F12/F5   H  J  K  L  ;  '
Ctrl  Z  X  C  V  B                  N  M  ,  .  /  Shft
       GUI/Alt  Num  Space           Shft/Ent  Sym  RAlt

Num
Tab   1  2  3  4  5  [      ]        6  7  8  9  0  Bspc
Shft  1  2  3  4  5  .      .        ←  ↓  ↑  →  -  =
Ctrl  F1 F2 F3 F4 F5                 F6 F7 F8 F9 F10 NUBS
            Alt  ---  Space          Del  F11  F12

Sym
Tab   !  @  #  $  %  .      .        ^  &  *  (  )  Bspc
Shft  1  2  3  4  5  .      .        6  7  8  9  0  `
Ctrl  A-z .  .  .  .                 ←  ↓  ↑  →  \  PrtSc
            ~   '   ---              ?   ---  "

Adjust (hold Num + Sym)
Boot  BT0 BT1 BT2 BT3 BT4  .   .    .      .   .    .    .   Boot
Reset BTprv BTnxt . . BTclr .  .    Linux  .   .    .    .   Reset
.     .   .   .   .   USB/BLE       Studio RGB Brt- Brt+ Fx  .
```

`F12/F5`: tap for F12, double-tap for F5. `Esc` is grave-escape (Shift+Esc types `~`). `Studio` unlocks ZMK Studio. Encoders (if fitted) do volume, page up/down, and previous/next track.

## macOS vs Linux

The board starts in **macOS mode**. Adjust → `Linux` toggles Linux mode (it resets to macOS after a power cycle or deep sleep).

| You press | macOS mode sends | Linux mode sends |
|---|---|---|
| Ctrl + C / V / T / W / L / F … | Cmd + … | Ctrl + … |
| Ctrl + Tab (Shift for previous) | Ctrl + Tab | Ctrl + Tab |
| GUI/Alt thumb (hold) + Tab | Cmd + Tab (app switcher) | Super + Tab |
| Ctrl + ← / → | Option + ← / → (jump word) | Ctrl + ← / → |
| Ctrl + Bspc / Del | Option + Bspc / Del (delete word) | Ctrl + Bspc / Del |

How it works: in macOS mode the Ctrl key sends **right** Cmd (`RGUI`). The mod-morphs in [`corne.keymap`](config/corne_choc_pro.keymap) only react to `RGUI`, so Cmd from the GUI/Alt thumb (left Cmd) is left alone.

Keep macOS's own *Modifier Keys* setting at its defaults for this keyboard, or the two remaps stack.

## Differences from the Vial layout

- RGB moved from the encoders to keys on Adjust, and underglow starts off to save battery.
- Bluetooth profiles, bootloader, reset, and Studio unlock were added on Adjust.

## Flashing

Download the `firmware` artifact from the latest workflow run. Double-press the reset button under each half with a SIM tool (or hold Num+Sym and press `Boot` on that half). Then copy the matching `.uf2` onto the `KEEBART` drive.
Keymap-only changes need just the left half. If a ZMK Studio edit is overriding the flashed keymap, use *Restore Stock Settings* in Studio. The `settings_reset` firmware wipes everything, including Bluetooth pairings.
