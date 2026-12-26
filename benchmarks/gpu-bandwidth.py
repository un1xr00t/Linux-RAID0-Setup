import torch

SIZE, ITERATIONS = 256*1024*1024, 100
assert torch.cuda.is_available()
for i in range(torch.cuda.device_count()):
    with torch.cuda.device(i):
        a = torch.ones(SIZE, device=f'cuda:{i}', dtype=torch.float32)
        b = torch.empty_like(a)
        for _ in range(10):
            b.copy_(a)
        torch.cuda.synchronize()
        start, end = torch.cuda.Event(enable_timing=True), torch.cuda.Event(enable_timing=True)
        start.record()
        for _ in range(ITERATIONS):
            b.copy_(a)
        end.record()
        end.synchronize()
        print(f'GPU {i}: {SIZE*4*2*ITERATIONS/(start.elapsed_time(end)/1000)/1e9:.2f} GB/s')
        del a, b
        torch.cuda.empty_cache()
