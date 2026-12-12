#!/system/bin/sh
# BAH2-W19: write USRKEY manually (hisi-nve has a bug writing it).
# Value: SHA256(code)[32] + "hi6250"[6] + zero padding to 68 bytes
set -u
DEV=/dev/block/bootdevice/by-name/nvme
WORK=/data/local/tmp/p20
CODE=0123456789ABCDEF
HASH=2125b2c332b1113aae9bfc5e9f7e3b4c91d828cb942c2df1eeb02502eccae9e9
V0=171416          # 0x029d98 = USRKEY name + 20
STEP=131072        # 0x20000

# Build the 68-byte value on device
printf '%s' "$HASH" > $WORK/usrkey_hash.bin
printf 'hi6250' >> $WORK/usrkey_hash.bin
dd if=/dev/zero bs=1 count=30 >> $WORK/usrkey_hash.bin 2>/dev/null
ls -l $WORK/usrkey_hash.bin
od -An -tx1 $WORK/usrkey_hash.bin | head -5

echo SESSION_START
echo "BEFORE_USRKEY"
i=0
while [ $i -lt 7 ]; do
  off=$((V0 + i*STEP))
  printf 'copy%s=' "$i"
  dd if=$DEV bs=1 skip=$off count=38 2>/dev/null | od -An -tx1 | tr -d ' \n'
  echo
  i=$((i+1))
done

echo "WRITE_USRKEY_MANUAL"
i=0
while [ $i -lt 7 ]; do
  off=$((V0 + i*STEP))
  if ! dd if=$WORK/usrkey_hash.bin of=$DEV bs=1 skip=0 seek=$off count=68; then
    echo "WRITE_FAIL copy=$i"
    echo SESSION_ABORT
    exit 1
  fi
  i=$((i+1))
done
sync

echo "READBACK_USRKEY"
i=0
bad=0
while [ $i -lt 7 ]; do
  off=$((V0 + i*STEP))
  v=$(dd if=$DEV bs=1 skip=$off count=38 2>/dev/null | od -An -tx1 | tr -d ' \n')
  want=$(od -An -tx1 $WORK/usrkey_hash.bin | head -1 | tr -d ' \n')
  if [ "$v" = "$want" ]; then echo "copy$i=OK"; else echo "copy$i=BAD:$v"; bad=1; fi
  i=$((i+1))
done

echo "CHECK_WVLOCK_STILL_GOOD"
i=0
while [ $i -lt 7 ]; do
  off=$((157720 + i*STEP))
  v=$(dd if=$DEV bs=1 skip=$off count=16 2>/dev/null | od -An -tx1 | tr -d ' \n')
  want="30313233343536373839414243444546"
  if [ "$v" = "$want" ]; then echo "copy$i WVLOCK=OK"; else echo "copy$i WVLOCK=BAD:$v"; bad=1; fi
  i=$((i+1))
done

echo "BAD=$bad"
echo SESSION_END
