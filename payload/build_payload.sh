#!/bin/sh
# Build the native uaenative payload pay-linux-arm.so from pay_term.c.
# Needs: gcc-arm-linux-gnueabihf  (apt-get install gcc-arm-linux-gnueabihf)
# Target: ELF 32-bit ARM EABI5, hard-float; NEEDED libc.so.6; requires <= GLIBC_2.34
set -e
arm-linux-gnueabihf-gcc -shared -fPIC -O2 -marm -mfloat-abi=hard \
  -mfpu=vfpv3-d16 -Wl,-z,noexecstack -Wl,--build-id=none \
  -o bin/pay-linux-arm.so pay_term.c
arm-linux-gnueabihf-readelf -sW bin/pay-linux-arm.so | grep uni_init || true
echo "OK -> bin/pay-linux-arm.so"
