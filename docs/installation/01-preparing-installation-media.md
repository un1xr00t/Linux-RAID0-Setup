# 01. Prepare installation media

1. Back up the target drives to independent storage and verify the backup can be read. Disconnect unrelated disks where practical. Record disk models and capacities; identical drives may require serial numbers to distinguish them.
2. Download the x86-64 Ubuntu LTS Server ISO from https://ubuntu.com/download/server. Use Desktop instead only for the conventional installation path. Obtain the matching SHA256SUMS from the release directory and verify the ISO with `sha256sum <ISO filename>` against the official digest. For authenticity, verify the signed checksum file using Ubuntu's documented signing-key procedure.
3. Create a bootable USB with a trusted imaging tool, or install Ventoy from https://www.ventoy.net/ on a spare USB. Installing Ventoy erases the selected USB. Copy the verified ISO onto its data partition and safely eject it.
4. Enter the firmware boot menu and choose the UEFI entry for the USB. Do not select legacy/CSM boot. Keep Secure Boot enabled where supported; follow the media tool's documented enrollment procedure if necessary.
5. With Ventoy, select the Server ISO and choose **Boot in normal mode**. A previous installation failed during extraction in GRUB2 mode and succeeded in normal mode. See [installer troubleshooting](../troubleshooting/ventoy-installation-errors.md).
6. At an installer shell, if available, verify UEFI:

```bash
[ -d /sys/firmware/efi ] && echo UEFI || echo LEGACY
lsblk -d -o NAME,SIZE,MODEL,SERIAL,TRAN
```

Stop if booted in legacy mode or if you cannot identify the target disks. Return to the installer interface after checking. The exact shell shortcut depends on the installer release.

Next: [standard installation](02-standard-ubuntu-installation.md) or [Server installation](03-ubuntu-server-installation.md).
