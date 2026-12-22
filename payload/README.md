# payload/ - native uaenative plugin ("pay")

`pay_term.c` builds to `pay-linux-arm.so`, the native ARM Linux shared object
that Amiberry loads through `uaenative.library`. It exports `uni_init` plus
`t_open/t_write/t_read/t_close`, which run an interactive **root** `/bin/sh`
under a PTY (forked in a child that escapes the chroot; the PTY master is
handed back to Amiberry via SCM_RIGHTS, so Amiberry's own root is untouched).

- `pay_term.c`         - source
- `build_payload.sh`   - the exact compile command
- `bin/pay-linux-arm.so` - the built payload (also embedded in the HDF)

See `docs/04_Payload_source_pay_term_c.txt` for details.
