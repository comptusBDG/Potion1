# amiga/ - Amiberry disk image and config

- `Potion1 Softmod.cfg` - Amiberry config overlay. Key settings:
  `native_code=true`, `amiberry.allow_host_run=true`, GUI on **F9**
  (the built-in A1200 keyboard has F1-F10 only), and the host mount
  `TMP: -> /tmp` the loader uses. See `docs/06_...txt`.
- `Potion1 Softmod.hdf` - bootable 4 MB FFS image (volume "PotionBoot").
  Contents:
      pay-linux-arm.so      the payload (loaded from TMP: at runtime)
      term                  the 68k loader
      waitkey               ENTER-wait helper
      S/Startup-Sequence    boot script (see amiga/S/Startup-Sequence)
- `S/Startup-Sequence` - a copy of the boot script for reference. On first run
  (before the payload is made permanent with pendrive/softmod.sh) it tells the
  user to open the GUI with F9 and set the Plugins path to /tmp, then runs term.

## Rebuilding the HDF (amitools / xdftool)
    pip install amitools --break-system-packages
    xdftool "Potion1 Softmod.hdf" format PotionBoot ffs
    xdftool "Potion1 Softmod.hdf" makedir S
    xdftool "Potion1 Softmod.hdf" write ../loader/bin/term term
    xdftool "Potion1 Softmod.hdf" write ../loader/bin/waitkey waitkey
    xdftool "Potion1 Softmod.hdf" write ../payload/bin/pay-linux-arm.so pay-linux-arm.so
    xdftool "Potion1 Softmod.hdf" write S/Startup-Sequence S/Startup-Sequence
(The shipped HDF already contains all of the above.)
