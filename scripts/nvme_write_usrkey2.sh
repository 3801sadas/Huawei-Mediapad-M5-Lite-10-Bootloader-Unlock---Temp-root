#!/system/bin/sh
# BAH2-W19: rewrite USRKEY with hisi-nve's exact format:
#   SHA256(code)[32] + ro.hardware("hi6250")[6] + zero padding to 68 bytes
# WVLOCK stays as plaintext code (already written). Then reboot to bootloader
# and the host will run fastboot oem unlock.
set -u
DEV=/dev/block/bootdevice/by-name/nvme
SRC=/data/local/tmp/p20/usrkey_value_hnve.bin
WORK=/data/local/tmp/p20
CODE=0123456789ABCDEF
V0=171416          # 0x029d98 = USRKEY name(0x029d84) + 20
STEP=131072        # 0x20000

echo SESSION_START
id
cat /proc/self/attr/current
echo "SRC:"
ls -l $SRC
od -An -tx1 $SRC | head -5

echo PRE_DUMP
dd if=$DEV of=$WORK/nvme_pre_usrkey2.img bs=1048576
md5sum $WORK/nvme_pre_usrkey2.img

echo BEFORE_USRKEY
i=0
while [ $i -lt 7 ]; do
  off=$((V0 + i*STEP))
  printf 'copy%s=' "$i"
  dd if=$DEV bs=1 skip=$off count=38 2>/dev/null | od -An -tx1 | tr -d ' \n'
  echo
  i=$((i+1))
done

echo WRITE_USRKEY_HNVE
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

echo READBACK_USRKEY
i=0
bad=0
while [ $i -lt 7 ]; do
  off=$((V0 + i*STEP))
  v=$(dd if=$DEV bs=1 skip=$off count=38 2>/dev/null | od -An -tx1 | tr -d ' \n')
  want=$(od -An -tx1 $SRC | head -1 | tr -d ' \n')
  if [ "$v" = "$want" ]; then
    echo "copy$i=OK"
  else
    echo "copy$i=BAD:$v"
    bad=1
  fi
  i=$((i+1))
done

echo VERIFY_WVLOCK_STILL_THERE
i=0
while [ $i -lt 7 ]; do
  off=$((157720 + i*STEP))
  v=$(dd if=$DEV bs=1 skip=$off count=16 2>/dev/null)
  if [ "$v" = "$CODE" ]; then echo "copy$i WVLOCK=OK"; else echo "copy$i WVLOCK=BAD:$v"; bad=1; fi
  i=$((i+1))
done

sync
echo POST_DUMP
dd if=$DEV of=$WORK/nvme_post_usrkey2.img bs=1048576
chmod 666 $WORK/nvme_pre_usrkey2.img $WORK/nvme_post_usrkey2.img
md5sum $WORK/nvme_pre_usrkey2.img $WORK/nvme_post_usrkey2.img
echo "BAD=$bad"
echo SESSION_END
echo REBOOT_TO_BOOTLOADER
