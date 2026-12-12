#!/system/bin/sh
# BAH2-W19: write SHA256(unlock code) into the 7 USRKEY copies of nvme.
# Runs as root (uid 0, AVC-bypassed) inside the CVE shell.
# Safety: no-op write test first proves block-device writes do not truncate.
set -u
DEV=/dev/block/bootdevice/by-name/nvme
IMG=/data/local/tmp/p20/nvme_usrkey.img
BACKUP=/data/local/tmp/p20/nvme.backup.img
WORK=/data/local/tmp/p20
WANT=2125b2c332b1113aae9bfc5e9f7e3b4c91d828cb942c2df1eeb02502eccae9e9
OFF0=171416          # 0x029d98, first USRKEY value
STEP=131072          # 0x20000

md5_of_dev() { md5sum "$DEV" | cut -d' ' -f1; }
read32() { dd if="$1" bs=1 skip="$2" count=32 2>/dev/null | od -An -tx1 | tr -d ' \n'; }

echo SESSION_START
id
cat /proc/self/attr/current
echo "BEFORE_MD5=$(md5_of_dev)"

echo PRE_DUMP
dd if=$DEV of=$WORK/nvme_prewrite.img bs=1048576
md5sum $WORK/nvme_prewrite.img

BEFORE=$(md5_of_dev)
echo NOOP_TEST
dd if=$BACKUP of=$DEV bs=1 skip=$OFF0 seek=$OFF0 count=32
sync
AFTER=$(md5_of_dev)
if [ "$BEFORE" != "$AFTER" ]; then
  echo "NOOP_FAIL before=$BEFORE after=$AFTER"
  echo SESSION_ABORT
  exit 1
fi
echo "NOOP_OK md5=$AFTER"

echo WRITE_PATCHED
i=0
while [ $i -lt 7 ]; do
  off=$((OFF0 + i*STEP))
  if ! dd if=$IMG of=$DEV bs=1 skip=$off seek=$off count=32; then
    echo "WRITE_FAIL copy=$i"
    echo SESSION_ABORT
    exit 1
  fi
  i=$((i+1))
done
sync

echo READBACK
i=0
bad=0
while [ $i -lt 7 ]; do
  off=$((OFF0 + i*STEP))
  v=$(read32 $DEV $off)
  if [ "$v" = "$WANT" ]; then
    echo "copy$i=OK"
  else
    echo "copy$i=BAD:$v"
    bad=1
  fi
  i=$((i+1))
done

echo POST_DUMP
dd if=$DEV of=$WORK/nvme_postwrite.img bs=1048576
chmod 666 $WORK/nvme_prewrite.img $WORK/nvme_postwrite.img
md5sum $WORK/nvme_prewrite.img $WORK/nvme_postwrite.img
echo "FINAL_MD5=$(md5_of_dev)"
echo "BAD=$bad"
echo SESSION_END
