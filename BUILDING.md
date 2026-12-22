# Building Potion1

Pre-built binaries are already included (`loader/bin/term`, `loader/bin/waitkey`,
`payload/bin/pay-linux-arm.so`, and the assembled `amiga/Potion1 Softmod.hdf`).
You only need the toolchains below if you want to rebuild from source.

## Toolchains (Debian/Ubuntu)

```sh
sudo apt-get install gcc-arm-linux-gnueabihf      # payload (armhf)
sudo apt-get install binutils-m68k-linux-gnu      # loader (68k: as, objcopy)
sudo apt-get install python3                       # hunkpack + xdftool
pip install amitools --break-system-packages       # xdftool (HDF)
```

## 1. Payload — `pay-linux-arm.so` (native ARM, armhf)

```sh
cd payload
./build_payload.sh
# == arm-linux-gnueabihf-gcc -shared -fPIC -O2 -marm -mfloat-abi=hard \
#      -mfpu=vfpv3-d16 -Wl,-z,noexecstack -Wl,--build-id=none \
#      -o bin/pay-linux-arm.so pay_term.c
```

Result: ELF 32-bit ARM EABI5, **hard-float**, interpreter
`/lib/ld-linux-armhf.so.3`, `NEEDED libc.so.6`, requires **≤ GLIBC_2.34**.
Verify the export: `arm-linux-gnueabihf-readelf -sW bin/pay-linux-arm.so | grep uni_init`.

The base name must be `pay` (file `pay-linux-arm.so`) — that is what
`uaenative` looks up. `uni_resolve` is a global pointer patched by `uaenative`
at load time.

## 2. Loader — `term` (Amiga 68k HUNK)

```sh
cd loader
./build_loader.sh
# == m68k-linux-gnu-as -m68020 term.s -o term.o
#    m68k-linux-gnu-objcopy -O binary -j .text term.o term.bin
#    python3 hunkpack.py term.bin bin/term
```

`term.s` is **PC-relative only**, so the output needs no relocations and is
packed as a single-CODE-hunk AmigaOS executable by `hunkpack.py`
(`HUNK_HEADER 0x3F3 / HUNK_CODE 0x3E9 / HUNK_END 0x3F2`).

Gotchas (see `docs/05_Amiga_loader_term_s.txt`): the banner is loaded with
`move.l` (it exceeds the `moveq` −128..127 range), and the RAW: window title
must not contain `/` (console.device treats it as a field separator).

`waitkey` is a tiny hand-assembled 68k helper (binary only, `loader/bin/waitkey`).

## 3. HDF disk image

The shipped `amiga/Potion1 Softmod.hdf` (FFS volume `PotionBoot`) already
contains `term`, `waitkey`, `pay-linux-arm.so` and `S/Startup-Sequence`. To
rebuild it, see the xdftool recipe in `amiga/README.md`.

## Running on the console

Copy the HDF + `Potion1 Softmod.cfg` into your carousel the same way other
`.hdf` titles are added, launch it, and follow the on-screen Startup-Sequence
(first run: open GUI with **F9**, set Plugins path to `/tmp`). To make the
payload permanent and skip that step, run `pendrive/softmod.sh` from the root
shell — **read `pendrive/README.md` first (NAND write)**.
