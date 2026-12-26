#!/usr/bin/env bash
set -Eeuo pipefail
trap 'echo "ERROR: ${BASH_SOURCE[0]}:$LINENO" >&2' ERR
# Keep APIs local; use SSH forwarding for remote access.
mkdir -p "$HOME/ai"/{models,projects,logs,benchmarks,venvs}
command -v ollama >/dev/null
sudo systemctl is-active --quiet ollama
curl -fsS http://127.0.0.1:11434/api/tags >/dev/null
# Host networking permits access to the native loopback Ollama API.
# Preserve existing named data volume; refuse unknown mount layouts.
if sudo docker container inspect open-webui >/dev/null 2>&1; then
  mount=$(sudo docker inspect -f '{{range .Mounts}}{{if eq .Destination "/app/backend/data"}}{{.Name}}{{end}}{{end}}' open-webui)
  [[ $mount == open-webui ]] || { echo 'Unexpected WebUI data mount; refusing replacement'; exit 1; }
  if [[ $(sudo docker inspect -f '{{.HostConfig.NetworkMode}}' open-webui) != host ]]; then
    sudo docker container inspect open-webui-backup >/dev/null 2>&1 && { echo 'Backup container exists; resolve manually'; exit 1; }
    sudo docker stop open-webui
    sudo docker rename open-webui open-webui-backup
  fi
fi
if ! sudo docker container inspect open-webui >/dev/null 2>&1; then
  if ! sudo docker run -d --name open-webui --restart unless-stopped --network host -e HOST=127.0.0.1 -e PORT=3000 -e OLLAMA_BASE_URL=http://127.0.0.1:11434 -v open-webui:/app/backend/data "${WEBUI_IMAGE:-ghcr.io/open-webui/open-webui:main}"; then
    sudo docker rm -f open-webui 2>/dev/null || true
    if sudo docker container inspect open-webui-backup >/dev/null 2>&1; then sudo docker rename open-webui-backup open-webui; sudo docker start open-webui; fi
    exit 1
  fi
else
  sudo docker start open-webui >/dev/null
fi
for i in {1..90}; do
  if curl -fsS http://127.0.0.1:3000/health >/dev/null 2>&1; then break; fi
  sleep 2
done
curl -fsS http://127.0.0.1:3000/health
printf '\nListening sockets (verify local-only):\n'
ss -ltn | grep -E ':(3000|11434)[[:space:]]' || true
echo 'WebUI: http://localhost:3000 ; Ollama: http://localhost:11434'
echo 'Existing WebUI saved connection settings may override environment; check Admin Settings > Connections.'
echo 'Ollama retains its existing model store; HF/GGUF downloads can use ~/ai/models. Formats are not interchangeable.'
