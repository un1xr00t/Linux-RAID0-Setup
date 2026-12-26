# 05. Convert Ubuntu Server into Ubuntu Desktop

This is an in-place package installation, not a second OS installation. The existing root, boot and EFI filesystems remain in use. A headless AI server can skip this chapter.

## 1. Confirm the server boots and has network access

Log in locally with the user created during installation. Verify storage using [chapter 06](06-post-installation-verification.md), then check connectivity:

```bash
ip -br address
ip route
getent hosts archive.ubuntu.com
sudo apt update
```

Resolve network or repository errors before continuing. Ensure enough free space with `df -h /`.

## 2. Update and install the desktop

```bash
sudo apt upgrade
sudo apt install ubuntu-desktop
```

Review the package transaction and confirm it. The full desktop metapackage installs GNOME, a display manager and desktop networking components. It can take time and requires internet access. If prompted to select a display manager, choose `gdm3` for the standard Ubuntu GNOME desktop. Do not repartition or launch the Desktop ISO.

If APT was interrupted, inspect the error first; for an interrupted package configuration, `sudo dpkg --configure -a` and `sudo apt --fix-broken install` may help. Do not ignore failed package installation.

## 3. Enable graphical startup if necessary

```bash
systemctl get-default
systemctl status display-manager --no-pager
```

If the default is still `multi-user.target` and you want graphical login on boot:

```bash
sudo systemctl set-default graphical.target
```

Reboot:

```bash
sudo reboot
```

Log in using the existing account. Open a terminal in the desktop and check:

```bash
systemctl get-default
systemctl is-active display-manager
cat /proc/mdstat
findmnt /
findmnt /boot
findmnt /boot/efi
nmcli device status
```

If a graphical login does not appear, switch to a text console (often Ctrl+Alt+F3), inspect `journalctl -b -u display-manager` and check the [driver troubleshooting](../troubleshooting/nvidia-driver-issues.md). Do not reinstall the OS solely because the GUI failed to start.

## 4. Diagnose slow boot before continuing

A Server-to-Desktop conversion may leave both network wait services installed. In the tested workflow, the networkd wait unit delayed boot by approximately 86 seconds. See the [complete diagnosis, conditional disable/mask procedure and rollback](../troubleshooting/slow-boot-network-services.md#slow-boot-after-server-to-desktop-conversion). Do not disable networking itself.

Next: [final verification](06-post-installation-verification.md), then [AI deployment](../ai-ml-deployment.md).
