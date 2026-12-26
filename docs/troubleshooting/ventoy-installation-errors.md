# Ventoy and installer extraction failures

A tested Ubuntu Server installation booted through Ventoy GRUB2 mode, reached filesystem extraction, then encountered an overlay filesystem kernel Oops involving `ovl_iterate_merged` and rsync exit code 12. The arrays were active and the inspected kernel log did not show explicit disk I/O errors. Rebooting the same installer in Ventoy normal mode allowed installation to complete. This does not establish the root cause or guarantee that normal mode fixes every failure.

1. Record the exact error and installer stage. If available, open an installer shell and inspect:

```bash
cat /proc/mdstat
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
sudo dmesg -T | tail -n 100
sudo journalctl -b -p warning --no-pager
sudo ls /var/log/installer
```

Installer log filenames vary; inspect available Subiquity and curtin logs. Avoid sharing logs without redacting identifiers.

2. If the error resembles the above and you used GRUB2 mode, reboot, select the same verified ISO and choose normal mode. Recheck the storage summary before retrying; a failed installation may have left partitions or arrays behind. Reformat only intended target disks after confirming backups.
3. If the problem persists, verify the ISO checksum, recreate the USB or use a direct-written installer instead of Ventoy. Try a different USB port or drive.
4. If logs show NVMe resets, media errors or repeated I/O failures, investigate storage and hardware rather than assuming the boot mode is responsible. Persistent kernel errors may warrant memory testing or a different supported installer release.
5. If the Server installer remains unusable, consider conventional storage or the [manual fallback](../installation/07-manual-raid-installation.md).
