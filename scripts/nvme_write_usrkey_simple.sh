#!/system/bin/sh
# BAH2-W19: write pre-built USRKEY binary (hash+hi6250+zeros) to all 7 copies.
set -u
DEV=/dev/block/bootdevice/by-name/nvme
SRC=/data/local/tmp/p20/usrkey_manual.bin
V0=171416
STEP=131072

echo SESSION_START
echo "SRC:"
ls -l $SRC
od -An -tx1 $SRC | head -4

echo BEFORE
i=0
while [ $i -lt 7 ]; do
  off=$((V0 + i*STEP))
  printf 'copy%s=' "$i"
  dd if=$DEV bs=1 skip=$off count=38 2>/dev/null | od -An -tx1 | tr -d ' \n'
  echo
  i=$((i+1))
done

echo WRITE
i=0
while [ $i -lt 7 ]; do
  off=$((V0 + i*STEP))
  if ! dd if=$SRC of=$DEV bs=1 skip=0 seek=$off count=68; then
    echo "WRITE_FAIL copy=$i"; echo SESSION_ABORT; exit 1
  fi
  i=$((i+1))
done
sync

echo READBACK
i=0
bad=0
while [ $i -lt 7 ]; do
  off=$((V0 + i*STEP))
  v=$(dd if=$DEV bs=1 skip=$off count=38 2>/dev/null | od -An -tx1 | tr -d ' \n')
  want=$(od -An -tx1 $SRC | head -1 | tr -d ' \n')
  if [ "$v" = "$want" ]; then echo "copy$i=OK"; else echo "copy$i=BAD:$v"; bad=1; fi
  i=$((i+1))
done

echo SESSION_END
