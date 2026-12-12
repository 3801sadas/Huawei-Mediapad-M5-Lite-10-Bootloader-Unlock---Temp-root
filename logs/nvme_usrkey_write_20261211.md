# BAH2-W19 — nvme USRKEY patch + bootloader inspection (2026-12-11)

## Backups (phase 0)
Directory: `targets/m5lite10/unlock_backup/20261211_phase0/` (+ `MD5SUMS.txt`)

| partition | file | size | md5 |
|---|---|---|---|
| nvme | nvme.backup.img | 6,291,456 | e54d97eccb5b78d23d4be6ddae83d964 |
| oeminfo | oeminfo.backup.img | 67,108,864 | b93c2164a80c80b06d54c72d7a1bca58 |
| frp | frp.backup.img | 786,432 | de962952ae29af5bcba5c1bb66882edb |
| misc | misc.backup.img | 2,097,152 | 95bdc64472ebcecd82d5065d68f724c7 |
| bootfail_info | bootfail_info.backup.img | 2,097,152 | a49632ec8154311bb0e8bef130b8a14a |
| kernel | kernel.backup.img | 25,165,824 | 4c9e13e926b9021f762bb044e72c03c0 |

Important: the nvme partition content changes between boots (boot counters), so a
full-image restore would revert those. Byte-level writes are used instead.

## nvme record layout (verified)
- 7 copies, spaced `0x20000`
- `FBLOCK` @ `0x029c04 + n*0x20000`; value 1 byte at `name+20`; was `0x01` (locked)
- `USRKEY` @ `0x029d84 + n*0x20000`; header `name[8] | 0x01 | size=0x20 | 0 | value[32]`
  value at `0x029d98 + n*0x20000`
- Factory USRKEY value: `27e16a345d4d53b38428f0f3ac22627938b0470edcfbea5bb296cb8e72ec66c7`

## Patch performed (phase 1)
- Unlock code chosen: `0123456789ABCDEF`
- Written value: `SHA256(code) = 2125b2c332b1113aae9bfc5e9f7e3b4c91d828cb942c2df1eeb02502eccae9e9`
- Method: device-side script `targets/m5lite10/scripts/nvme_write_usrkey.sh`, run as root
  (`uid=0`, AVC bypass). Safety: a no-op write of the existing bytes first proved that
  toybox `dd` (which has `conv` disabled) does not truncate the block device.
- All 7 copies read back OK; `BAD=0`.
- Host diff of pre/post dumps: **exactly 224 bytes changed**, 7 × 32 bytes at
  `0x029d98 + n*0x20000`, all equal to SHA256(code); no other differences.
- Pre-write md5: 81ba130102bdada43041d97585c6e5c2
- Post-write md5: e903e690050e692ce8cd347c8a1ec1da

## Bootloader state after the patch (read-only queries)
- `fastboot oem lock-state info` → `FB LockState: LOCKED`, `USER LockState: LOCKED`
- `fastboot oem get-bootinfo` → `locked`
- `fastboot oem device-info` / `getvar secure|unlocked|serialno` → `Command not allowed`
- Back in Android: `ro.boot.flash.locked=1`, `verifiedbootstate=GREEN`

Expected: USRKEY is the credential checked by `fastboot oem unlock <code>`; the lock
state only changes when that command is run. FBLOCK was left untouched.

## Next step (gated)
`fastboot oem unlock 0123456789ABCDEF` — **factory-resets / wipes userdata** if accepted.
Userdata is NOT backed up (46 GB used at the time of writing). Requires explicit go-ahead.
Fallback if the unlock command rejects the code: set `FBLOCK=0` in all 7 copies with the
same byte-write method, then retry.
