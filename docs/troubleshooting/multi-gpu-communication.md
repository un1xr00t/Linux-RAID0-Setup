# Multi-GPU communication troubleshooting

Run `nvidia-smi topo -m`, `nvidia-smi topo -p2p r` and `nvidia-smi topo -p2p w`. A `GNS` result means GPU not supported for that peer operation; it does not by itself indicate a faulty card. NVLink is optional. PCIe generation can downshift at idle; check negotiated generation under a normal workload. Host-staged transfers may be slower than direct peer transfers.

Use model layer splitting or independent GPU workers where appropriate. NCCL applications may need `NCCL_P2P_DISABLE=1` when peer access is unavailable; set it per workload only after diagnosing communication errors. Do not change BIOS, IOMMU or driver configuration blindly. See [multi-GPU configuration](../multi-gpu-configuration.md) and [benchmarks](../benchmarking.md).
