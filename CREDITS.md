# Credits, acknowledgements and third-party notes

## This project

Potion1 — the 68k loader (`term.s`), the native payload (`pay_term.c`), the
Amiberry config, the HDF image and the helper scripts — is original work,
licensed **GPL‑2.0‑or‑later** (see `LICENSE`).

Support the author: buycoffee.to/comptus

## Reverse-engineering basis

The loader/payload design was derived by reading the GPL source of **Amiberry**
(GPL‑3.0): `uaenative.cpp`, `uaelib.cpp`, `filesys.cpp`, `autoconf.*`,
`osdep/amiberry.cpp`, and by on-hardware verification on THE A1200
(firmware 1.0.0 "boson"). Amiberry and the Amiga emulation core (WinUAE
lineage) are the work of their respective authors.

## Hardware

**THE A1200** and **THE A500 mini** are products of **Retro Games Ltd**. The
SoC is an **Allwinner H6** with an **ARM Mali‑T720** GPU. "Amiga" is a trademark
of its respective owner. This project is unofficial and unaffiliated.

## Deliberately NOT included (and why)

To keep this repository cleanly redistributable, no third-party binaries or
game data are bundled here. In particular:

- **ARM Mali userspace driver** (`libmali-*.so`) — proprietary, not
  redistributable. Comes from the device / vendor BSP.
- **DarkPlaces** Quake engine — GPL‑2.0, but any usable build for this device
  is a **Team Pandory** build whose corresponding source we do not ship;
  redistributing their binary would carry a GPL source-offer obligation.
  DarkPlaces is by LordHavoc and contributors.
- **Team Pandory** "Pandory 500" distribution (`pandory500v3.1-20240419`,
  `pandory.sqxz`) — their packaging of the native runtime for THE A500 mini.
  Any native-app runtime (SDL2, glibc, etc.) used downstream comes from there
  or from the console itself; it is not vendored here. See teampandory.com.
- **Quake shareware data** (`pak0.pak`) — © id Software. Distribution is
  governed by the Quake shareware license; obtain it yourself.

Anything built on top of Potion1 that uses the above (for example a native
Quake port) is distributed **separately, outside this GitHub repository**, with
its own licensing handled there.

## Contributions

Issues and pull requests are welcome. Please keep third-party binaries and game
data out of the repository (`.gitignore` already blocks the common cases).
