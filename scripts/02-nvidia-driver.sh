#!/usr/bin/env bash
set -Eeuo pipefail
trap 'echo "ERROR: ${BASH_SOURCE[0]}:$LINENO" >&2' ERR
if nvidia-smi >/dev/null 2>&1; then nvidia-smi; exit 0; fi
sudo apt-get update
sudo apt-get install -y ubuntu-drivers-common
ubuntu-drivers devices
read -rp 'Install Ubuntu recommended NVIDIA driver? [y/N] ' answer
[[ $answer == y || $answer == Y ]] || exit 1
sudo ubuntu-drivers install
echo 'Reboot before running 03. Complete Secure Boot enrollment if prompted.'
