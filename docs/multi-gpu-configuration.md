# Multi-GPU configuration

```bash
nvidia-smi -L
nvidia-smi topo -m
nvidia-smi topo -p2p r
nvidia-smi topo -p2p w
nvidia-smi --query-gpu=index,pcie.link.gen.current,pcie.link.gen.max,pcie.link.width.current,pcie.link.width.max --format=csv
```

Idle PCIe speeds may be reduced. Check under an appropriate workload. P2P support depends on GPU, driver and topology; GNS means GPU not supported. NVLink is optional. Compatible engines can split models or run independent workloads; total VRAM is not a single allocation pool. Model weights, KV cache and runtime overhead must fit. Host-staged communication may be slower. For NCCL troubleshooting, test `NCCL_P2P_DISABLE=1` per workload if direct P2P is unavailable; do not set globally without reason. Use `CUDA_VISIBLE_DEVICES` to select GPUs and verify actual placement with engine logs and `nvidia-smi`.
