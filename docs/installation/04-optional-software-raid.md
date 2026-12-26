# 04. Optional software RAID in Ubuntu Server

> **Destructive installation:** back up every selected drive. RAID0 has no redundancy: losing any member loses the entire striped filesystem. RAID1 is not a backup. For valuable datasets, consider redundant storage or separate OS and data disks. No deployment script creates arrays or formats drives.

## A. Choose the layout

Use two or more compatible drives. Equal-sized members simplify planning. RAID1 mirrors data and usable capacity is approximately one member; RAID0 stripes data and capacity is approximately the sum of equal-sized members. Performance depends on workload and hardware.

| Partition on each selected drive | Example size | Role |
|---|---|---|
| EFI system partition (ESP) | Approximately 1 GiB, or installer default | Independent FAT32 boot partition |
| Boot member | 2–4 GiB | RAID1 `/boot` |
| Root member | Remaining equal-sized space | RAID0 `/` or RAID1 for redundancy |

EFI partitions must remain outside mdadm. The boot mirror is separate from root; it cannot recover a failed striped root. If the installer offers no chunk-size control, accept its default; inspect the actual value after installation rather than assuming a specific setting.

## B. Identify and prepare disks

1. In the Server installer choose **Custom storage layout**. The storage screen normally separates available devices and used devices, with a filesystem summary above.
2. Identify each intended physical drive by model and capacity; use serial numbers when needed. Never select the USB installer or unrelated disks.
3. If a target has old partitions, select that disk and use the reformat/delete action only after confirming its identity and backup. Existing arrays or signatures may need removal; do not blindly wipe all disks. Use GPT for UEFI.
4. Select the first target disk and choose **Use as boot device** (wording varies). This normally creates an ESP automatically. Mark each additional intended boot disk using the corresponding boot-device action, if available. Confirm each ESP exists and is not selected for RAID. Do not create a duplicate ESP if the installer already created one.

## C. Create member partitions

For each selected drive:

1. Highlight free space and choose **Add GPT partition** or equivalent.
2. Enter the same boot-member size on every drive, for example 2 GiB. Set format to unformatted/leave unformatted and do not assign a mount point. Save.
3. Highlight remaining free space and create the root member. Use the same size across drives, limited by the smallest available space. Leave unformatted and unmounted. Save.
4. Repeat on every intended member disk. Check that there is one ESP, one boot member and one root member per disk. If the installer reserves extra space, that is acceptable; do not overwrite reserved partitions.

## D. Create RAID1 for /boot

1. Select **Create software RAID (md)** from the available devices section.
2. Give the array a descriptive name such as `boot` if a name field is offered.
3. Select RAID level **1 (mirror)**.
4. Select only the small boot-member partition on each target disk. Do not select whole disks, root members or EFI partitions. Use active members, not spares, for this example.
5. Create the array. Select the new array and choose the edit/format action. Format as ext4 and set mount point `/boot`. If the release requires creating a filesystem partition on the array, follow its supported workflow and confirm the resulting mount point.

## E. Create root RAID

1. Choose **Create software RAID (md)** again and name it `root` if offered.
2. Select RAID level **0 (stripe)** for performance-oriented, replaceable storage, or RAID1 if root redundancy is required.
3. Select only the remaining root-member partitions. Confirm the member count and create the array.
4. Format the resulting root device as ext4 and set mount point `/`.
5. Check the reported capacity: striped root should approximately sum the equal members; mirrored root should approximately match one member. Filesystem overhead and decimal/binary units affect the displayed size.

## F. Review and commit

The filesystem summary should show:

```text
/boot/efi   FAT32 ESP on primary boot disk
/boot       ext4 on RAID1
/           ext4 on RAID0 (or RAID1 if selected)
```

Additional ESPs may be listed as backup boot devices rather than mounted filesystems. Verify that the RAID1 and root arrays use distinct partitions and that no unrelated drive is selected. The installer must recognize a valid boot device and root filesystem before continuing.

Choose **Done** only after checking the summary, then confirm the destructive write prompt. If the installer cannot express this layout, stop and use [the manual fallback](07-manual-raid-installation.md) or standard storage. Do not assume an installer-managed ESP is synchronized indefinitely.

Return to [Server installation, after storage](03-ubuntu-server-installation.md#after-storage). After reboot, verify the arrays before installing Desktop.
