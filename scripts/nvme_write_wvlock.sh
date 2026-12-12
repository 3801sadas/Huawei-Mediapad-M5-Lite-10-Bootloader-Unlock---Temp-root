#!/system/bin/sh
# BAH2-W19: write plaintext unlock code into WVLOCK (68-byte value, all 7 copies).
# Runs as root (uid 0, AVC-bypassed CVE shell). PotatoNV parity:
# WriteNVME writes WVLOCK=code(ASCII) and USRKEY=SHA256(code).
set -u
DEV=/dev/block/bootdevice/by-name/nvme
SRC=/data/local/tmp/p20/wvlock_value.bin
WORK=/data/local/tmp/p20
CODE=0123456789ABCDEF
V0=157720            # 0x026818 = WVLOCK name (0x026804) + 20
STEP=131072           # 0x20000

echo SESSION_START
id
cat /proc/self/attr/current
echo "SRC:"
ls -l $SRC
od -An -tx1 $SRC | head -5

echo PRE_DUMP
dd if=$DEV of=$WORK/nvme_pre_wvlock.img bs=1048576
md5sum $WORK/nvme_pre_wvlock.img $WORK/nvme_pre_wvlock.img

echo BEFORE_VALUES
i=0
while [ $i -lt 7 ]; do
  off=$((V0 + i*STEP))
  printf 'copy%s=' "$i"
  dd if=$DEV bs=1 skip=$off count=16 2>/dev/null | od -An -tx1 | tr -d ' \n'
  echo
  i=$((i+1))
done

echo WRITE_WVLOCK
i=0
while [ $i -lt 7 ]; do
  off=$((V0 + i*STEP))
  if ! dd if=$SRC of=$DEV bs=1 skip=0 seek=$off count=68; then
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
  off=$((V0 + i*STEP))
  v=$(dd if=$DEV bs=1 skip=$off count=16 2>/dev/null)
  t=$(dd if=$DEV bs=1 skip=$((off+16)) count=52 2>/dev/null | od -An -tx1 | tr -d ' \n')
  if [ "$v" = "$CODE" ]; then
    echo "copy$i code=OK tail=$t"
  else
    echo "copy$i code=BAD:$v tail=$t"
    bad=1
  fi
  i=$((i+1))
done

echo DUMP_FASTBOOT_PARTITION
dd if=/dev/block/bootdevice/by-name/fastboot of=$WORK/fastboot_p5.img bs=1048576
sync
chmod 666 $WORK/fastboot_p5.img $WORK/nvme_pre_wvlock.img

echo POST_DUMP
dd if=$DEV of=$WORK/nvme_post_wvlock.img bs=1048576
chmod 666 $WORK/nvme_post_wvlock.img
md5sum $WORK/nvme_pre_wvlock.img $WORK/nvme_post_wvlock.img $WORK/fastboot_p5.img
echo "BAD=$bad"
echo SESSION_END
