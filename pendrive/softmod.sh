#!/bin/sh
# ================================================================
#  A1200 - jednorazowa instalacja payloadu do przeszukiwanego katalogu wtyczek
#  Cel: /usr/lib/amiberry/pay-linux-arm.so  (uni szuka tu DOMYSLNIE, bez F12)
#  Efekt: po reboocie 'term' znajdzie wtyczke bez wchodzenia w F12.
#
#  !!! URUCHOM z root-shella NA REALNYM SYSTEMIE (po wyjsciu z chroota) !!!
#      Sprawdzian: `ls /` pokazuje m.in. emulator, redquark, bin, sbin.
#      NIE uruchamiaj tego w minimalnym chroocie /emulator.
#
#  Kolejnosc bezpieczenstwa: najpierw check wolnego miejsca (BEZ remountu),
#  dopiero potem rw -> cp+sync -> ro. Okno rw minimalne; NIE odlaczaj zasilania.
#  Operacja odwracalna (deinstalacja na dole pliku).
# ================================================================

SRC=/tmp/pay-linux-arm.so                      # loader (term) kopiuje payload tutaj
[ -f "$SRC" ] || SRC=/tmp/mnt/usb0/Potion1/pay-linux-arm.so   # fallback: wprost z pendrive
DSTDIR=/usr/lib/amiberry
DST=$DSTDIR/pay-linux-arm.so
MARGIN_KB=64                                  # zapas ponad rozmiar pliku

echo "===== A1200: instalacja payloadu do $DSTDIR ====="
echo "[*] uid: $(id 2>/dev/null)"

# 0. kontekst: realny system, nie chroot
if [ -d /emulator ] && [ -d /redquark ]; then
  echo "[OK] kontekst: realny system (widac /emulator i /redquark)"
else
  echo "[BLAD] to nie wyglada na realny system (brak /emulator lub /redquark)."
  echo "       Jestes pewnie w chroocie - wyjdz z chroota i uruchom ponownie. Przerywam."
  exit 1
fi

# 1. zrodlo
if [ ! -f "$SRC" ]; then
  echo "[BLAD] brak zrodla: $SRC . Przerywam."
  exit 1
fi
SB=$(wc -c < "$SRC" 2>/dev/null)
echo "[*] zrodlo: $SRC ($SB B)"

# 2. katalog docelowy musi istniec (to przeszukiwany katalog wtyczek)
if [ ! -d "$DSTDIR" ]; then
  echo "[BLAD] brak katalogu $DSTDIR . Przerywam."
  exit 1
fi
echo "[*] cel: $DST"

# ---------------------------------------------------------------
# 2.5 CHECK WOLNEGO MIEJSCA na partycji docelowej (PRZED remountem!)
# ---------------------------------------------------------------
echo "[*] mapa partycji NAND (/proc/partitions) - dla przejrzystosci:"
grep -E 'nand|mtd|ubi' /proc/partitions 2>/dev/null
echo "[*] montowanie korzenia (powinno byc /dev/nandb na /):"
grep ' / ' /proc/mounts 2>/dev/null
echo "[*] stan pamieci flash (df) - 'Available' to wolne bloki WEWNATRZ ext4 na nandb,"
echo "    nie surowy obszar kosci; zapis plikowy nie wyjdzie poza te partycje:"
df -h "$DSTDIR" 2>/dev/null
df -k "$DSTDIR" > /tmp/_df_target 2>/dev/null

# potwierdz, ze cel to faktycznie rootfs na /dev/nandb zamontowany na /
if grep ' / ' /proc/mounts 2>/dev/null | grep -q '/dev/nandb'; then
  echo "[OK] cel = rootfs /dev/nandb na /  (zapis bezpieczny, w obrebie tej partycji)"
else
  echo "[UWAGA] korzen / nie jest /dev/nandb wg /proc/mounts - sprawdz powyzsze zanim ruszysz dalej."
fi

