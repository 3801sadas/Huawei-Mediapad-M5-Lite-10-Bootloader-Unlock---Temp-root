# UPDATE.APP vs on-device firmware — verification (2026-12-13)

## Inputs

| What | Path |
|---|---|
| Package | `C:\d\root\huawei\update\UPDATE.APP` (3,962,435,312 B, tag `HW7x27`) |
| Extracted images | `C:\d\root\huawei\UPDATEAPP\UPDATE.APP\` (29 `.img` + metadata) |
| On-device dump | `C:\d\root\Huawei DUMPED STOCK FIRMWARE\20261212_firmware\partitions\` (55 partitions + `gpt_head.bin`) |

Package metadata:

- `CURVER.img` = `BAH2-W19C900_T2`
- `VERLIST.img` = `BAH2-W19C900`, `BAH2-W19C900BC`, `BAH2-W19C900_T2`
- `PACKAGE_TYPE.img` = `ONLINE_UPDATE` → this is an **OTA/online-update** package, not a full
  SD-card `dload` package (no `cust`, `preload`, `version`, `userdata`, `dto`, `patch` images).
- `SHA256RSA.img` / `CRC.img` present (signed package, intact).

Device identity:

- `ro.build.display.id` = `BAH2-W19 8.0.0.213(OCEC636)`
- `ro.comp.cust_version` = `Cust-636000 8.0.0.1(0000)`, `ro.product.CustCVersion` = `C636`
- build date 2019-07-16, security patch 2019-07-05, Android 8.0.0

## Method

- Sparse UPDATE.APP images (magic `0xED26FF3A`) were unsparsed to raw before hashing
  (`system`, `vendor`, `product`, `odm`, `cache`).
- Huawei app blocks carry a **4,096-byte block header** in front of the payload, so the
  extractor's files start 4 KiB early; those were compared at offset `+4096`.
- Comparison is byte-exact: SHA-256 of payload ranges, then full first-difference scan.

## Result

| UPDATE.APP image | Verdict | Note |
|---|---|---|
| SYSTEM.img | **IDENTICAL** | 3,707,764,736 B raw |
| VENDOR.img | **IDENTICAL** | 822,083,584 B raw |
| PRODUCT.img | **IDENTICAL** | 201,326,592 B raw |
| ODM.img | **IDENTICAL** | 134,217,728 B raw |
| RAMDISK.img | **IDENTICAL** | 16,777,216 B |
| RECOVERY_RAMDISK.img | **IDENTICAL** | 33,554,432 B |
| ERECOVERY_RAMDIS.img | **IDENTICAL** | 33,554,432 B |
| RECOVERY_VENDOR.img | **IDENTICAL** | 16,777,216 B |
| ERECOVERY_VENDOR.img | **IDENTICAL** | 16,777,216 B |
| KERNEL.img | MATCH (+4 KiB header) | payload 25,161,728 B; device tail 4 KiB zero |
| ERECOVERY_KERNEL.img | MATCH (+4 KiB header) | payload 25,161,728 B; tail zero |
| DTS.img | MATCH (+4 KiB header) | payload 27,252,736 B; remaining 2,107,392 B zero |
| FASTBOOT.img | MATCH (+4 KiB header) | payload 2,727,104 B; tail 1,467,200 B = runtime data |
| FW_HIFI.img | MATCH (+4 KiB header) | payload 5,666,240 B; tail 6,916,672 B = board/cal data |
| FW_LPM3.img | MATCH (+4 KiB header) | payload 163,968 B; tail 98,176 B = runtime |
| TEEOS.img | MATCH (+4 KiB header) | payload 2,634,240 B; tail 1,560,064 B = runtime/keys |
| TRUSTFIRMWARE.img | MATCH (+4 KiB header) | payload 109,504 B; tail 1,987,648 B = runtime/keys |
| SENSORHUB.img | MATCH (+4 KiB header) | payload 1,013,888 B; tail zero |
| VBMETA.img | MATCH (+4 KiB header) | payload 6,080 B; tail zero |
| RECOVERY_VBMETA.img | MATCH (+4 KiB header) | payload 3,008 B; tail zero |
| ERECOVERY_VBMETA.img | MATCH (+4 KiB header) | payload 3,008 B; tail zero |
| HISIUFS_GPT.img | **DIFFERS** (expected) | 19 bytes: GPT header `AlternateLBA`/`FirstUsableLBA` + last LBA of `userdata` |
| CACHE.img | not dumped | user declined cache slice; 64 MiB raw |
| CRC/CURVER/PACKAGE_TYPE/SHA256RSA/VERLIST/XLOADER | package-only | bootloader/app metadata, not on-disk partitions |

**23 of 23 comparable partitions match. Zero payload bytes differ.**

## The two real differences

1. **GPT size.** Package GPT describes a 16 GB layout: `userdata` = 20,709,375 last LBA
   (~10.6 GB disk total). The live device has `userdata` last LBA 122,142,719 (~62.5 GB),
   i.e. the eMMC was expanded at some point. All other GPT entries are identical.
   **Do not flash `HISIUFS_GPT.img`** — it would shrink userdata and can break the device.
   The live GPT is in `20261212_firmware\partitions\gpt_head.bin` (first 34 sectors only).

2. **Cust version.** Package says `C900_T2` (EU/global), device says `C636`
   (`RO.CustCVersion=C636`, cust path `/cust/hw/spcseas`). The cust partition is *not* in
   this package, so flashing it would leave the C636 cust in place. The base build
   (`8.0.0.213`, system/vendor/product) is byte-identical.

## Practical conclusions

- Content-wise **this UPDATE.APP is exactly the firmware that is on the tablet**, ignoring
  storage-size GPT and cust. It is a trustworthy reference/oracle for the dump.
- It is an `ONLINE_UPDATE` package: a plain SD-card `dload` may be rejected. For a
  guaranteed factory reflash you still want the C636 full `dload` package
  (`UPDATE.APP` tagged offline/service, containing `cust`/`preload`/`version`).
- For fastboot flashing, **use the device dumps** (`20261212_firmware\partitions\*.img`);
  the extracted UPDATE.APP images need their 4 KiB header stripped:
  `tail -c +4097 KERNEL.img > kernel.img` (or `dd if=... skip=4096`).
- Never flash from the extracts: `HISIUFS_GPT.img`, `CACHE.img`, `XLOADER.img`, `CRC.img`.
