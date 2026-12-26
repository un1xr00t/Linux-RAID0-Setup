# 02. Standard Ubuntu installation (no RAID)

Choose this path for a single drive, separate OS and data drives, or whenever software RAID is unnecessary. A graphical Desktop ISO is the shortest route to a GUI; Server is useful for headless deployments.

1. Follow [media preparation](01-preparing-installation-media.md).
2. Start the installer, choose language, keyboard and network settings. Choose the normal installation option.
3. Select guided storage on the intended OS disk. An erase-disk option destroys existing data. Review the selected disk and partitions before confirming. If using encryption, retain recovery credentials and consider unattended reboot requirements.
4. Create a normal user with administrative privileges, a unique hostname and a strong password. On Server, optionally install OpenSSH; prefer public-key authentication. Do not expose SSH to the internet by default.
5. Finish installation, reboot, and remove the USB when prompted. Log in and verify the root filesystem and connectivity.

```bash
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
findmnt /
findmnt /boot/efi
sudo apt update
sudo apt upgrade
```

If a separate data disk is desired, configure it independently after installation; do not format any disk containing data. Use persistent UUID-based mounts and verify permissions for the intended service account. The deployment scripts do not create or mount data partitions.

For Server with a GUI, follow [desktop conversion](05-server-to-desktop-conversion.md). Otherwise proceed to [verification](06-post-installation-verification.md).
