# Troubleshooting

- Installer extraction errors: verify ISO checksum, recreate installation media and try normal USB boot instead of alternative bootloader modes. An overlay filesystem error alone does not establish a failed SSD.
- Slow boot: inspect `systemd-analyze blame`, `systemd-analyze critical-chain`, `networkctl`, `nmcli device status` and `sudo netplan get`. If NetworkManager owns all required interfaces and no service needs networkd readiness, consider disabling `systemd-networkd-wait-online.service` only. Do not disable the actual network service blindly. Re-enable the wait unit if needed.
- Driver issues: inspect `nvidia-smi`, Secure Boot enrollment and kernel logs; reboot after installation.
- Docker GPU issues: rerun `sudo nvidia-ctk runtime configure --runtime=docker`, restart Docker and test `sudo docker run --rm --gpus all ubuntu nvidia-smi`.
- PyTorch CUDA issues: choose a compatible wheel using `TORCH_INDEX_URL` and check Python support. NumPy is installed in the torch environment separately.
- WebUI: check `sudo docker logs open-webui`, `curl -fsS http://127.0.0.1:11434/api/tags`, and `ss -ltn`. Saved connection settings can override environment variables. Back up data before replacing containers.
- SSH: enable only if needed, restrict access to trusted networks and use keys. Docker published ports can bypass some firewall rules; verify actual exposure.

## Slow boot after Server-to-Desktop conversion

A tested conversion showed `systemd-networkd-wait-online.service` waiting approximately 86 seconds during startup, while `NetworkManager-wait-online.service` completed. This can happen when the old Server network readiness configuration remains alongside Desktop networking. The delay was diagnosed; a post-fix boot timing was not recorded.

Inspect the boot and network configuration first:

```bash
systemd-analyze blame
systemd-analyze critical-chain
systemctl status systemd-networkd-wait-online.service NetworkManager-wait-online.service
networkctl
nmcli device status
sudo netplan get
systemctl list-dependencies --reverse network-online.target
```

If NetworkManager manages all required interfaces and no workload requires networkd's readiness check, disable and mask **only** the old wait-online unit:

```bash
sudo systemctl disable systemd-networkd-wait-online.service
sudo systemctl mask systemd-networkd-wait-online.service
sudo reboot
```

Do not disable `systemd-networkd.service` itself or the NetworkManager wait service as part of this fix. The wait unit is not the network daemon. Systems with network mounts, remote storage or services that require connectivity at startup may need the wait unit or a different network configuration. Make changes from a local console if possible.

After reboot, check network connectivity and compare boot timing:

```bash
systemd-analyze time
systemd-analyze blame
nmcli device status
cat /proc/mdstat
```

To reverse the change if necessary:

```bash
sudo systemctl unmask systemd-networkd-wait-online.service
sudo systemctl enable systemd-networkd-wait-online.service
sudo reboot
```
