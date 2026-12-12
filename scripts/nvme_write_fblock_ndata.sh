#!/system/bin/sh
# BAH2-W19: write FBLOCK=0 to nv_data[0] (offset name+20) for all 7 copies.
# Hisi-nve reads/writes nv_property (name+8), but the bootloader likely reads
# the actual value from nv_data[0] (name+20).
set -u
DEV=/dev/block/bootdevice/by-name/nvme
WORK=/data/local/tmp/p20
V0=171036          # 0x029c18 = FBLOCK name(0x029c04) + 20 = nv_data[0]
STEP=131072        # 0x20000

printf '\x00' > $WORK/fblock_zero.bin

echo SESSION_START
id

echo BEFORE_FBLOCK_NDATA
i=0
while [ $i -lt 7 ]; do
  off=$((V0 + i*STEP))
  printf 'copy%s=' "$i"
  dd if=$DEV bs=1 skip=$off count=1 2>/dev/null | od -An -tu1 | tr -d ' \n'
  echo
  i=$((i+1))
done

echo WRITE_FBLOCK_NDATA_ZERO
i=0
while [ $i -lt 7 ]; do
  off=$((V0 + i*STEP))
  if ! dd if=$WORK/fblock_zero.bin of=$DEV bs=1 skip=0 seek=$off count=1; then
    echo "WRITE_FAIL copy=$i"; echo SESSION_ABORT; exit 1
  fi
  i=$((i+1))
done
sync

echo READBACK_FBLOCK_NDATA
i=0
bad=0
while [ $i -lt 7 ]; do
  off=$((V0 + i*STEP))
  v=$(dd if=$DEV bs=1 skip=$off count=1 2>/dev/null | od -An -tu1 | tr -d ' \n')
  if [ "$v" = "0" ]; then echo "copy$i=UNLOCKED(0)"; else echo "copy$i=BAD:$v"; bad=1; fi
  i=$((i+1))
done

echo ALSO_READBACK_NVPROP
i=0
while [ $i -lt 7 ]; do
  off=$((171020 + i*STEP))
  v=$(dd if=$DEV bs=1 skip=$off count=1 2>/dev/null | od -An -tu1 | tr -d ' \n')
  echo "copy$i nv_property=$v"
  i=$((i+1))
done

sync
echo POST_DUMP
dd if=$DEV of=$WORK/nvme_post_fblock_ndata.img bs=1048576
chmod 666 $WORK/nvme_post_fblock_ndata.img
md5sum $WORK/nvme_post_fblock_ndata.img
echo "BAD=$bad"
echo SESSION_END
