# loader/ - Amiga 68k front-end ("term")

`term.s` is the m68k source. It opens a RAW: console window and bridges the
Amiga keyboard/output to the native `/bin/sh` provided by the payload (through
`uaenative.library`), self-copying `PROGDIR:pay-linux-arm.so` to `TMP:` first.

- `term.s`          - source (PC-relative only, assembles to a relocation-free hunk)
- `hunkpack.py`     - wraps the raw `.text` into an AmigaOS HUNK executable
- `build_loader.sh` - as -> objcopy -> hunkpack
- `bin/term`        - the built loader (the exact binary shipped inside the HDF)
- `bin/waitkey`     - tiny hand-assembled 68k helper that waits for ENTER
                      (used by the HDF Startup-Sequence; binary only)

See `docs/05_Amiga_loader_term_s.txt` for the full commentary and gotchas.
