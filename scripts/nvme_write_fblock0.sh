#!/system/bin/sh
# BAH2-W19: write FBLOCK=0 (unlocked) to the valid byte of all 7 copies.
# hisi-nve writes to offset = name + 8 (the valid field), 1 byte.
# FBLOCK copies @ 0x029c04 + n*0x20000, valid byte @ 0x029c0c + n*0x20000.
set -u
DEV=/dev/block/bootdevice/by-name/nvme
WORK=/data/local/tmp/p20
V0=171020          # 0x029c0c = FBLOCK name(0x029c04) + 8
STEP=131072        # 0x20000

printf '\x00' > $WORK/fblock_zero.bin

echo SESSION_START
id
cat /proc/self/attr/current

echo BEFORE_FBLOCK
i=0
while [ $i -lt 7 ]; do
  off=$((V0 + i*STEP))
  printf 'copy%s=' "$i"
  dd if=$DEV bs=1 skip=$off count=1 2>/dev/null | od -An -tu1 | tr -d ' \n'
  echo
  i=$((i+1))
done

echo WRITE_FBLOCK_ZERO
i=0
while [ $i -lt 7 ]; do
  off=$((V0 + i*STEP))
  if ! dd if=$WORK/fblock_zero.bin of=$DEV bs=1 skip=0 seek=$off count=1; then
    echo "WRITE_FAIL copy=$i"
    echo SESSION_ABORT
    exit 1
  fi
  i=$((i+1))
done
sync

echo READBACK_FBLOCK
i=0
bad=0
while [ $i -lt 7 ]; do
  off=$((V0 + i*STEP))
  v=$(dd if=$DEV bs=1 skip=$off count=1 2>/dev/null | od -An -tu1 | tr -d ' \n')
  if [ "$v" = "0" ]; then echo "copy$i=UNLOCKED(0)"; else echo "copy$i=BAD:$v"; bad=1; fi
  i=$((i+1))
done

sync
echo POST_DUMP
dd if=$DEV of=$WORK/nvme_post_fblock0.img bs=1048576
chmod 666 $WORK/nvme_post_fblock0.img
md5sum $WORK/nvme_post_fblock0.img
echo "BAD=$bad"
echo SESSION_END
echo REBOOT_TO_BOOTLOADER
