# pendrive/ - Linux-side helper (runs on THE A1200 as root)

`softmod.sh` makes the payload **permanent**: it installs
`pay-linux-arm.so` into `/usr/lib/amiberry/` (a directory the plugin loader
searches by default), so after a reboot `term` finds the plugin without the
one-time F9 "Plugins path = /tmp" step.

How it works: free-space check first (no remount), then `mount -o remount,rw /`
-> `cp` + `sync` -> `mount -o remount,ro /`. The rw window is kept minimal.
The operation is reversible (de-install command is printed at the end).

### !!! WARNING - writes to the console's internal NAND flash !!!
This modifies the read-only root filesystem on the device's NAND. It is
per-console, done at your own risk, and can in principle brick the device if
interrupted (do not cut power during the rw window). You do not have to run it:
without it, use the F9 first-run flow each boot instead. Comments in the script
are in Polish; see docs 01/02 for the full context.
