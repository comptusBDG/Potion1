#!/usr/bin/env python3
# hunkpack.py - wrap a raw .text blob (objcopy -O binary) into an AmigaOS
# HUNK executable with ONE non-relocatable CODE hunk. The loader must be
# PC-relative only (no relocations), which term.s satisfies.
import sys, struct

def main():
    if len(sys.argv) != 3:
        sys.exit("usage: hunkpack.py <input.bin> <output>")
    data = open(sys.argv[1], "rb").read()
    if len(data) % 4:
        data += b"\x00" * (4 - len(data) % 4)
    n = len(data) // 4
    out = bytearray()
    def u32(x): out.extend(struct.pack(">I", x))
    u32(0x3F3)   # HUNK_HEADER
    u32(0)       # no resident library names
    u32(1)       # table_size = 1 hunk
    u32(0)       # first hunk index
    u32(0)       # last  hunk index
    u32(n)       # hunk 0 size, in longwords
    u32(0x3E9)   # HUNK_CODE
    u32(n)       # code size, in longwords
    out.extend(data)
    u32(0x3F2)   # HUNK_END
    open(sys.argv[2], "wb").write(out)
    print("wrote", sys.argv[2], len(out), "bytes (", n, "longwords of code )")

main()
