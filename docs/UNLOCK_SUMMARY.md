# Unlock Summary — BAH2-W19 Bootloader Unlock

**Device:** Huawei MediaPad M5 Lite 10 (BAH2-W19, Kirin 659/hi6250, Android 8.0.0.213)
**Status:** Bootloader UNLOCKED
**Unlock code:** `0123456789ABCDEF` (SHA256: `2125b2c332b1113aae9bfc5e9f7e3b4c91d828cb942c2df1eeb02502eccae9e9`)

## The unlock chain

### 1. CVE-2019-2215 root (transient)

The patched exploit binary achieves `uid=0` on a clean boot by:
- Overwriting `addr_limit` via a kernel race (unlink UAF)
- Reading `task_struct` and `thread_info` from the kernel
- Overwriting `cred` to set uid/gid = 0 and all capabilities
- Disabling seccomp
- Bypassing SELinux via AVC-cache overwrite (SID becomes permissive)
- Spawning `/system/bin/sh -p` (root shell, per-process only)

Only the spawned shell is root. Reboot or exit returns to `shell` (uid 2000). One attempt per boot.

### 2. nvme analysis

The `nvme` partition (`/dev/block/mmcblk0p7`, 6 MiB) stores 7 identical copies of each setting, spaced `0x20000` apart. Each entry is a 128-byte record:
- Offset `+0`: index (4 bytes)
- Offset `+4`: name (8 bytes, null-padded)
- Offset `+12`: `valid` flag (4 bytes, 0x01 = valid)
- Offset `+16`: `size` (4 bytes)
- Offset `+20`: `nv_data` (the actual value — **this is what the bootloader reads**)
- Offset `+24..`: padding

Key records:
| Record | Offset (first copy) | Size | Value |
|---|---|---|---|
| `FBLOCK` | `0x029c04` | 1 byte (was `0x01`) | `0x00` (unlocked) |
| `USRKEY` | `0x029d84` | 68 bytes | SHA256(code) + `"hi6250"` + zeros |
| `WVLOCK` | `0x026804` | 68 bytes | Plaintext code + zeros |

### 3. Why early attempts failed

- **Attempt 1** (USRKEY only): `check password failed!` — WVLOCK was still factory placeholder.
- **Attempt 2** (USRKEY + WVLOCK): Still failed — hisi-nve's USRKEY write had a buffer bug (FORTIFY strlen), and the value was missing the `"hi6250"` suffix that hisi-nve appends (from `ro.hardware`).
- **Attempt 3** (USRKEY hnve-format + WVLOCK + FBLOCK=0 in `nv_property`): Bootloader still said LOCKED — because we wrote to `nv_property` (offset +8) instead of `nv_data[0]` (offset +20). The bootloader reads `nv_data[0]`.

### 4. Final successful state

All 7 copies written:
- `FBLOCK` `nv_data[0]` = `0x00` (unlocked) → `FB LockState: UNLOCKED`
- `WVLOCK` `nv_data` = `0123456789ABCDEF` + zeros → matches unlock code
- `USRKEY` `nv_data` = `SHA256(code)` + `hi6250` + zeros → matches hash check

Then: `fastboot oem unlock 0123456789ABCDEF` → accepted → factory reset → bootloader unlocked.

### 5. On-device confirmation

After `fastboot oem unlock`, the device shows an unlock confirmation screen:
- **Volume Up/Down** to select "UNLOCK THE BOOTLOADER"
- **Power** to confirm

Once confirmed, the device reboots and wipes userdata.

## Verification

```
fastboot oem lock-state info
(bootloader)  FB LockState: UNLOCKED
(bootloader)  USER LockState: UNLOCKED
```

## Backups

Factory `nvme` + partition images are in `backup/20261211_phase0/` (gitignored — binaries not tracked).

## Next steps

Persistent root via Magisk:
1. Obtain Magisk v23.0 APK
2. Extract boot image, patch with `magiskboot`
3. `fastboot flash boot magisk_patched.img`
4. Reboot, verify `su -c id` returns `uid=0`
