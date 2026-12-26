# AI/ML deployment

After the OS boots reliably, follow the numbered commands in the [README](../README.md). Run the scripts as a normal sudo-capable user. Install the recommended NVIDIA driver and reboot before configuring Docker. Verify `nvidia-smi` and then run the container setup, AI stack and remaining runner. The runner installs PyTorch and NumPy in a separate environment, checks computation on each GPU, configures local services and saves a local report.

Use `ollama run qwen2.5-coder:7b` (or a smaller model) to validate actual generation, then `ollama ps` to inspect placement. Open WebUI is intended for local access at port 3000; verify listening addresses and use SSH forwarding for remote access. The llama.cpp and vLLM images are downloaded, not configured as permanent model servers. Actual inference requires compatible model weights and launch settings. Keep model licenses and storage requirements in mind.

For Python projects activate `~/ai/venvs/torch/bin/activate` with `source` or use its Python directly. The base environment is separate. Native CUDA compiler tools are optional. No script changes power limits or formats storage. See [benchmarking](benchmarking.md) for optional tests and verify electrical/cooling capacity before sustained loads.
