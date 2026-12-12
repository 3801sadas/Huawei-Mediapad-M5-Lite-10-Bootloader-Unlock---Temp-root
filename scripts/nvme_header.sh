#!/system/bin/sh
# Read nvme partition header to check CRC support
set -u
DEV=/dev/block/bootdevice/by-name/nvme

echo SESSION_START
echo "=== Partition header (last 128 bytes of first 128KiB block) ==="
# Header is at offset NVE_PARTITION_SIZE - PARTITION_HEADER_SIZE = 0x20000 - 0x80 = 0x1FF80
# within each 128KiB block
dd if=$DEV bs=1 skip=131008 count=128 2>/dev/null | od -An -tx1 | tr -d ' \n'
echo
echo
echo "=== First item block header (offset 0x20000) ==="
dd if=$DEV bs=1 skip=131072 count=128 2>/dev/null | od -An -tx1 | tr -d ' \n'
echo
echo SESSION_END
