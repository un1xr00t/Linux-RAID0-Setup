#!/usr/bin/env bash
set -Eeuo pipefail
trap 'echo "ERROR: ${BASH_SOURCE[0]}:$LINENO" >&2' ERR
# Explicit opt-in: sustained GPU load at existing power limits.
[[ ${RUN_GPU_BENCHMARK:-} == yes ]] || { echo 'Set RUN_GPU_BENCHMARK=yes after verifying cooling and electrical capacity.'; exit 1; }
model=${MODEL:-qwen2.5-coder:1.5b}
mkdir -p "$HOME/ai/benchmarks"
count=$(nvidia-smi --query-gpu=index --format=csv,noheader | wc -l)
port=${BENCH_PORT:-11435}; endpoint="http://127.0.0.1:$port"
if curl -s --max-time 2 "$endpoint" >/dev/null; then echo 'Benchmark port already in use'; exit 1; fi
pid=''; cleanup(){ if [[ -n $pid ]]; then kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true; fi; }; trap cleanup EXIT
for n in $(printf '%s\n' 1 2 "$count" | sort -nu); do
 (( n <= count )) || continue
 devices=$(seq -s, 0 $((n-1)))
 CUDA_VISIBLE_DEVICES="$devices" OLLAMA_HOST="127.0.0.1:$port" OLLAMA_SCHED_SPREAD=true OLLAMA_MODELS="${BENCH_MODELS:-$HOME/ai/models/ollama-bench}" ollama serve >"$HOME/ai/benchmarks/ollama-$n.log" 2>&1 & pid=$!
 for i in {1..60}; do curl -fsS "$endpoint/api/tags" >/dev/null 2>&1 && break; kill -0 "$pid"; sleep 1; done
 OLLAMA_HOST="$endpoint" ollama pull "$model"
 python3 - "$endpoint" "$model" "$n" <<'PYC' | tee "$HOME/ai/benchmarks/inference-$n.json"
import json,sys,urllib.request,concurrent.futures
url,model,n=sys.argv[1:]
def generate(prompt):
 data=json.dumps(dict(model=model,prompt=prompt,stream=False,options=dict(num_predict=256,temperature=0))).encode()
 with urllib.request.urlopen(urllib.request.Request(url+'/api/generate',data,{'Content-Type':'application/json'}),timeout=1800) as r: x=json.load(r)
 return dict(tokens=x.get('eval_count'),tokens_per_second=x.get('eval_count',0)*1e9/max(1,x.get('eval_duration',0)),prompt_tokens_per_second=x.get('prompt_eval_count',0)*1e9/max(1,x.get('prompt_eval_duration',0)))
generate('Write a Python function to reverse a linked list.')
single=generate('Implement a thread-safe LRU cache in Python with tests.')
with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool: concurrent=list(pool.map(generate,['Write a Python merge sort with tests.','Write a Python binary search tree with tests.']))
with urllib.request.urlopen(url+'/api/ps') as r: placement=json.load(r)
print(json.dumps(dict(visible_gpus=int(n),model=model,single=single,concurrent=concurrent,loaded_models=placement),indent=2))
PYC
 nvidia-smi --query-gpu=index,memory.used,utilization.gpu,power.draw --format=csv >"$HOME/ai/benchmarks/gpu-$n.csv"
 cleanup; pid=''
done
echo 'Visible GPU count is not proof of model placement; inspect Ollama logs. Small models may use only one GPU.'
