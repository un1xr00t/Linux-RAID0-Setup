# Manual Ubuntu Desktop Install with mdadm RAID0 Root, RAID1 Boot, and Dual EFI

This guide documents a confirmed working path for installing Ubuntu Desktop manually on a multi-disk system using `mdadm`.

It is designed for situations where the normal Ubuntu Desktop installer does not properly detect existing `mdadm` arrays, or where the Ubuntu Server installer is not usable on the target hardware.

The final working layout uses:

```text
/boot/efi  -> EFI System Partition on one disk
/boot      -> mdadm RAID1
/          -> mdadm RAID0
```

A second EFI System Partition is also created and copied once so the system has a fallback boot path on both drives.

> **Warning**
>
> RAID0 provides performance and combined capacity, but it does not provide redundancy.
> If either disk in the RAID0 array fails, the root filesystem is lost.
>
> Back up anything important.

---

## Final Layout

This guide assumes two target disks:

```text
/dev/nvme0n1
/dev/nvme1n1
```

Replace these with your actual disk names.

The final partition layout:

```text
/dev/nvme0n1p1  1G    EFI System Partition
/dev/nvme0n1p2  4G    Linux RAID member for /boot
/dev/nvme0n1p3  rest  Linux RAID member for /

/dev/nvme1n1p1  1G    EFI System Partition backup
/dev/nvme1n1p2  4G    Linux RAID member for /boot
/dev/nvme1n1p3  rest  Linux RAID member for /
```

The final mdadm layout:

```text
/dev/md0  RAID1  /boot
/dev/md1  RAID0  /
```

---

## Why Manual Install?

In the confirmed working setup, the Ubuntu Desktop installer showed the NVMe drives as empty free space even though the arrays were correctly visible from the live terminal.

The Ubuntu Server installer also was not usable because it hung before reaching a usable TTY.

The working solution was:

```text
Ubuntu Desktop live environment
Manual disk partitioning
Manual mdadm array creation
Manual debootstrap install
Manual chroot configuration
Manual GRUB UEFI installation
Fallback EFI boot path
EFI copy to second disk
```

---

## 1. Boot Ubuntu Desktop Live USB in UEFI Mode

Boot from an Ubuntu Desktop live USB.

Open a terminal and become root:

```bash
sudo -i
```

Verify the system was booted in UEFI mode:

```bash
[ -d /sys/firmware/efi ] && echo "UEFI BOOTED" || echo "LEGACY BOOTED"
```

You want:

```text
UEFI BOOTED
```

If it says legacy booted, stop and reboot the USB in UEFI mode.

---

## 2. Identify the Target Disks

Run:

```bash
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS,MODEL
```

Confirm the disks you want to install Ubuntu onto.

This guide uses:

```text
/dev/nvme0n1
/dev/nvme1n1
```

Do not wipe the USB installer disk.

---

## 3. Wipe the Target Disks

> **Destructive step**
>
> This destroys data on the selected disks.

```bash
wipefs -a /dev/nvme0n1
wipefs -a /dev/nvme1n1

sgdisk --zap-all /dev/nvme0n1
sgdisk --zap-all /dev/nvme1n1
```

---

## 4. Create Partitions

Create matching partitions on both disks:

```bash
sgdisk -n1:1M:+1G -t1:EF00 -c1:"EFI System" /dev/nvme0n1
sgdisk -n2:0:+4G -t2:FD00 -c2:"Linux RAID Boot" /dev/nvme0n1
sgdisk -n3:0:0 -t3:FD00 -c3:"Linux RAID Root" /dev/nvme0n1

sgdisk -n1:1M:+1G -t1:EF00 -c1:"EFI System" /dev/nvme1n1
sgdisk -n2:0:+4G -t2:FD00 -c2:"Linux RAID Boot" /dev/nvme1n1
sgdisk -n3:0:0 -t3:FD00 -c3:"Linux RAID Root" /dev/nvme1n1
```

Refresh the partition table:

```bash
partprobe
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
```

---

## 5. Format EFI Partitions

```bash
mkfs.vfat -F32 -n EFI1 /dev/nvme0n1p1
mkfs.vfat -F32 -n EFI2 /dev/nvme1n1p1
```

---

## 6. Install Required Tools in the Live Session

```bash
apt update
apt install -y debootstrap mdadm grub-efi-amd64 shim-signed efibootmgr
```

---

## 7. Create mdadm Arrays

Create `/boot` as RAID1:

```bash
mdadm --create /dev/md0 \
  --level=1 \
  --raid-devices=2 \
  --metadata=1.0 \
  --name=ubuntu_boot \
  /dev/nvme0n1p2 /dev/nvme1n1p2
```

