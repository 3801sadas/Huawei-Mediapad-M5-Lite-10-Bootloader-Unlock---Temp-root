#!/system/bin/sh
D=/data/local/tmp/dump
mkdir -p $D
dd if=/dev/block/bootdevice/by-name/vrl of=$D/vrl.img bs=1048576
dd if=/dev/block/bootdevice/by-name/vrl_backup of=$D/vrl_backup.img bs=1048576
dd if=/dev/block/bootdevice/by-name/fw_lpm3 of=$D/fw_lpm3.img bs=1048576
dd if=/dev/block/bootdevice/by-name/frp of=$D/frp.img bs=1048576
dd if=/dev/block/bootdevice/by-name/fastboot of=$D/fastboot.img bs=1048576
dd if=/dev/block/bootdevice/by-name/modemnvm_factory of=$D/modemnvm_factory.img bs=1048576
dd if=/dev/block/bootdevice/by-name/nvme of=$D/nvme.img bs=1048576
dd if=/dev/block/bootdevice/by-name/oeminfo of=$D/oeminfo.img bs=1048576
dd if=/dev/block/bootdevice/by-name/reserved3 of=$D/reserved3.img bs=1048576
dd if=/dev/block/bootdevice/by-name/modemnvm_backup of=$D/modemnvm_backup.img bs=1048576
dd if=/dev/block/bootdevice/by-name/modemnvm_img of=$D/modemnvm_img.img bs=1048576
dd if=/dev/block/bootdevice/by-name/modemnvm_system of=$D/modemnvm_system.img bs=1048576
dd if=/dev/block/bootdevice/by-name/secure_storage of=$D/secure_storage.img bs=1048576
dd if=/dev/block/bootdevice/by-name/reserved4 of=$D/reserved4.img bs=1048576
dd if=/dev/block/bootdevice/by-name/reserved5 of=$D/reserved5.img bs=1048576
dd if=/dev/block/bootdevice/by-name/persist of=$D/persist.img bs=1048576
dd if=/dev/block/bootdevice/by-name/modem_secure of=$D/modem_secure.img bs=1048576
dd if=/dev/block/bootdevice/by-name/modem_om of=$D/modem_om.img bs=1048576
dd if=/dev/block/bootdevice/by-name/splash2 of=$D/splash2.img bs=1048576
dd if=/dev/block/bootdevice/by-name/misc of=$D/misc.img bs=1048576
dd if=/dev/block/bootdevice/by-name/modemnvm_update of=$D/modemnvm_update.img bs=1048576
dd if=/dev/block/bootdevice/by-name/reserved2 of=$D/reserved2.img bs=1048576
dd if=/dev/block/bootdevice/by-name/teeos of=$D/teeos.img bs=1048576
dd if=/dev/block/bootdevice/by-name/trustfirmware of=$D/trustfirmware.img bs=1048576
dd if=/dev/block/bootdevice/by-name/sensorhub of=$D/sensorhub.img bs=1048576
dd if=/dev/block/bootdevice/by-name/fw_hifi of=$D/fw_hifi.img bs=1048576
dd if=/dev/block/bootdevice/by-name/erecovery_kernel of=$D/erecovery_kernel.img bs=1048576
dd if=/dev/block/bootdevice/by-name/erecovery_ramdisk of=$D/erecovery_ramdisk.img bs=1048576
dd if=/dev/block/bootdevice/by-name/erecovery_vendor of=$D/erecovery_vendor.img bs=1048576
dd if=/dev/block/bootdevice/by-name/kernel of=$D/kernel.img bs=1048576
dd if=/dev/block/bootdevice/by-name/ramdisk of=$D/ramdisk.img bs=1048576
dd if=/dev/block/bootdevice/by-name/recovery_ramdisk of=$D/recovery_ramdisk.img bs=1048576
dd if=/dev/block/bootdevice/by-name/recovery_vendor of=$D/recovery_vendor.img bs=1048576
dd if=/dev/block/bootdevice/by-name/dts of=$D/dts.img bs=1048576
dd if=/dev/block/bootdevice/by-name/dto of=$D/dto.img bs=1048576
dd if=/dev/block/bootdevice/by-name/modem_fw of=$D/modem_fw.img bs=1048576
dd if=/dev/block/bootdevice/by-name/recovery_vbmeta of=$D/recovery_vbmeta.img bs=1048576
dd if=/dev/block/bootdevice/by-name/erecovery_vbmeta of=$D/erecovery_vbmeta.img bs=1048576
dd if=/dev/block/bootdevice/by-name/reserved8 of=$D/reserved8.img bs=1048576
dd if=/dev/block/bootdevice/by-name/dfx of=$D/dfx.img bs=1048576
dd if=/dev/block/bootdevice/by-name/vbmeta of=$D/vbmeta.img bs=1048576
dd if=/dev/block/bootdevice/by-name/odm of=$D/odm.img bs=1048576
dd if=/dev/block/bootdevice/by-name/hisitest0 of=$D/hisitest0.img bs=1048576
dd if=/dev/block/bootdevice/by-name/hisitest1 of=$D/hisitest1.img bs=1048576
dd if=/dev/block/bootdevice/by-name/hisitest2 of=$D/hisitest2.img bs=1048576
dd if=/dev/block/bootdevice/by-name/patch of=$D/patch.img bs=1048576
dd if=/dev/block/bootdevice/by-name/bootfail_info of=$D/bootfail_info.img bs=1048576
dd if=/dev/block/bootdevice/by-name/rrecord of=$D/rrecord.img bs=1048576
dd if=/dev/block/bootdevice/by-name/reserved9 of=$D/reserved9.img bs=1048576
dd if=/dev/block/bootdevice/by-name/preload of=$D/preload.img bs=1048576
dd if=/dev/block/bootdevice/by-name/system of=$D/system.img bs=1048576
dd if=/dev/block/bootdevice/by-name/cust of=$D/cust.img bs=1048576
dd if=/dev/block/bootdevice/by-name/version of=$D/version.img bs=1048576
dd if=/dev/block/bootdevice/by-name/vendor of=$D/vendor.img bs=1048576
dd if=/dev/block/bootdevice/by-name/product of=$D/product.img bs=1048576
dd if=/dev/block/mmcblk0 of=$D/gpt_head.bin bs=512 count=34
chmod 644 $D/*
echo DUMP_DONE
