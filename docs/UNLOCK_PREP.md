# MediaPad M5 Lite 10 (BAH2-W19) — Unlock Preparation (NOT executed)

> Status: **planning / dry-run only**. No command in this document has been run
> against the device. All device-facing steps remain manual and gated.

## Constants for this unit

| Item | Value |
|------|-------|
| Model | BAH2-W19, build 8.0.0.213 (OCEC636), kernel 4.4.23+ |
| Serial (`-s`) | J5JNU18917103668 |
| CVE-2019-2215 offset (`avc_cache − fair_sched_class`) | **0x1230838** |
| `avc_cache` | 0xffffff8009fd8c40 |
| `fair_sched_class` | 0xffffff8008da8408 |
| `task_struct.cred` offset | 0x610 |
| Panel / framebuffer | 1920x1200, hisifb |

Offset source: `vmlinux-to-elf` reconstruction of the device's own `kernel_image.raw`
(kallsyms recovered from the stock Image). Supersedes the earlier 0xacb8c0 value,
which came from a config-modified rebuild and was wrong.
(ANE-LX2J used 0x134c838; not applicable here.)

## Exploit binary for this unit

- Patched binary: `unlock/cve-2019-2215_bah2_w19`
  (patched from `unlock/backup/cve-2019-2215_working_0x134c838`, the variant proven to
  win the race on the ANE unit).
- Patched fields: `−fair_sched_class`, delta `AVC−FAIR` = 0x1230838, cred offset 0x618→0x610.
- Host verification: disassembly re-derives fair=0xffffff8008da8408,
  delta=0x1230838, avc=0xffffff8009fd8c40, cred add #0x610. See
  `tools/unlock/patch_bah2.py`.

## Gate sequence (mirrors ANE runbook, adapted)

1. **Downgrade** — not required for this unit (already EMUI 8.0).
   Confirm target 8.x build before any root attempt.
2. **Root via CVE-2019-2215** — **DONE 2026-12-11**: `unlock/cve-2019-2215_bah2_w19`
   gave uid=0 + caps + AVC-cache SELinux bypass on the first run after reboot; block
   devices readable. Log: `logs/cve_root_run_20261211.txt`. Root is per-process (spawned
   shell); reboot before each attempt. Source lives in `unlock/cve-source/` (shared,
   absolute addresses corrected for this unit).
3. **Backups (mandatory, before touching nvme/oeminfo/frp/misc)**:
   `nvme`, `oeminfo`, `frp`, `misc`, `bootfail_info`, `kernel` → `unlock/backup/bah2-w19_<date>/` + MD5SUMS.
4. **Clear FBLOCK** — `hisi-nve w FBLOCK 0` (test arch of hisi-nve binaries; verify record).
5. **OEM unlock toggle** — Settings; may require network/time.
6. **Write USRKEY** — determine whether `hisi-nve w USRKEY` is a no-op on this unit;
   if so use direct nvme image edit (offsets from `nvme` backup).
7. **`fastboot oem unlock <code>`** — code from device, serial-pinned.

## Partition reference (key entries, 512-byte sectors)

| name | first_lba | last_lba |
|------|-----------|----------|
| kernel | 901120 | 950271 |
| ramdisk | 950272 | 983039 |
| recovery_ramdisk | 983040 | 1048575 |
| dts | 1081344 | 1138687 |
| dto | 1138688 | 1146879 |
| vbmeta | 1384448 | 1392639 |
| bootfail_info | 1998848 | 2002943 |
| misc | 507904 | 511999 |
| oeminfo | 32768 | 163839 |
| frp | 2560 | 4095 |
| nvme | 20480 | 32767 |
| fastboot | 4096 | 12287 |

Full table: `logs/partitions_gpt.txt`.

## Safety gates (unchanged)

- Full backups before any nvme/oeminfo/frp/misc/kernel write; never delete backups.
- Only `kernel` may be flashed during experiments; restoring stock kernel resets the
  failure-streak counter.
- Host-side verify (`tools/verify/*` + QEMU) before flashing any probe.
- Do not touch recovery partitions, configfs, or userdata.
- Test on a spare unit first.