Create `/` as RAID0:

```bash
mdadm --create /dev/md1 \
  --level=0 \
  --raid-devices=2 \
  --chunk=512K \
  --name=ubuntu_root \
  /dev/nvme0n1p3 /dev/nvme1n1p3
```

Check the arrays:

```bash
cat /proc/mdstat
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
```

Expected result:

```text
md0  RAID1  around 4G
md1  RAID0  combined size of both root partitions
```

---

## 8. Format mdadm Arrays

```bash
mkfs.ext4 -L boot /dev/md0
mkfs.ext4 -L root /dev/md1
```

---

## 9. Mount the New System

```bash
mount /dev/md1 /mnt
mkdir -p /mnt/boot
mount /dev/md0 /mnt/boot
mkdir -p /mnt/boot/efi
mount /dev/nvme0n1p1 /mnt/boot/efi
```

Verify:

```bash
findmnt /mnt
findmnt /mnt/boot
findmnt /mnt/boot/efi
```

Expected:

```text
/mnt           /dev/md1
/mnt/boot      /dev/md0
/mnt/boot/efi  /dev/nvme0n1p1
```

---

## 10. Bootstrap Ubuntu

Set the Ubuntu codename from the live environment:

```bash
CODENAME=$(lsb_release -cs)
echo "$CODENAME"
```

Install the base Ubuntu system:

```bash
debootstrap --arch=amd64 "$CODENAME" /mnt http://archive.ubuntu.com/ubuntu/
```

---

## 11. Prepare the chroot

```bash
mount --bind /dev /mnt/dev
mount --bind /dev/pts /mnt/dev/pts
mount --bind /proc /mnt/proc
mount --bind /sys /mnt/sys
mount --bind /run /mnt/run
cp /etc/resolv.conf /mnt/etc/resolv.conf
```

Enter the new system:

```bash
chroot /mnt /bin/bash
```

You are now root inside the new install.

---

## 12. Configure apt Sources

Inside the chroot:

```bash
CODENAME=$(grep VERSION_CODENAME /etc/os-release | cut -d= -f2)

cat > /etc/apt/sources.list <<EOF
deb http://archive.ubuntu.com/ubuntu $CODENAME main restricted universe multiverse
deb http://archive.ubuntu.com/ubuntu $CODENAME-updates main restricted universe multiverse
deb http://security.ubuntu.com/ubuntu $CODENAME-security main restricted universe multiverse
EOF

apt update
```

---

## 13. Install Kernel, Desktop, RAID Support, and Bootloader

Inside the chroot:

```bash
apt install -y \
  linux-generic \
  ubuntu-desktop \
  mdadm \
  grub-efi-amd64 \
  shim-signed \
  efibootmgr \
  sudo \
  network-manager \
  nano
```

---

## 14. Set Hostname

Replace `ubuntu-mdadm` with the hostname you want:

```bash
echo "ubuntu-mdadm" > /etc/hostname

cat > /etc/hosts <<EOF
127.0.0.1 localhost
127.0.1.1 ubuntu-mdadm

::1 localhost ip6-localhost ip6-loopback
ff02::1 ip6-allnodes
ff02::2 ip6-allrouters
EOF
```

---

## 15. Create a User

Replace `aiuser` with your desired username:

```bash
adduser aiuser
usermod -aG sudo aiuser
```

---

## 16. Create fstab

Inside the chroot:

```bash
ROOT_UUID=$(blkid -s UUID -o value /dev/md1)
BOOT_UUID=$(blkid -s UUID -o value /dev/md0)
EFI_UUID=$(blkid -s UUID -o value /dev/nvme0n1p1)

cat > /etc/fstab <<EOF
UUID=$ROOT_UUID / ext4 defaults,noatime 0 1
UUID=$BOOT_UUID /boot ext4 defaults,noatime 0 2
UUID=$EFI_UUID /boot/efi vfat umask=0077 0 1
EOF

cat /etc/fstab
```

Example result:

```text
UUID=<md1-uuid> / ext4 defaults,noatime 0 1
UUID=<md0-uuid> /boot ext4 defaults,noatime 0 2
UUID=<efi-uuid> /boot/efi vfat umask=0077 0 1
```

---

## 17. Save mdadm Configuration

Inside the chroot:

```bash
mkdir -p /etc/mdadm
mdadm --detail --scan > /etc/mdadm/mdadm.conf
cat /etc/mdadm/mdadm.conf
```

Example result:

