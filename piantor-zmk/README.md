# Piantor Pro BT (Keebart, ZMK)

ZMK config for the [Keebart Piantor Pro BT](https://keebart.com/products/piantor-wireless) (42 keys, 6 columns). It uses the board definitions from [Keebart/zmk-config](https://github.com/Keebart/zmk-config), pinned in `west.yml`.
The layout was transcribed from the one set up in ZMK Studio, and a macOS mode was added on top.
GitHub Actions ([`piantor-zmk.yml`](../.github/workflows/piantor-zmk.yml)) builds the firmware on every change under `piantor-zmk/`.

## Layers

```
QWERTY (macOS mode by default)
Tab   Q  W  E  R  T        Y  U  I  O  P  Bspc
Shft  A  S  D  F  G        H  J  K  L  ;  '
Ctrl  Z  X  C  V  B        N  M  ,  .  /  Shft
        GUI  Num  Space    Ret  Sym  AltGr

NUMBER
Esc   1  2  3  4  5        6  7  8  9  0  Bspc
Shft  .  .  .  .  .        ←  ↓  ↑  →  -  =
Ctrl  F1 F2 F3 F4 F5       F6 F7 F8 F9 /  \
        Alt  ---  Space    Del  ---  F12

SYMBOL
Tab   !   @   #   $   %    ^  &    *  (  )  Bspc
Shft  BT0 BT1 BT2 x   F12  .  .    [  ]  \  `
Ctrl  BT◀ BT▶ x   x   F12  .  RGB  {  }  \  `
        GUI  ---  Space    |    ---  AltGr

ADJUST (hold Num + Sym)
Boot  BT0 BT1 BT2 BT3 BT4      .      .   .    .    .  Boot
Reset BTprv BTnxt . . BTclr    Linux  .   .    .    .  Reset
.     .   .   .   .   USB/BLE  Studio RGB Brt- Brt+ Fx Hue+
```

`.` falls through to QWERTY (so Shift and Ctrl work on every layer), `x` does nothing. `Studio` unlocks ZMK Studio.

## Bluetooth profiles

Each profile remembers its own pairing, so pair each computer once on its own profile and then just switch:

1. SYMBOL + `BT0`, then pair the Mac.
2. SYMBOL + `BT1`, then pair Ubuntu.
3. From then on, SYMBOL + `BT0` / `BT1` (or `BT◀` / `BT▶` to rotate) switches computers.

`BTclr` (on ADJUST only) forgets the pairing of the *current* profile. That's why it's kept off the everyday layer. The light toggle (`RGB` on SYMBOL) is on the right hand, away from the Bluetooth keys.

This file is the backup of the layout edited in ZMK Studio. After changing something in Studio, mirror it here so *Restore Stock Settings* (or a full reset) brings back the same layout.

## macOS vs Linux

The board starts in **macOS mode**. ADJUST → `Linux` toggles Linux mode (it resets to macOS after a power cycle or deep sleep).

| You press | macOS mode sends | Linux mode sends |
|---|---|---|
| Ctrl + C / V / T / W / L / F … | Cmd + … | Ctrl + … |
| Ctrl + Tab (Shift for previous) | Ctrl + Tab | Ctrl + Tab |
| GUI + Tab | Cmd + Tab (app switcher) | Super + Tab |
| Ctrl + ← / → | Option + ← / → (jump word) | Ctrl + ← / → |
| Ctrl + Bspc / Del | Option + Bspc / Del (delete word) | Ctrl + Bspc / Del |
| Ctrl tapped once, then held + C / R / D … | Control + … (terminal interrupt, history search, exit) | — |

Terminals need a real Control, which plain Ctrl doesn't send in macOS mode. Tap Ctrl once, then hold it and press the key. A normal hold stays Cmd.

How it works: in macOS mode the Ctrl key sends **right** Cmd (`RGUI`). The mod-morphs in [`piantor_pro_bt.keymap`](piantor_pro_bt.keymap) only react to `RGUI`, so Cmd from the GUI thumb (left Cmd) is left alone.

Keep macOS's own *Modifier Keys* setting at its defaults for this keyboard, or the two remaps stack.

## Flashing

1. Download the `firmware` artifact from the latest workflow run.
2. Double-press the reset button under the half with a SIM tool (or hold Num+Sym and press `Boot` on that half).
3. Copy the matching `.uf2` onto the `KEEBART` drive.

Keymap-only changes need just the left half.

Changes saved in ZMK Studio override the flashed keymap. After flashing, use *Restore Stock Settings* (trash icon) in Studio to load this keymap. The `settings_reset` firmware wipes everything, including Bluetooth pairings.
