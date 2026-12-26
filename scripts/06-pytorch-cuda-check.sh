#!/usr/bin/env bash
set -Eeuo pipefail
trap 'echo "ERROR: ${BASH_SOURCE[0]}:$LINENO" >&2' ERR
mkdir -p "$HOME/ai/venvs" "$HOME/ai/logs"
python3 -m venv "$HOME/ai/venvs/torch"
py="$HOME/ai/venvs/torch/bin/python"
"$py" -m pip install --upgrade pip
if [[ -n ${TORCH_INDEX_URL:-} ]]; then
  "$py" -m pip install torch --index-url "$TORCH_INDEX_URL"
else
  "$py" -m pip install torch
fi
"$py" -m pip install numpy
"$py" - <<'PYC' | tee "$HOME/ai/logs/cuda-check.txt"
import torch
print('PyTorch:', torch.__version__, 'CUDA runtime:', torch.version.cuda)
assert torch.cuda.is_available(), 'CUDA unavailable; select compatible wheel via TORCH_INDEX_URL'
for i in range(torch.cuda.device_count()):
    d=torch.device(f'cuda:{i}')
    a=torch.ones((256,256),device=d)
    b=a@a
    torch.cuda.synchronize(d)
    assert b[0,0].item()==256
    print(i,torch.cuda.get_device_name(i),'PASS')
    del a,b
print('GPU count:',torch.cuda.device_count())
PYC
sudo docker run --rm --gpus all ubuntu nvidia-smi
