#!/usr/bin/env bash
set -Eeuo pipefail
trap 'echo "ERROR: ${BASH_SOURCE[0]}:$LINENO" >&2' ERR
mkdir -p "$HOME/ai"/{models,projects,logs,benchmarks,venvs}
python3 -m venv "$HOME/ai/venvs/base"
"$HOME/ai/venvs/base/bin/pip" install --upgrade pip
"$HOME/ai/venvs/base/bin/pip" install huggingface_hub transformers accelerate safetensors numpy sentencepiece requests
if ! command -v ollama >/dev/null; then curl -fsSL https://ollama.com/install.sh | sh; fi
sudo systemctl enable --now ollama
sudo docker pull "${LLAMA_IMAGE:-ghcr.io/ggml-org/llama.cpp:server-cuda}"
sudo docker pull "${VLLM_IMAGE:-vllm/vllm-openai:latest}"
sudo docker pull "${WEBUI_IMAGE:-ghcr.io/open-webui/open-webui:main}"
