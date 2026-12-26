#!/usr/bin/env bash
set -Eeuo pipefail
trap 'echo "ERROR: ${BASH_SOURCE[0]}:$LINENO" >&2' ERR
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
for script in 05-configure-services.sh 06-pytorch-cuda-check.sh 07-system-report.sh 10-validate-engines.sh; do
 echo "=== $script ==="; bash "$script"
done
if [[ ${RUN_GPU_BENCHMARK:-} == yes ]]; then bash 09-inference-benchmark.sh; else echo 'GPU benchmark skipped; opt in separately.'; fi
