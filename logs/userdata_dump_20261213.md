# Userdata raw dump — 2026-12-12/13

- Device: BAH2-W19, 8.0.0.213(OCEC636), serial J5JNU18917103668
- Partition: `userdata` = `/dev/block/mmcblk0p57`, f2fs, 56,228,839,424 B
  (53,624 MiB; `/proc/partitions` size, larger than the stock 4 GiB GPT entry)
- Method: chmod 644 on p57 inside a CVE-2019-2215 root shell, then chunked
  `adb exec-out "dd if=/dev/block/mmcblk0p57 bs=1048576 skip=N count=512"`
  appends on the host, 512 MiB per chunk, 2 min timeout, retries
- Result: exact size; 8/9 sampled 8 MiB slices match the device; the
  `skip=0` slice differs because f2fs superblock/checkpoint blocks are live
- MD5    aff8b0ea9c809f225b4c16fbb54a458d
- SHA256 6e3c54c856983cf3c8e7486b22fa91251c3e421fbbf742067d168ed490ca08ca

## Stalls seen

Two long single-stream attempts stalled at 2.2 GiB and ~12 GiB (USB/IO hang).
Fix: chunked resumable pull + `svc power stayon true` + wake before each
chunk. After that, five transient chunk stalls were retried successfully.

## Destinations

- Firmware set: `C:\d\root\HUAWEI DUMPED STOCK FIRMWARE\20261212_firmware\`
- Userdata:     `C:\d\root\HUAWEI DUMPED STOCK FIRMWARE\20261212_userdata\`
- Stock ramdisk (Magisk target) remains in
  `backup/20261211_phase0/ramdisk.backup.img` (not moved).
