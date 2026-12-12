#!/system/bin/sh
# Read FBLOCK/USRKEY/WVLOCK from all 7 nvme copies, using decimal offsets.
set -u
DEV=/dev/block/bootdevice/by-name/nvme
CODE=0123456789ABCDEF
HASH=2125b2c332b1113aae9bfc5e9f7e3b4c91d828cb942c2df1eeb02502eccae9e9

r8()  { dd if=$DEV bs=1 skip=$1 count=8  2>/dev/null | od -An -tx1 | tr -d ' \n'; }
r1()  { dd if=$DEV bs=1 skip=$1 count=1  2>/dev/null | od -An -tu1 | tr -d ' \n'; }
r16() { dd if=$DEV bs=1 skip=$1 count=16 2>/dev/null | od -An -tx1 | tr -d ' \n'; }
r38() { dd if=$DEV bs=1 skip=$1 count=38 2>/dev/null | od -An -tx1 | tr -d ' \n'; }

echo SESSION_START
id
echo "=== FBLOCK valid byte (@name+8) ==="
i=0
while [ $i -lt 7 ]; do
  off=$((171020 + i*131072))
  v=$(r1 $off)
  echo "copy$i FBLOCK_valid=$v"
  i=$((i+1))
done

echo "=== USRKEY value (first 38 bytes hex) ==="
i=0
while [ $i -lt 7 ]; do
  off=$((171416 + i*131072))
  v=$(r38 $off)
  echo "copy$i USRKEY=$v"
  i=$((i+1))
done

echo "=== WVLOCK value (first 16 bytes hex) ==="
i=0
while [ $i -lt 7 ]; do
  off=$((157720 + i*131072))
  v=$(r16 $off)
  echo "copy$i WVLOCK=$v"
  i=$((i+1))
done

echo SESSION_END
