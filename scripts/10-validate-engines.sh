#!/usr/bin/env bash
set -Eeuo pipefail
trap 'echo "ERROR: ${BASH_SOURCE[0]}:$LINENO" >&2' ERR
sudo docker run --rm --gpus all "${LLAMA_IMAGE:-ghcr.io/ggml-org/llama.cpp:server-cuda}" --version
sudo docker run --rm --gpus all --entrypoint python3 "${VLLM_IMAGE:-vllm/vllm-openai:latest}" -c 'import torch,vllm; print(vllm.__version__); assert torch.cuda.is_available(); print(torch.cuda.device_count())'
curl -fsS http://127.0.0.1:11434/api/tags
curl -fsS http://127.0.0.1:3000/health
