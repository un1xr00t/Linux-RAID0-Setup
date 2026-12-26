# Optional software RAID using Ubuntu Server

**Destructive installation:** back up all selected drives. RAID0 has no redundancy. Prefer RAID1 or separate OS/data storage when availability matters. The installer screens vary by Ubuntu release.

Boot Ubuntu Server in UEFI mode and choose custom storage. Identify drives by model and capacity. Use GPT partitions on each selected drive. A possible performance-oriented layout is an independent FAT32 EFI system partition on each drive (approximately 1 GiB), equal-sized RAID member partitions for `/boot` (2–4 GiB each), and remaining equal-sized partitions for root. Mark the intended boot disks in the installer and create software RAID1 for `/boot`, formatted ext4, and RAID0 for `/`, formatted ext4. Use RAID1 for root instead if redundancy is desired. Confirm the installer summary before writing changes. Do not put EFI partitions into mdadm arrays. If the installer cannot express this layout, use the manual fallback guide or standard storage.

Complete installation, reboot and verify:

```bash
cat /proc/mdstat
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
findmnt /
findmnt /boot
findmnt /boot/efi
sudo mdadm --detail --scan
sudo efibootmgr -v
```

Array numbering can change; use filesystem UUIDs in fstab. Check that boot RAID members are healthy and that EFI boot entries and secondary ESP contents are correct. Separate ESPs are not automatically mirrored by mdadm; maintain and verify fallback copies after bootloader updates. Redundant boot partitions do not protect a striped root array.

For a desktop, install `sudo apt install ubuntu-desktop` after the server boots. See troubleshooting for installer and network wait issues. No deployment script creates or formats RAID arrays.
