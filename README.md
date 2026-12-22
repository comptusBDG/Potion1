# Potion1 — native Linux softmod for THE A1200

Potion1 is a softmod for the Retro Games Ltd **THE A1200** console that lets it
run **native ARM Linux code** — not just the built-in Amiga emulator. It does
this entirely from software, using the console's own Amiberry: a small 68k
loader opens a console window and, through `uaenative.library`, loads a native
`.so` payload that hands you an interactive **root shell** on the underlying
Linux system.

**See it in action:** https://www.youtube.com/shorts/GuSP7ZP-mIE - Potion1 running native code on real hardware.

> THE A1200 is an Allwinner H6 board (4× Cortex‑A53, Mali‑T720, 512 MB RAM)
> running Linux 3.10.65 (aarch64 kernel, armhf userland) with Amiberry‑Lite as
> the front-end. Potion1 turns that into a general-purpose native Linux target.

## How it works (short)

1. Amiberry boots the `Potion1 Softmod.hdf` disk image with `native_code=true`
   and `allow_host_run=true` (see `amiga/Potion1 Softmod.cfg`).
2. The boot script runs **`term`** (the 68k loader): it copies the payload to
   `TMP:` (→ `/tmp`), opens a RAW: window, loads the payload via
   `uaenative.library`, and bridges the window to a native `/bin/sh`.
3. The payload **`pay-linux-arm.so`** forks a child that escapes the emulator
   chroot and `execve`s `/bin/sh` as root; the PTY master is passed back to
   Amiberry via `SCM_RIGHTS`, so Amiberry's own process is left intact.
4. Optionally, **`pendrive/softmod.sh`** installs the payload into
   `/usr/lib/amiberry/` so the loader finds it automatically after a reboot
   (no per-boot GUI step). This writes to the console's NAND — see the warning
   in `pendrive/README.md`.

## Repository layout

```
loader/    68k loader "term": term.s + build (as/objcopy/hunkpack) + binaries
payload/   native uaenative payload: pay_term.c + build command + binary
amiga/     Amiberry config overlay + bootable HDF image + Startup-Sequence
pendrive/  softmod.sh — make the payload permanent (NAND write; optional)
docs/      project documentation, English:
           01 hardware + softmod chain, 02 firmware/Linux/mounts,
           03 payload, 04 loader, 05 config (03-05 describe the files in
           payload/, loader/, amiga/ - the code/config itself is NOT duplicated
           in the docs)
```

## Build

See `BUILDING.md`. In short: `payload/build_payload.sh`
(`gcc-arm-linux-gnueabihf`) and `loader/build_loader.sh`
(`binutils-m68k-linux-gnu` + `python3`). Pre-built binaries are included under
`loader/bin/` and `payload/bin/`, and inside the HDF.

## Safety

This project pokes at a retail console. The optional `softmod.sh` step writes
to the device's internal **NAND flash** (reversible, but at your own risk — do
not cut power mid-write). Everything else runs from a USB stick / in RAM and
leaves the stock firmware untouched. No warranty; use at your own risk.

## What is NOT here

Running demanding native apps (e.g. a GL port of Quake) is possible on this
hardware, but **no game engine, GPU driver, or game data is included in this
repository** — those come from third parties with their own licenses (ARM Mali
blob, Team Pandory builds, id Software shareware) and are distributed
separately, outside GitHub.

## Credits & license

Potion1's own code is **GPL‑2.0‑or‑later** (see `LICENSE`). Reverse-engineering
and third-party acknowledgements are in `CREDITS.md`.
