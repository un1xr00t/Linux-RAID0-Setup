# Standard Ubuntu installation

1. Back up data and obtain an Ubuntu LTS Desktop or Server ISO from the official Ubuntu download site.
2. Boot the installer in UEFI mode. Select the intended disk carefully; disconnect unrelated disks if practical.
3. For standard storage, use the guided installation and create a normal sudo-capable user. For RAID, follow the separate RAID guide instead.
4. Reboot, remove installation media and update packages with `sudo apt update && sudo apt upgrade`.
5. For a Server installation that needs a graphical desktop, run `sudo apt install ubuntu-desktop` and reboot. A headless system can omit the desktop.
6. Verify `lsblk`, `findmnt /` and network connectivity. Continue with the root README scripts.

Check Secure Boot status with `mokutil --sb-state` if available. Complete driver key enrollment if prompted rather than disabling security by default.
