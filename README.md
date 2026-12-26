# Linux AI/ML Workstation Setup

A practical bare-metal Ubuntu deployment guide for local AI inference, machine learning, CUDA development and multi-GPU workloads. Use standard storage or optional Linux software RAID, then install and validate the AI stack with reusable scripts.

## Requirements

- Ubuntu LTS, x86-64, with internet access and sudo privileges.
- A supported NVIDIA GPU for the accelerated scripts; one or multiple GPUs are supported. NVLink is not required.
- Adequate RAM, storage, cooling and electrical capacity for the intended workloads.
- Backups before installation or storage changes. AMD and Intel accelerator setup is outside the current scope.

## 1. Install Ubuntu

Choose one of the following paths:

| Path | Recommended use |
| --- | --- |
| [Standard Ubuntu installation](docs/ubuntu-installation.md) | Single drive, or conventional storage; simplest option |
| [Ubuntu Server with optional software RAID](docs/raid-setup.md) | Multiple drives; choose redundancy or throughput according to workload |
| [Manual Desktop installation](docs/manual-raid-installation.md) | Advanced fallback when the installer cannot handle the desired arrays |

For a multi-drive software RAID installation, the recommended path is Ubuntu Server custom storage, followed by installing Ubuntu Desktop on the working system if a GUI is desired. The [step-by-step guide](docs/raid-setup.md) covers EFI, RAID creation, installer troubleshooting, first boot and the desktop conversion. The [network wait fix](docs/troubleshooting/slow-boot-network-services.md#slow-boot-after-server-to-desktop-conversion) covers a possible startup delay after conversion.

RAID is not required for AI. With multiple drives, consider RAID1 for redundancy or RAID0 for replaceable datasets and model caches where throughput matters. RAID0 loses the entire array if any member fails; RAID is not a backup. Separate OS and data drives are also a valid choice.

### Detailed installation chapters

Follow these in order for the Server-to-Desktop RAID path; standard storage users can skip the RAID chapter.

1. [Prepare installation media and UEFI boot](docs/installation/01-preparing-installation-media.md)
2. [Standard Ubuntu installation (alternative)](docs/installation/02-standard-ubuntu-installation.md)
3. [Ubuntu Server installer walkthrough](docs/installation/03-ubuntu-server-installation.md)
4. [Create EFI partitions, RAID1 boot and optional striped root](docs/installation/04-optional-software-raid.md)
5. [Verify the first Server boot](docs/installation/06-post-installation-verification.md)
6. [Install Ubuntu Desktop and verify graphical startup](docs/installation/05-server-to-desktop-conversion.md)
7. [Diagnose slow boot and conditionally disable the network wait unit](docs/troubleshooting/slow-boot-network-services.md)
8. [Verify the final installation](docs/installation/06-post-installation-verification.md)

The [original manual RAID method](docs/installation/07-manual-raid-installation.md) remains available as a fallback. Installer screen labels are release-dependent; the walkthrough distinguishes the tested workflow from general guidance.

## 2. Install the AI stack

From the repository root, run as a normal sudo-capable user, not root:

```bash
chmod +x scripts/*.sh
./scripts/01-base.sh
./scripts/02-nvidia-driver.sh
```

Reboot if a driver was installed, complete Secure Boot enrollment if prompted, then verify `nvidia-smi`. Return to the repository root and run:

```bash
./scripts/03-nvidia-docker.sh
./scripts/04-ai-stack.sh
./scripts/run-remaining.sh
```

The runner configures services, installs PyTorch, checks CUDA on each GPU, generates a local inventory and checks engine availability. It skips inference benchmarking unless explicitly enabled. Docker restarts may interrupt existing containers. Back up existing WebUI data before migrating its container.

| Script | Purpose |
| --- | --- |
| 01-base.sh | Development tools, Python, monitoring, fio, SSH package |
| 02-nvidia-driver.sh | Recommended Ubuntu NVIDIA driver |
| 03-nvidia-docker.sh | Docker, Compose and NVIDIA Container Toolkit |
| 04-ai-stack.sh | Python AI libraries, Ollama and inference container images |
| 05-configure-services.sh | Local Ollama and Open WebUI integration |
| 06-pytorch-cuda-check.sh | Isolated PyTorch and NumPy environment, per-GPU compute checks |
| 07-system-report.sh | Local hardware and software inventory |
| 08-storage-benchmark.sh | Optional file-based storage benchmark |
| 09-inference-benchmark.sh | Optional Ollama inference benchmark |
| 10-validate-engines.sh | Engine versions, CUDA visibility and service checks |

## 3. Run your first model

```bash
ollama run qwen2.5-coder:7b "Write a Python function to check whether a number is prime."
ollama ps
nvidia-smi
```

Choose a smaller model if VRAM or RAM is limited. Open WebUI is available at `http://localhost:3000`; Ollama listens locally on port 11434 by default. Verify actual listening addresses before exposing any service. Use authenticated SSH forwarding for remote access rather than exposing unauthenticated inference APIs.

The llama.cpp and vLLM images are downloaded and checked, not deployed as persistent inference servers. Select compatible model formats and launch settings separately. Native CUDA compiler tools are optional for containerized inference; the PyTorch CUDA runtime does not necessarily include `nvcc`.

## 4. Validate and benchmark

```bash
./scripts/06-pytorch-cuda-check.sh
./scripts/10-validate-engines.sh
nvidia-smi topo -m
```

See [multi-GPU configuration](docs/multi-gpu-configuration.md) and [benchmarking](docs/benchmarking.md) for optional tests. No script changes GPU power limits or automatically partitions drives.

## 5. Workspace and troubleshooting

The scripts create `~/ai/{models,projects,logs,benchmarks,venvs}`. Ollama retains its own model store; the workspace is not a universal shared model cache. Review local reports before sharing because they can contain identifiers. See [troubleshooting](docs/troubleshooting.md).

## Validation and compatibility

The deployment workflow has been exercised on Ubuntu with NVIDIA acceleration, including Docker GPU visibility, per-device PyTorch computations, Ollama text generation and service health checks. Actual inference through llama.cpp and vLLM, distributed training and simultaneous multi-GPU throughput are not established by these checks. Package availability and rolling container tags can change; pin compatible versions or image digests for reproducible deployments. The revised repository bundle has been syntax-checked, not independently deployed from scratch.
