# 03. Ubuntu Server installer walkthrough

This is the recommended starting point for installer-managed software RAID. Screen names and ordering vary by release; the following is a guided walkthrough, not a verbatim transcript of every installer screen.

## Before storage

1. Boot the verified Server ISO in UEFI mode as described in [media preparation](01-preparing-installation-media.md).
2. Select the desired language. If offered an installer update, choose according to your release and network availability; an update is not required by this guide.
3. Select the keyboard layout and test it if needed.
4. Choose the normal Ubuntu Server installation rather than minimized if you want the usual administration tools. Leave third-party driver options at their defaults unless required for installation hardware.
5. Configure networking. Wired DHCP is the simplest option. Confirm an address and route; use static settings only if you know the gateway, prefix and DNS. If the installer cannot reach the network, troubleshoot before relying on online package installation.
6. Leave proxy blank unless your network requires one. Accept the default Ubuntu archive mirror if its connectivity check succeeds, or choose a trusted official mirror.
7. At guided storage, select **Custom storage layout** for RAID. For conventional storage, follow [standard installation](02-standard-ubuntu-installation.md).

## Storage

Follow [the detailed RAID walkthrough](04-optional-software-raid.md). Do not proceed past the destructive confirmation until the mount points, RAID levels and selected disks are correct.

## After storage

1. Confirm the storage changes only after reviewing the final summary. Once committed, existing data on selected disks may be lost.
2. Enter your name, desired hostname, username and password. Use a normal sudo-capable account, not root.
3. Skip optional Ubuntu Pro enrollment if not needed. Enable OpenSSH only if remote administration is required; import a trusted public key if offered.
4. Optional featured snaps are not required for the AI toolkit. Continue without them unless you need a specific package.
5. Wait for installation to complete. If extraction fails, inspect the installer log rather than repeatedly wiping disks; see [Ventoy troubleshooting](../troubleshooting/ventoy-installation-errors.md).
6. Choose reboot when the installer reports completion. Remove the installation media when prompted. Select the installed Ubuntu UEFI boot entry if the firmware returns to the USB.
7. Log in at the console. Run the [post-installation verification](06-post-installation-verification.md) before adding the desktop. If root or boot is mounted incorrectly, stop and resolve storage first.
8. Continue to [Server-to-Desktop conversion](05-server-to-desktop-conversion.md), or keep the machine headless and proceed to [AI deployment](../ai-ml-deployment.md).
