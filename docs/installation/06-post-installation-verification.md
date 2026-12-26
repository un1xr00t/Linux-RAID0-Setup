# 06. Verify the installed system

Run after the first Server boot and again after Desktop conversion. Standard installations can skip mdadm-specific checks.

```bash
cat /etc/os-release
uname -r
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
findmnt /
findmnt /boot
findmnt /boot/efi
df -hT
cat /proc/mdstat
sudo mdadm --detail --scan
sudo efibootmgr -v
cat /etc/fstab
```

On a standard installation `/boot` may be part of root rather than a separate mount. On the RAID layout, verify `/boot` is RAID1 and `/` is the chosen root RAID level. Array numbers can change; identify them by members, level and filesystem UUID, not by assuming `md0` is always boot. Use `sudo mdadm --detail /dev/mdX` with the actual array device. RAID1 should show all intended members active (`U` for each member in `/proc/mdstat`); allow initial synchronization to finish. RAID0 has no degraded recovery mode.

Verify fstab uses stable filesystem UUIDs where appropriate and that the mounted ESP contains Ubuntu EFI files:

```bash
sudo blkid
sudo find /boot/efi/EFI -maxdepth 3 -type f
```

For additional ESPs, inspect the installer-created boot entries and mount each verified secondary ESP read-only at a temporary directory to inspect its EFI contents. Do not mount over the primary ESP or copy files onto an unidentified partition. Separate ESPs are not mdadm mirrors. Maintain fallback copies after bootloader updates using a procedure appropriate to the distribution and Secure Boot configuration. A fallback ESP does not make RAID0 root fault tolerant.

Check connectivity and failed units:

```bash
ip -br address
ip route
getent hosts archive.ubuntu.com
systemctl --failed
systemd-analyze time
```

Investigate unexpected failed units. If the network wait unit is the source of a delay, follow the dedicated troubleshooting chapter. Keep any hardware reports local unless reviewed for identifying information.

Next: [AI deployment](../ai-ml-deployment.md).
