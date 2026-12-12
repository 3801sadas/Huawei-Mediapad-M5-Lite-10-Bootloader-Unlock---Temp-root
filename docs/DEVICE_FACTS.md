# Device facts — MediaPad M5 Lite 10 (BAH2-W19)

- Model: BAH2-W19
- Build: 8.0.0.213 (OCEC636)
- EMUI: 8.0.0 / Android 8.0.0
- SoC: Kirin 659 (hi6250)
- Security patch: 2019-07-05
- Kernel: 4.4.23+ (android@localhost #1, Fri Jul 19 2019)
- Serial: J5JNU18917103668
- Stock firmware path: C:\d\root\huawei
- Downgrade: not required (already 8.0)
- CVE-2019-2215 basis: kernel 4.4.23 (matches ANE study)
- Kernel image: `targets/m5lite10/kernel_image.raw` — decompressed stock Image (no section compression)
- Ramdisk image: C:\d\root\huawei\UPDATEAPP\UPDATE.APP\RAMDISK.img (Android! ramdisk; no symbols)
- Fastboot: locked (getvar disallowed)
- Radare2 analysis: string "avc:  %s" at file offset 0x01132268; XREFs from fcn.0031f4d8 at 0x31f698 and 0x31f774. No direct avc_cache/fair_sched_class symbols (stripped).
- **CVE-2019-2215 constants — authoritative, recovered from the device's own `kernel_image.raw`
  via `vmlinux-to-elf` (kallsyms reconstruction), NOT from a recompiled kernel:**
  - avc_cache: 0xffffff8009fd8c40
  - fair_sched_class: 0xffffff8008da8408
  - offset (avc_cache − fair_sched_class): **0x1230838**
  - KERNEL_BASE: 0xffffff8008080000
  - (For reference, ANE value: 0x134c838)
  - Superseded values (wrong): 0xacb8c0 / avc_cache 0xffffff80093d3f70 came from a
    config-modified rebuild; disabling 375 drivers shifted `.data`→`.bss` layout.
- **Struct offsets verified against the device kernel by disassembly:**
  - `task_struct.cred` = **0x610** (`get_task_cred`: `ldr x19,[x0,#1552]`)
  - `task_struct.seccomp` = 0x6b8 (`__secure_computing`: `ldr w2,[x3,#1720]`)
  - `task_struct.sched_class` = 0x88 (`check_preempt_curr`: `ldr x4,[x1,#136]`)
  - `cred.security` = 0x78 (`selinux_cred_free`: `ldr x2,[x0,#120]`)
  - (A rebuilt-kernel check gave cred=0x618 — also config-shifted; use 0x610.)
- **AVC structure offsets verified against the device kernel:**
  - `avc_lookup` loads `avc_cache` from `0xffffff8009fd8c40` (adrp 0xffffff8009fd8000 + 0xc40) — confirms the recovered address.
  - hash mask `and w2, w2, #0x1ff` → 512 slots (`AVC_CACHE_SLOTS`).
  - `sub x3, x3, #0x28` → `avc_node.list` at offset 40 (`AVC_NODE_LIST_OFFSET`).
  - `avc_entry`: ssid @0, tsid @4, tclass @8 (u16), `avd` @12 → `AVC_ENTRY_AVD_OFFSET`=12, `allowed` @0 (`AV_DECISION_ALLOWED_OFFSET`).
- **CVE-2019-2215 root: SUCCESS on BAH2-W19 (2026-12-11).** Patched binary
  `unlock/cve-2019-2215_bah2_w19`; first run after reboot gave `uid=0`, all caps,
  and the AVC-cache bypass made `/dev/block/mmcblk0p30` readable under `Enforcing`
  (`shell:s0`). Full log: `logs/cve_root_run_20261211.txt`. KASLR slide this boot:
  0x1072200000 → avc_cache 0xffffff907c1d8c40. Root exists only inside the spawned
  shell; adb returns to shell after exit. Use a fresh boot per attempt.
- Partition layout (from stock UPDATE.APP GPT, build 2019.08.16, ver 11.43.47):
  - Full table: `logs/partitions_gpt.txt` (57 partitions, disk GUID f9f21fff-a8d4-5f0e-9746-594869aec34e)
  - Key entries: kernel (LBA 901120), ramdisk (950272), recovery_ramdisk (983040),
    dts (1081344), dto (1138688), vbmeta (1384448), system (2097152),
    vendor (10321920), product (11927552), userdata (12320768); bootfail_info (1998848),
    misc (507904), oeminfo (32768), frp (2560), nvme (20480), fastboot (4096).
- Framebuffer / panel (verified on live device, non-root):
  - Native panel: 1920x1200 (10.1", 16:10). `wm size` reports 1200x1920 (portrait default);
    SurfaceFlinger logical/physical frame = 1920x1200 (landscape).
  - Density: 320 dpi (`ro.sf.lcd_density=320`, `hw.lcd.density=480` scale 800).
  - Panel orientation: `ro.panel.hw_orientation=90`.
  - Refresh: 60 Hz; mode id 1 = 1200x1920 (portrait) / 1920x1200 landscape.
  - Panel family in stock kernel: `*_10p1_1200p` (inx/boe nt51021h, inx/boe ft8201); hisifb.
  - `/sys/class/graphics/fb0/panel_info`: blmax:10000,blmin:69,lcdtype:LCD,...
- Boot state (live device): `ro.boot.verifiedbootstate=GREEN` (locked/verified boot),
  `ro.debuggable=0` (user build), SELinux `Enforcing`, `kptr_restrict` zeroes kallsyms.
- Non-root access limits (verified): block devices are `brw------- root:root`
  (`dd if=/dev/block/mmcblk0p30` -> Permission denied); `/proc/kallsyms` addresses zero.
  UPDATE.APP `KERNEL` section body is encrypted (no gzip/ANDROID!/ARM magic).
  => stock-kernel read/sha256 requires root; usable stock reference is `kernel_image.raw`.
- OEM unlock: `ro.oem_unlock_supported=1`, `sys.oem_unlock_allowed=1`,
  `ro.userlock=locked`, `ro.boot.flash.locked=1`, `ro.boot.oemmode=user`.
  (OEM-unlock toggle is supported and currently allowed; flash still locked.)
- Partition name -> block device (live, non-root): `logs/partitions_byname.txt`
  (e.g. kernel=mmcblk0p30, ramdisk=p31, recovery_ramdisk=p32, dts=p34, dto=p35,
  vbmeta=p41, bootfail_info=p48, misc=p20, oeminfo=p8, frp=p4, nvme=p7, fastboot=p5,
  system=p52, vendor=p55, product=p56, userdata=p57).
