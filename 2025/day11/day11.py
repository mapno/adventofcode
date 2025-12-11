from functools import lru_cache

def all_paths(g, start, end, must_visit=[]):
    g_frozen = {k: tuple(v) for k, v in g.items()}
    must_visit_frozen = frozenset(must_visit)

    @lru_cache(maxsize=None)
    def count_paths(u, mv):
        if u == end:
            if not mv:
                return 1
            else:
                return 0

        mv = mv - {u}

        total = 0
        for v in g_frozen.get(u, []):
            total  += count_paths(v, mv)

        return total

    return count_paths(start, must_visit_frozen)


def main():
    with open("0.txt") as f:
        dict = {}
        for line in f:
            line = line.strip()
            if not line:
                continue

            parts = line.split(': ')
            dict[parts[0]] = [out for out in parts[1].split(' ')]
            dict['out'] = []

        print("part 1:", all_paths(dict, 'you', 'out'))

        print("part 2:", all_paths(dict, 'svr', 'out', ['fft', 'dac']))

if __name__ == "__main__":
    main()