# wyciagnij kolumne Available (4) z linii danych; bez awk/head/sed (busybox)
AVAIL=""
n=0
while read fs blk used avail cap mnt; do
  n=$((n+1))
  [ $n -eq 1 ] && continue          # pomin naglowek
  case "$avail" in
    ''|*[!0-9]*) ;;                 # nie-liczba (np. zawiniety wiersz) - pomin
    *) AVAIL="$avail" ;;            # KB wolne
  esac
done < /tmp/_df_target

# ile potrzeba: rozmiar pliku (zaokr. w gore do KB) + margines
NEED_KB=$(( SB / 1024 + 1 + MARGIN_KB ))

if [ -z "$AVAIL" ]; then
  echo "[BLAD] nie udalo sie odczytac wolnego miejsca z df. Dla bezpieczenstwa przerywam."
  echo "       Sprawdz recznie: df -k $DSTDIR  (kolumna Available)."
  exit 1
fi

echo "[*] wolne: ${AVAIL} KB ; potrzebne (plik + ${MARGIN_KB} KB zapasu): ${NEED_KB} KB"
if [ "$AVAIL" -lt "$NEED_KB" ]; then
  echo "[BLAD] ZA MALO MIEJSCA na flashu. Nic nie zapisano, / pozostaje ro. Przerywam."
  echo "       (Zwolnij miejsce albo zrezygnuj z wpisu do NAND i zostan przy F12.)"
  exit 1
fi
echo "[OK] miejsca wystarczy."

echo "[*] zawartosc $DSTDIR PRZED:"; ls -la "$DSTDIR" 2>/dev/null
ls -la "$DSTDIR" > /tmp/mnt/usb0/usrlib_amiberry_BEFORE.txt 2>/dev/null

# 3. REMOUNT RW + twarda weryfikacja
echo "[*] mount -o remount,rw / ..."
mount -o remount,rw / 2>/dev/null
if grep ' / ' /proc/mounts | grep -q 'rw,'; then
  echo "[OK] / jest teraz rw"
else
  echo "[BLAD] nie udalo sie przelaczyc / na rw (mozliwy sprzetowy write-protect)."
  echo "       Brak szkody - nic nie zapisano. Przywracam ro i koncze."
  mount -o remount,ro / 2>/dev/null
  exit 1
fi

# 4. KOPIOWANIE + SYNC (minimalne okno rw - NIE odlaczaj zasilania)
echo "[*] kopiuje .so ..."
if cp "$SRC" "$DST"; then
  sync
  echo "[OK] skopiowano i zsynchronizowano"
else
  echo "[BLAD] cp nie powiodl sie (np. brak miejsca mimo checku). Przywracam ro i koncze."
  sync
  mount -o remount,ro / 2>/dev/null
  exit 1
fi

# 5. REMOUNT RO z powrotem
echo "[*] mount -o remount,ro / ..."
mount -o remount,ro / 2>/dev/null
if grep ' / ' /proc/mounts | grep -q 'ro,'; then
  echo "[OK] / z powrotem ro"
else
  echo "[UWAGA] / nadal rw! Wykonaj RECZNIE: mount -o remount,ro /"
fi

# 6. WERYFIKACJA
echo "[*] zawartosc $DSTDIR PO:"; ls -la "$DSTDIR" 2>/dev/null
if [ -f "$DST" ]; then
  S2=$(wc -c < "$DST" 2>/dev/null)
  echo "[OK] zainstalowano: $DST ($S2 B) ; zrodlo: $SB B"
  [ "$SB" = "$S2" ] && echo "[OK] rozmiary zgodne" || echo "[UWAGA] rozmiary ROZNE - sprawdz!"
else
  echo "[BLAD] pliku brak po instalacji!"
fi

echo ""
echo "===== GOTOWE ====="
echo "Teraz: reboot, w overlay zostaw native_code=true, odpal term BEZ F12."
echo ""
echo "--- DEINSTALACJA (powrot do stanu fabrycznego) ---"
echo "  mount -o remount,rw / && rm -f $DST && sync && mount -o remount,ro /"
