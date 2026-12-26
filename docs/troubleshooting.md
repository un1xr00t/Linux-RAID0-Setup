# Troubleshooting

- Installer extraction errors: verify ISO checksum, recreate installation media and try normal USB boot instead of alternative bootloader modes. An overlay filesystem error alone does not establish a failed SSD.
- Slow boot: inspect `systemd-analyze blame`, `systemd-analyze critical-chain`, `networkctl`, `nmcli device status` and `sudo netplan get`. If NetworkManager owns all required interfaces and no service needs networkd readiness, consider disabling `systemd-networkd-wait-online.service` only. Do not disable the actual network service blindly. Re-enable the wait unit if needed.
- Driver issues: inspect `nvidia-smi`, Secure Boot enrollment and kernel logs; reboot after installation.
- Docker GPU issues: rerun `sudo nvidia-ctk runtime configure --runtime=docker`, restart Docker and test `sudo docker run --rm --gpus all ubuntu nvidia-smi`.
- PyTorch CUDA issues: choose a compatible wheel using `TORCH_INDEX_URL` and check Python support. NumPy is installed in the torch environment separately.
- WebUI: check `sudo docker logs open-webui`, `curl -fsS http://127.0.0.1:11434/api/tags`, and `ss -ltn`. Saved connection settings can override environment variables. Back up data before replacing containers.
- SSH: enable only if needed, restrict access to trusted networks and use keys. Docker published ports can bypass some firewall rules; verify actual exposure.
