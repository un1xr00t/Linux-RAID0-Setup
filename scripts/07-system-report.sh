#!/usr/bin/env bash
set -Eeuo pipefail
trap 'echo "ERROR: ${BASH_SOURCE[0]}:$LINENO" >&2' ERR
mkdir -p "$HOME/ai/logs"
report="$HOME/ai/logs/system-report-$(date +%Y%m%d-%H%M%S).txt"
{
 date -Is; cat /etc/os-release; uname -r; lscpu; free -h
 lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS; df -h /; cat /proc/mdstat
 nvidia-smi; nvidia-smi topo -m; nvidia-smi topo -p2p r || true
 docker --version; docker compose version; nvidia-ctk --version
 ollama --version; sudo docker ps; sudo docker images
 systemctl is-active ssh || true
} 2>&1 | tee "$report"
echo "Local report: $report (review before sharing)"
