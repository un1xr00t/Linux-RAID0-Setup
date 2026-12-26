# NVIDIA driver and CUDA troubleshooting

Check `lspci`, `ubuntu-drivers devices`, `mokutil --sb-state`, `nvidia-smi` and `journalctl -k -b`. Install the Ubuntu-recommended compatible driver and reboot; complete Secure Boot key enrollment if prompted. Do not assume a specific driver branch fits every GPU. Avoid mixing distribution packages and standalone driver installers.

If the desktop is blank, try a temporary GRUB text-mode boot by editing the Linux command line to remove `quiet splash` and adding `systemd.unit=multi-user.target` (add `nomodeset` only if necessary). Inspect display-manager and kernel logs. Restore normal boot on the next restart.

If Docker cannot see GPUs, check the host driver first, then `sudo nvidia-ctk runtime configure --runtime=docker` and restart Docker (interrupts containers). Test `sudo docker run --rm --gpus all ubuntu nvidia-smi`.

For PyTorch, select a wheel compatible with the installed Python, GPU architecture and driver. The script supports `TORCH_INDEX_URL`. `nvidia-smi` reports driver CUDA capability, not proof of a native CUDA compiler installation. The CUDA compute script tests each visible GPU individually.
