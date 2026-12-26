# Troubleshooting index

- [Ventoy and installer extraction failures](troubleshooting/ventoy-installation-errors.md)
- [Slow boot after Server-to-Desktop conversion](troubleshooting/slow-boot-network-services.md#slow-boot-after-server-to-desktop-conversion)
- [NVIDIA driver and CUDA issues](troubleshooting/nvidia-driver-issues.md)
- [Multi-GPU communication](troubleshooting/multi-gpu-communication.md)

For WebUI check `sudo docker logs open-webui`, `curl -fsS http://127.0.0.1:11434/api/tags` and `ss -ltn`. Saved connection settings may override environment variables. Back up data before replacing containers. Restrict SSH to trusted networks and verify Docker port exposure.
