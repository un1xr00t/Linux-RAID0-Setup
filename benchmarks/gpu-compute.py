import time
import torch

N, ITERATIONS = 8192, 30
torch.backends.cuda.matmul.allow_tf32 = False
assert torch.cuda.is_available()
for i in range(torch.cuda.device_count()):
    device = torch.device(f'cuda:{i}')
    print(f'GPU {i}: {torch.cuda.get_device_name(i)}')
    for dtype in (torch.float32, torch.float16, torch.bfloat16):
        with torch.cuda.device(i):
            if dtype == torch.bfloat16 and not torch.cuda.is_bf16_supported():
                continue
            a = torch.randn(N, N, device=device, dtype=dtype)
            b = torch.randn_like(a)
            c = torch.empty_like(a)
            for _ in range(5):
                torch.mm(a, b, out=c)
            torch.cuda.synchronize(device)
            start = time.perf_counter()
            for _ in range(ITERATIONS):
                torch.mm(a, b, out=c)
            torch.cuda.synchronize(device)
            print(f'{dtype}: {2*N**3*ITERATIONS/(time.perf_counter()-start)/1e12:.2f} TFLOPS')
            del a, b, c
            torch.cuda.empty_cache()
