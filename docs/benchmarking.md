# Optional benchmarks

Verify electrical and cooling capacity before GPU load tests. Stop unrelated workloads for reproducibility. No power limits are modified.

```bash
./scripts/08-storage-benchmark.sh
RUN_GPU_BENCHMARK=yes ./scripts/09-inference-benchmark.sh
~/ai/venvs/torch/bin/python benchmarks/gpu-compute.py
~/ai/venvs/torch/bin/python benchmarks/gpu-bandwidth.py
~/ai/venvs/torch/bin/python benchmarks/gpu-pcie.py
```

Storage tests use temporary files, not raw disks; check free space and SSD write endurance. Set `FIO_SIZE` and `BENCH_DIR` to choose size and location. Inference uses a separate temporary Ollama server and model cache; set `MODEL` to choose a model. Stop other inference workloads first. Visible GPUs do not prove model splitting. The Python tests measure GPUs sequentially; sums are not simultaneous throughput. VRAM copy bandwidth counts reads and writes; PCIe transfer bandwidth counts payload once. Cross-device copies measure effective PyTorch transfer, not proof of direct P2P. Results are local; review before sharing.
