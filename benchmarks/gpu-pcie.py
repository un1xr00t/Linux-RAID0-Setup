import time
import torch

SIZE, ITERATIONS = 256*1024*1024, 20
assert torch.cuda.is_available()
count = torch.cuda.device_count()
def benchmark(fn, devices):
    for _ in range(3):
        fn()
    for d in devices:
        torch.cuda.synchronize(d)
    start = time.perf_counter()
    for _ in range(ITERATIONS):
        fn()
    for d in devices:
        torch.cuda.synchronize(d)
    return SIZE*4*ITERATIONS/(time.perf_counter()-start)/1e9
host = torch.ones(SIZE, dtype=torch.float32, pin_memory=True)
for i in range(count):
    gpu = torch.empty(SIZE, device=f'cuda:{i}')
    up = benchmark(lambda: gpu.copy_(host, non_blocking=True), [i])
    down = benchmark(lambda: host.copy_(gpu, non_blocking=True), [i])
    print(f'GPU {i}: upload {up:.2f}, download {down:.2f} GB/s')
    del gpu
for src in range(count):
    a = torch.ones(SIZE, device=f'cuda:{src}')
    for dst in range(count):
        if src == dst:
            continue
        b = torch.empty_like(a, device=f'cuda:{dst}')
        print(f'GPU {src} -> {dst}: {benchmark(lambda: b.copy_(a, non_blocking=True), [src,dst]):.2f} GB/s')
        del b
    del a
