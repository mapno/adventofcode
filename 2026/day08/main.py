import math

if __name__ == "__main__":
    with open("input-0") as f:
        seed = f.readline().strip().split()[-1]
        seed_len = len(seed)
        pw_start = int(f.readline().strip().split()[-1])
        pw_len = int(f.readline().strip().split()[-1])

        # print(seed, pw_start, pw_len)

        step = 1
        while len(seed) < pw_start+pw_len:
            seed += seed[step-1:2*step-1][::-1]
            step += 1            

        print(f'part 1: {seed[pw_start-1:pw_start+pw_len-1]}')


        pw_start += 100000000000000

        pw = ""
        for i in range(pw_len):
            j = pw_start - 1 + i
            while j >= seed_len:
                offset = j - seed_len
                n = (1 + math.isqrt(8 * offset + 1)) // 2
                k = offset - n * (n - 1) // 2
                j = 2 * n - 2 - k
                # print(n, k, j)
            pw += seed[int(j)]

        print(f'part 2: {pw}')