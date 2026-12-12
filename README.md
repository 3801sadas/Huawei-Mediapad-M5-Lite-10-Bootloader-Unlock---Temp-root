# Huawei MediaPad M5 Lite 10 (BAH2-W19) — Root & Bootloader Unlock

Root and bootloader unlock for the Huawei MediaPad M5 Lite 10 (model BAH2-W19, Kirin 659 / hi6250, Android 8.0.0.213(OCEC636), EMUI 8.0).

## What this project does

1. **CVE-2019-2215 local root** — A patched race-condition exploit (`cve-2019-2215_bah2_w19`) achieves transient `uid=0` root on a clean boot. It rewrites the current process's `task_struct->cred` to uid 0, sets all capabilities, disables seccomp, and bypasses SELinux via the AVC-cache overwrite. Only the spawned `/system/bin/sh -p` is root; it vanishes on reboot or shell exit.

2. **Bootloader unlock via nvme patching** — The `nvme` partition (`/dev/block/mmcblk0p7`) stores the unlock credentials. By writing three records across all 7 copies:
   - `FBLOCK` → `0` (unlocked) in `nv_data[0]`
   - `USRKEY` → `SHA256(unlock_code)` + `"hi6250"` + zero padding
   - `WVLOCK` → plaintext unlock code

   …the bootloader accepts `fastboot oem unlock <code>` and unlocks (triggering a factory reset).

## Device facts

- Model: BAH2-W19 (MediaPad M5 Lite 10)
- SoC: Kirin 659 (`ro.hardware = hi6250`)
- Android: 8.0.0.213 (OCEC636), EMUI 8.0
- Kernel: 4.4.23+
- Bootloader: Kirin 65x (B) family — same as PotatoNV-supported devices
- Serial: J5JNU18917103668

## Repository layout

```
docs/          Device facts, unlock procedure, and run summaries
scripts/       nvme read/write helper scripts (run as root inside the CVE shell)
unlock/        Patched CVE-2019-2215 binary, patcher, and exploit source
logs/          Key session logs (root run, partition maps, unlock attempts)
backup/        Factory nvme + partition backups (pre-unlock)
target/        Kernel image and build artifacts
```

## How to use the transient root

One attempt per clean boot (the UAF needs a clean heap; repeated attempts hang):

```powershell
adb reboot
# wait for boot, then:
adb shell
/data/local/tmp/cve-2019-2215_bah2_w19
# wait ~20s -> prompt: CVE-2019-2215:/ #
```

At that prompt you are `uid=0`. Example commands:

```sh
id
dd if=/dev/block/mmcblk0p30 of=/data/local/tmp/kernel.img bs=1M   # kernel partition
getprop ro.boot.flash.locked
```

One-shot form (no interactive prompt):

```powershell
adb shell "printf 'id\nexit\n' | /data/local/tmp/cve-2019-2215_bah2_w19"
```

If it hangs or you see zombie `[cve-2019-2215]` processes, reboot and try again — do not loop it.

## How the bootloader was unlocked

See `docs/UNLOCK_PREP.md` and `docs/UNLOCK_SUMMARY.md`. The short version:

1. Back up `nvme` and other critical partitions.
2. Use `hisi-nve` (or manual `dd`) to write `FBLOCK=0`, `USRKEY=SHA256(code)`, and `WVLOCK=code` to all 7 nvme copies.
3. `fastboot oem unlock <code>` — confirms on-device with volume/power keys, then factory-resets.
4. Bootloader is now unlocked; flash Magisk-patched boot image for persistent root.

## Superuser manager

**Magisk is the only realistic choice** for Android 8 / kernel 4.4. SuperSU is abandoned; KernelSU/APatch need GKI/custom kernels. Magisk normally installs by patching the boot/ramdisk and flashing — now possible because the bootloader is unlocked.

## Warnings

- `fastboot oem unlock` **wipes all userdata**. Back up first.
- Writing to `nvme` can brick the device if done incorrectly. Always back up first.
- The CVE root is transient and per-boot; it is not persistent.

## Files excluded from git

Large binaries (`kernel_image.raw`, backup images, the exploit binary itself) are in `.gitignore`. They exist locally but are not tracked. See `.gitignore` for the full list.