```text
ARRAY /dev/md0 metadata=1.0 UUID=<md0-array-uuid>
ARRAY /dev/md1 metadata=1.2 UUID=<md1-array-uuid>
```

Rebuild initramfs:

```bash
update-initramfs -u -k all
```

---

## 18. Install GRUB for UEFI

Inside the chroot:

```bash
grub-install \
  --target=x86_64-efi \
  --efi-directory=/boot/efi \
  --bootloader-id=ubuntu \
  --recheck
```

Update GRUB:

```bash
update-grub
```

Verify EFI files exist:

```bash
find /boot/efi/EFI -type f
```

Expected files include:

```text
/boot/efi/EFI/ubuntu/shimx64.efi
/boot/efi/EFI/ubuntu/grubx64.efi
/boot/efi/EFI/ubuntu/grub.cfg
```

---

## 19. Create Fallback EFI Boot Path

This helps if the motherboard firmware does not preserve the normal Ubuntu NVRAM boot entry.

Inside the chroot:

```bash
mkdir -p /boot/efi/EFI/BOOT
cp /boot/efi/EFI/ubuntu/shimx64.efi /boot/efi/EFI/BOOT/BOOTX64.EFI
cp /boot/efi/EFI/ubuntu/grubx64.efi /boot/efi/EFI/BOOT/grubx64.efi
```

Verify:

```bash
find /boot/efi/EFI -type f
```

Expected fallback files:

```text
/boot/efi/EFI/BOOT/BOOTX64.EFI
/boot/efi/EFI/BOOT/grubx64.efi
```

---

## 20. Copy EFI to the Second Disk

This is a one-time copy, not automatic synchronization. Refresh and verify the secondary ESP after bootloader updates. A fallback ESP cannot recover a failed RAID0 root.

Inside the chroot:

```bash
mkdir -p /boot/efi2
mount /dev/nvme1n1p1 /boot/efi2
cp -a /boot/efi/* /boot/efi2/
umount /boot/efi2
rmdir /boot/efi2
```

Check boot entries:

```bash
efibootmgr -v
```

Expected:

```text
Boot####* ubuntu ... File(\EFI\ubuntu\shimx64.efi)
```

---

## 21. Exit and Reboot

```bash
exit
umount -R /mnt
reboot
```

Remove the USB installer when prompted.

If the firmware boot menu does not show Ubuntu, try the UEFI boot option for either system disk. The fallback path should allow the system to boot using:

```text
EFI/BOOT/BOOTX64.EFI
```

---

## 22. First Boot Verification

After booting into the installed system:

```bash
cat /proc/mdstat
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
findmnt /
findmnt /boot
findmnt /boot/efi
cat /etc/fstab
cat /etc/mdadm/mdadm.conf
```

Expected:

```text
/          -> /dev/md1  RAID0 ext4
/boot      -> /dev/md0  RAID1 ext4
/boot/efi  -> EFI partition
```

---

## 23. Post-Install Updates

After the first successful boot into the installed system, update everything:

```bash
sudo apt update
sudo apt full-upgrade -y
sudo apt autoremove -y
```

Reboot after major updates:

```bash
sudo reboot
```

After reboot, confirm the RAID arrays still assembled correctly:

```bash
cat /proc/mdstat
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
findmnt /
findmnt /boot
findmnt /boot/efi
```

Expected:

```text
/          -> /dev/md1
/boot      -> /dev/md0
/boot/efi  -> EFI partition
```

---

## 24. Install NVIDIA Drivers

For systems with NVIDIA GPUs, first check what Ubuntu recommends:

```bash
ubuntu-drivers devices
```

Install the recommended NVIDIA driver automatically:

```bash
sudo ubuntu-drivers autoinstall
sudo reboot
```

After reboot, verify the driver is loaded:

```bash
nvidia-smi
```

A successful result should show the installed NVIDIA driver version, CUDA version, and detected GPU or GPUs.

For multi-GPU systems, also check:

```bash
nvidia-smi -L
nvidia-smi topo -m
```

Example successful multi-GPU output:

```text
GPU 0: NVIDIA GPU
GPU 1: NVIDIA GPU
```

Example topology output showing NVLink between two GPUs:

```text
        GPU0    GPU1    CPU Affinity    NUMA Affinity
GPU0     X      NV4     <CPU range>            0
GPU1    NV4      X      <CPU range>            0
```

In the topology output, `NV4` means the GPUs are connected through a bonded set of 4 NVLinks. If your system does not have NVLink, you may instead see values like `PHB`, `PXB`, `PIX`, `NODE`, or `SYS`.

