# Recommended multi-drive installation: Ubuntu Server to Desktop

Ubuntu Server's custom storage installer can create Linux software RAID before the operating system is installed. This avoids the manual debootstrap workflow when the Desktop installer cannot handle the desired arrays. RAID is optional; use standard storage if it better suits your workload.

## 1. Prepare and boot the installer

Back up all selected disks. Download an Ubuntu LTS Server ISO and verify its checksum. Boot the USB in UEFI mode. If using Ventoy, select **normal mode** first. In a tested installation, GRUB2 mode reached extraction but failed with an overlay filesystem kernel error and rsync exit code 12. Rebooting and selecting normal mode allowed installation to finish. This is a troubleshooting observation, not proof that GRUB2 mode always fails or that the disks are defective.

Proceed through language, keyboard and network setup. Select the normal Ubuntu Server installation. Configure a network connection if available and proceed to storage configuration.

## 2. Plan storage before committing changes

**Destructive:** the following layout erases the selected drives. Identify them by model and capacity; do not select the installer USB or unrelated disks. RAID0 loses the entire root filesystem if any member fails. RAID1 boot and separate EFI partitions do not protect RAID0 data. Prefer redundant root storage or separate OS/data drives when availability matters.

Choose **Custom storage layout** rather than guided whole-disk installation. Use GPT and matching partitions on each selected drive. Example layout for two or more drives:

| Partition on each drive | Size | Purpose |
| --- | --- | --- |
| EFI system partition | About 1 GiB | Independent FAT32 UEFI boot partition |
| Boot RAID member | 2–4 GiB | RAID1 `/boot` |
| Root RAID member | Remaining equal-sized space | RAID0 `/` or redundant alternative |

## 3. Build arrays in the Server installer

Installer labels and EFI partition sizing vary by release. Work through the storage screen as follows:

1. Select each intended drive and create a GPT partition table if necessary. Mark the first drive as a boot device using **Use as boot device**. Mark additional intended boot drives too if supported. The installer may create the EFI partitions automatically; do not duplicate them. Keep EFI partitions outside mdadm.
2. On each drive create an equal-sized boot member partition and a root member partition. Leave these unformatted and without mount points so they can be selected as RAID members.
3. Choose **Create software RAID (md)**. Select RAID1 and all boot member partitions, not the EFI partitions. Create the array, format it ext4 and mount it at `/boot`.
4. Choose **Create software RAID (md)** again. Select RAID0 and all root member partitions for a performance-oriented layout. Alternatively choose RAID1 if redundancy is needed. Format the resulting array ext4 and mount it at `/`.
5. Verify the storage summary: a primary EFI mount at `/boot/efi`, RAID1 at `/boot`, and the chosen root array at `/`. Additional EFI partitions may be listed as backup boot devices rather than mounted filesystems. Check every selected disk before confirming destructive changes.
6. Complete user creation and remaining installer prompts. SSH is optional; enable it only if needed. Allow installation to finish, reboot and remove the USB when prompted.

If the installer cannot express this layout, do not improvise destructive commands. Use the [manual fallback guide](manual-raid-installation.md) or conventional storage.

## 4. Verify Ubuntu Server before installing Desktop

Log in at the console using the account created during installation. Run:

```bash
cat /proc/mdstat
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
findmnt /
findmnt /boot
findmnt /boot/efi
sudo mdadm --detail --scan
sudo efibootmgr -v
```

Confirm the intended arrays are active and the RAID1 members are healthy. Device names such as `/dev/md0` and `/dev/md1` can change; identify arrays by their level, members and mount points. Use filesystem UUIDs in fstab. Separate ESPs are not automatically mirrored by mdadm; verify boot entries and maintain fallback copies after bootloader updates.

## 5. Convert Ubuntu Server into Ubuntu Desktop

From the working Server installation:

```bash
sudo apt update
sudo apt upgrade
sudo apt install ubuntu-desktop
sudo reboot
```

If prompted for a display manager, select GDM for the standard Ubuntu GNOME desktop. Log in graphically after reboot. The desktop package installation does not require repartitioning or reinstalling Ubuntu; the existing RAID layout remains in place. For headless AI systems, skip the desktop installation.

Recheck `cat /proc/mdstat`, `findmnt /` and network connectivity after reboot.

## 6. Diagnose a long boot after the Desktop installation

See the [network wait troubleshooting procedure](troubleshooting.md#slow-boot-after-server-to-desktop-conversion). A Server-to-Desktop conversion can leave both network wait services present. Disable only the unnecessary wait unit after confirming network ownership and service dependencies.

## 7. Continue with AI deployment

Return to the [main README](../README.md) and follow the NVIDIA driver and numbered deployment scripts. No deployment script formats or partitions disks.
