# Firmware dump — 2026-12-12

- Device: BAH2-W19, 8.0.0.213(OCEC636), serial J5JNU18917103668
- Bootloader unlocked (flash.locked=0, verifiedbootstate=ORANGE)
- Method: CVE-2019-2215 temp root (one shell), looped
  `dd if=/dev/block/bootdevice/by-name/<p> of=/data/local/tmp/dump/<p>.img`
- Script: `scripts/dump_firmware_20261212.sh`
- Scope: 55 partitions = all except `userdata` and `cache`; plus
  `gpt_head.bin` (mmcblk0 first 34 sectors)
- Result: 56 files, 5.75 GiB, all sizes match the stock GPT
- Destination: `C:\d\root\HUAWEI DUMPED STOCK FIRMWARE\20261212_firmware\partitions\`
- Checksums: `...\20261212_firmware\MD5SUMS.txt`,
  `...\20261212_firmware\SHA256SUMS.txt`
- Moved off the project tree on 2026-12-13; see also
  `logs/userdata_dump_20261213.md` for the separate userdata dump.
- Host pull: 28.9 MB/s, 204 s
- Device copy left at `/data/local/tmp/dump` (root-owned; remove from a root
  shell or after Magisk is installed)

## Also captured this session

- `backup/20261211_phase0/ramdisk.backup.img` — stock p31 (16,777,216 B)
  - `ANDROID!`, kernel_size=0, ramdisk_size=8,530,584, page_size=2048,
    gzip ramdisk @2048
  - MD5 98cd227552e64c61352f2723be952c28
  - SHA256 a061d8da1f6a2304090f6f1785109a60ee14c3b73c9aa5e05961c2e76c5335c2
  - Captured for the Magisk ramdisk patch path.