If the system reaches GRUB but gets stuck at a blank or gray screen after choosing Ubuntu, try a temporary text-mode boot:

1. At the GRUB menu, highlight Ubuntu.
2. Press `e`.
3. Find the line that starts with `linux`.
4. Remove `quiet splash`.
5. Add:

```text
nomodeset systemd.unit=multi-user.target
```

6. Press `Ctrl + X` or `F10` to boot.

Once logged in, reinstall or repair the desktop and NVIDIA stack:

```bash
sudo apt update
sudo apt install -y ubuntu-desktop gdm3 network-manager linux-generic
sudo ubuntu-drivers autoinstall
sudo reboot
```

If needed, disable Wayland for GDM:

```bash
sudo nano /etc/gdm3/custom.conf
```

Make sure this exists under `[daemon]`:

```ini
WaylandEnable=false
```

Then reboot:

```bash
sudo reboot
```

---

## 25. Install Common Desktop Software

Install the normal desktop utilities and tools:

```bash
sudo apt install -y \
  curl wget git vim nano htop btop tree unzip zip p7zip-full \
  build-essential dkms linux-headers-$(uname -r) \
  gnome-tweaks gnome-shell-extension-manager \
  flatpak gnome-software-plugin-flatpak \
  vlc gparted timeshift openssh-server ufw \
  python3 python3-pip python3-venv pipx \
  nodejs npm jq ripgrep fd-find tmux \
  nvtop
```

Check Firefox:

```bash
firefox --version
```

If Firefox is missing:

```bash
sudo snap install firefox
```

Enable Flathub:

```bash
sudo flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
```

Install common desktop apps from Flathub:

```bash
flatpak install -y flathub \
  com.visualstudio.code \
  com.discordapp.Discord \
  org.mozilla.Thunderbird \
  com.obsproject.Studio \
  org.gimp.GIMP
```

Optional GPU monitoring:

```bash
nvtop
```

---

## 26. Enable SSH and Basic Firewall

Enable SSH:

```bash
sudo systemctl enable --now ssh
```

Allow SSH through UFW:

```bash
sudo ufw allow OpenSSH
```

Enable UFW:

```bash
sudo ufw enable
sudo ufw status verbose
```

---

## 27. Useful Verification Commands

After updates, NVIDIA drivers, and software installs, these commands are useful for confirming the system is healthy:

```bash
nvidia-smi
cat /proc/mdstat
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
findmnt /
findmnt /boot
findmnt /boot/efi
cat /etc/fstab
cat /etc/mdadm/mdadm.conf
sudo efibootmgr -v
sudo find /boot/efi/EFI -type f
```

For NVIDIA systems:

```bash
nvidia-smi -L
nvidia-smi topo -m
```

---

## 28. Save Proof of the Final Install

```bash
mkdir -p ~/install-proof

{
  echo "===== MDADM STATUS ====="
  cat /proc/mdstat

  echo
  echo "===== LSBLK ====="
  lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS

  echo
  echo "===== FINDMNT ROOT ====="
  findmnt /

  echo
  echo "===== FINDMNT BOOT ====="
  findmnt /boot

  echo
  echo "===== FINDMNT EFI ====="
  findmnt /boot/efi

  echo
  echo "===== FSTAB ====="
  cat /etc/fstab

  echo
  echo "===== MDADM CONF ====="
  cat /etc/mdadm/mdadm.conf

  echo
  echo "===== EFI FILES ====="
  sudo find /boot/efi/EFI -type f

  echo
  echo "===== BOOT ENTRIES ====="
  sudo efibootmgr -v
} | tee ~/install-proof/mdadm-ubuntu-proof.txt
```

If NVIDIA is installed, add:

```bash
nvidia-smi | tee ~/install-proof/nvidia-smi.txt
nvidia-smi -L | tee ~/install-proof/nvidia-gpus.txt
nvidia-smi topo -m | tee ~/install-proof/nvidia-topology.txt
```

---

## Confirmed Working Result

The confirmed working install used:

```text
Ubuntu Desktop live USB
Manual mdadm setup
RAID1 /boot
RAID0 /
Manual debootstrap install
Manual chroot configuration
mdadm.conf saved
initramfs rebuilt
GRUB installed to UEFI
fallback BOOTX64.EFI created
EFI files mirrored to second disk
Ubuntu Desktop booted successfully
RAID arrays assembled correctly after reboot
```

The final mounted layout looked like:

```text
/          /dev/md1       ext4
/boot      /dev/md0       ext4
/boot/efi  EFI partition  vfat
```
