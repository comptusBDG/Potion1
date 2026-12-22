| THE A1200 terminal (68k front-end). RAW: window (Topaz) <-> native /bin/sh (PTY).
| PC-relative only (hunk, no relocations). Function handles in registers.
| a5=DOSBase a4=uaenative d6=window d4=t_write d5=t_read d7=temp
| DOS LVO: Open-30 Close-36 Read-42 Write-48 WaitForChar-204 OpenLibrary-552
.text
.globl _start
_start:
    move.l 0x4,%a6
    lea dosname(%pc),%a1
    moveq #0,%d0
    jsr -552(%a6)            | OpenLibrary("dos.library")
    movea.l %d0,%a5          | a5 = DOSBase
    bsr docopy               | copy PROGDIR:pay-linux-arm.so -> TMP:

    movea.l %a5,%a6          | Open RAW: window
    lea rawname(%pc),%a0
    move.l %a0,%d1
    move.l #1006,%d2         | MODE_NEWFILE
    jsr -30(%a6)
    move.l %d0,%d6           | d6 = window
    beq exit0

    move.l 0x4,%a6           | OpenLibrary("uaenative.library")
    lea uaename(%pc),%a1
    moveq #0,%d0
    jsr -552(%a6)
    movea.l %d0,%a4          | a4 = uaenative
    move.l %a4,%d0
    beq closewin

    movea.l %a4,%a6          | open_library("pay")
    lea payname(%pc),%a1
    moveq #0,%d0
    jsr -30(%a6)
    movea.l %d0,%a2          | a2 = libhandle
    tst.l %d0
    bpl nolib                | success handle is 0x8xxxxxxx (negative); >=0 = error

    movea.l %a4,%a6          | get_function t_open
    movea.l %a2,%a0
    lea fn_open(%pc),%a1
    jsr -42(%a6)
    movea.l %d0,%a3          | a3 = h_open
    movea.l %a4,%a6          | get_function t_write
    movea.l %a2,%a0
    lea fn_write(%pc),%a1
    jsr -42(%a6)
    move.l %d0,%d4           | d4 = t_write
    movea.l %a4,%a6          | get_function t_read
    movea.l %a2,%a0
    lea fn_read(%pc),%a1
    jsr -42(%a6)
    move.l %d0,%d5           | d5 = t_read

    lea banner(%pc),%a0      | banner (printed at top of terminal)
    move.l #bannerlen,%d3
    bsr writeout

    movea.l %a4,%a6          | call t_open (A0 = h_open)
    movea.l %a3,%a0
    jsr -48(%a6)
    tst.l %d0
    beq loop
    lea m_err(%pc),%a0
    moveq #m_errlen,%d3
    bsr writeout
    bra term
loop:
    movea.l %a5,%a6          | WaitForChar(window, 10000us)
    move.l %d6,%d1
    move.l #10000,%d2
    jsr -204(%a6)
    tst.l %d0
    beq rd
    movea.l %a5,%a6          | Read(window, kbuf, 1)
    move.l %d6,%d1
    lea kbuf(%pc),%a0
    move.l %a0,%d2
    moveq #1,%d3
    jsr -42(%a6)
    tst.l %d0
    ble rd
    movea.l %a4,%a6          | t_write(A1=kbuf, D1=1)
    movea.l %d4,%a0
    lea kbuf(%pc),%a1
    moveq #1,%d1
    jsr -48(%a6)
rd:
    movea.l %a4,%a6          | t_read(A1=obuf, D1=256) -> D0
    movea.l %d5,%a0
    lea obuf(%pc),%a1
    move.l #256,%d1
    jsr -48(%a6)
    move.l %d0,%d7
    bmi shellend
    tst.l %d7
    beq loop
    movea.l %a5,%a6          | Write(window, obuf, d7)
    move.l %d6,%d1
    lea obuf(%pc),%a0
    move.l %a0,%d2
    move.l %d7,%d3
    jsr -48(%a6)
    bra loop
