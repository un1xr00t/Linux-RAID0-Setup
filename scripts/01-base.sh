#!/usr/bin/env bash
set -Eeuo pipefail
trap 'echo "ERROR: ${BASH_SOURCE[0]}:$LINENO" >&2' ERR
sudo apt-get update
sudo apt-get install -y curl ca-certificates gpg git git-lfs python3 python3-venv python3-pip build-essential cmake ninja-build pkg-config libcurl4-openssl-dev libssl-dev jq tmux wget unzip nvtop btop lm-sensors fio openssh-server
mkdir -p "$HOME/ai"/{models,projects,logs,benchmarks,venvs}
 git lfs install
