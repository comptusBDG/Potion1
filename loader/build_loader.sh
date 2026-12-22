#!/bin/sh
# Build the 68k loader "term" from term.s.
# Needs: binutils-m68k-linux-gnu  (apt-get install binutils-m68k-linux-gnu)
#        python3
set -e
m68k-linux-gnu-as -m68020 term.s -o term.o
m68k-linux-gnu-objcopy -O binary -j .text term.o term.bin
python3 hunkpack.py term.bin bin/term
rm -f term.o term.bin
echo "OK -> bin/term"