shellend:
    lea m_bye(%pc),%a0
    moveq #m_byelen,%d3
    bsr writeout
term:
    movea.l %a4,%a6          | get_function t_close + call
    movea.l %a2,%a0
    lea fn_close(%pc),%a1
    jsr -42(%a6)
    movea.l %d0,%a0
    movea.l %a4,%a6
    jsr -48(%a6)
closewin:
    movea.l %a5,%a6          | Close(window)
    move.l %d6,%d1
    jsr -36(%a6)
exit0:
    moveq #0,%d0
    rts
nolib:
    lea m_nolib(%pc),%a0
    moveq #m_noliblen,%d3
    bsr writeout
    bra closewin

writeout:                    | a0=buf, d3=len -> window d6
    movem.l %d1-%d3/%a0-%a1/%a6,-(%a7)
    movea.l %a5,%a6
    move.l %d6,%d1
    move.l %a0,%d2
    jsr -48(%a6)
    movem.l (%a7)+,%d1-%d3/%a0-%a1/%a6
    rts

docopy:                      | copy PROGDIR:pay-linux-arm.so -> TMP:pay-linux-arm.so
    movem.l %d1-%d5/%a0-%a1/%a6,-(%a7)
    movea.l %a5,%a6
    lea srcname(%pc),%a0
    move.l %a0,%d1
    move.l #1005,%d2         | MODE_OLDFILE
    jsr -30(%a6)
    move.l %d0,%d4           | d4 = src fh
    beq cp_done
    movea.l %a5,%a6
    lea dstname(%pc),%a0
    move.l %a0,%d1
    move.l #1006,%d2         | MODE_NEWFILE
    jsr -30(%a6)
    move.l %d0,%d5           | d5 = dst fh
    beq cp_closesrc
cp_loop:
    movea.l %a5,%a6          | Read(src, obuf, 256)
    move.l %d4,%d1
    lea obuf(%pc),%a0
    move.l %a0,%d2
    move.l #256,%d3
    jsr -42(%a6)
    move.l %d0,%d3
    ble cp_closeboth
    movea.l %a5,%a6          | Write(dst, obuf, d3)
    move.l %d5,%d1
    lea obuf(%pc),%a0
    move.l %a0,%d2
    jsr -48(%a6)
    bra cp_loop
cp_closeboth:
    movea.l %a5,%a6
    move.l %d5,%d1
    jsr -36(%a6)             | Close(dst)
cp_closesrc:
    movea.l %a5,%a6
    move.l %d4,%d1
    jsr -36(%a6)             | Close(src)
cp_done:
    movem.l (%a7)+,%d1-%d5/%a0-%a1/%a6
    rts

dosname:  .asciz "dos.library"
uaename:  .asciz "uaenative.library"
payname:  .asciz "pay"
fn_open:  .asciz "t_open"
fn_write: .asciz "t_write"
fn_read:  .asciz "t_read"
fn_close: .asciz "t_close"
srcname:  .asciz "PROGDIR:pay-linux-arm.so"
dstname:  .asciz "TMP:pay-linux-arm.so"
rawname:  .asciz "RAW:0/0/640/256/Potion1 - The A1200 Linux"
banner:   .ascii "*** Potion1 - THE A1200 host Linux (root) ***\n"
          .ascii "Optional - make it permanent (skip the F9 step each boot):\n"
          .ascii "  sh /tmp/mnt/usb0/Potion1/softmod.sh\n"
          .ascii "Type 'exit' to leave.   Support: buycoffee.to/comptus\n"
bannerlen = . - banner
m_nolib:  .ascii "Plugin 'pay' not found - set Amiberry Plugins path to /tmp.\n"
m_noliblen = . - m_nolib
m_err:    .ascii "t_open failed.\n"
m_errlen = . - m_err
m_bye:    .ascii "\n*** shell closed ***\n"
m_byelen = . - m_bye
.align 2
kbuf:     .space 4
obuf:     .space 264
