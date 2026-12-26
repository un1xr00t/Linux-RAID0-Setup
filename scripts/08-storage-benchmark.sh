#!/usr/bin/env bash
set -Eeuo pipefail
trap 'echo "ERROR: ${BASH_SOURCE[0]}:$LINENO" >&2' ERR
# Optional non-destructive file benchmark, never raw devices.
size=${FIO_SIZE:-16G}; dir=${BENCH_DIR:-$HOME/ai/benchmarks}
mkdir -p "$dir"; file=$(mktemp "$dir/fio-test.XXXXXX"); trap 'rm -f -- "$file"' EXIT
for rw in write read randread randwrite; do
 bs=1M; [[ $rw == rand* ]] && bs=4k
 fio --name="$rw" --filename="$file" --size="$size" --bs="$bs" --rw="$rw" --direct=1 --ioengine=libaio --iodepth=32 --group_reporting --output="$dir/fio-$rw.json" --output-format=json
 done
 echo "Results: $dir/fio-*.json"
