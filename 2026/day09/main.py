import collections
import sys

sys.setrecursionlimit(50000)


values = {
    "|": 2,
    "-": 3,
    "F": 5,
    "7": 7,
    "L": 11,
    "J": 13,
}

if __name__ == "__main__":
    with open("input-0") as f:
        grid = []
        for line in f:
            line = line.strip()
            if not line:
                continue
            grid.append(list(line))

        y_len = len(grid)
        x_len = len(grid[0])

        grid[0][0] = "F"
        grid[0][x_len - 1] = "7"
        grid[y_len - 1][0] = "L"
        grid[y_len - 1][x_len - 1] = "J"

        pipe_flow = {
            "|": [1, 1, 0, 0],  # vertical
            "-": [0, 0, 1, 1],  # horizontal
            "F": [0, 1, 0, 1],  # bottom and right
            "7": [0, 1, 1, 0],  # bottom and left
            "L": [1, 0, 0, 1],  # top and right
            "J": [1, 0, 1, 0],  # top and left
        }

        def matches(flow, pipe):
            # Check if pipe pattern is compatible with the flow.
            # 2 matches either 0 or 1
            return all(f == p or f == 2 for f, p in zip(flow, pipe))

        def candidates(y, x):
            if y < 0 or y == y_len or x < 0 or x == x_len or grid[y][x] != ".":
                return []
            flow = [0, 0, 0, 0]  # [top, bottom, left, right]
            if y - 1 >= 0:
                match grid[y - 1][x]:
                    case "|" | "F" | "7":
                        flow[0] = 1
                    case ".":
                        flow[0] = 2
            if y + 1 < y_len:
                match grid[y + 1][x]:
                    case "|" | "L" | "J":
                        flow[1] = 1
                    case ".":
                        flow[1] = 2
            if x - 1 >= 0:
                match grid[y][x - 1]:
                    case "-" | "F" | "L":
                        flow[2] = 1
                    case ".":
                        flow[2] = 2
            if x + 1 < x_len:
                match grid[y][x + 1]:
                    case "-" | "7" | "J":
                        flow[3] = 1
                    case ".":
                        flow[3] = 2

            candidates = [
                pipe for pipe, pattern in pipe_flow.items() if matches(flow, pattern)
            ]
            return candidates

        def update(y, x):
            c = candidates(y, x)
            updated = False
            if len(c) == 1:
                grid[y][x] = c[0]
                updated = True
            return updated

        updated = True
        while updated:
            updated = False
            for y in range(len(grid)):
                for x in range(len(grid[y])):
                    if update(y, x):
                        updated = True

        cost = 0
        for y in range(len(grid)):
            for x in range(len(grid[y])):
                if grid[y][x] != "." and grid[y][x] != "#":
                    mult = 1 + y + 1000 * x
                    cost += mult * values[grid[y][x]]
            print("".join(grid[y]))

        print(f"cost is {cost}")

        def neighbours(y, x):
            for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                if 0 <= ny < y_len and 0 <= nx < x_len:
                    yield ny, nx

        def get_flow(ch):
            return pipe_flow.get(ch, [0, 0, 0, 0])

        def opp(d):
            return [1, 0, 3, 2][d]  # 0↔1, 2↔3

        def next(y, x, prev):
            if grid[y][x] == "#":
                return None  # No flow
            flow = list(get_flow(grid[y][x]))
            incoming = opp(prev)
            if flow[incoming] == 0:
                return None
            flow[incoming] = 0
            if flow[0] == 1 and y > 0:  #         if flow top    and can go top
                return (y - 1, x, 0)
            if flow[1] == 1 and y < y_len - 1:  # if flow bottom and can go bottom
                return (y + 1, x, 1)
            if flow[2] == 1 and x > 0:  #         if flow left   and can go left
                return (y, x - 1, 2)
            if flow[3] == 1 and x < x_len - 1:  # if flow right  and can go right
                return (y, x + 1, 3)

        total_cells = sum(cell != "#" for row in grid for cell in row)
        steps = lambda y, x: [(y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)]

        def closes_loop(y, x):
            # follow the pipes out of (y, x); coming back to (y, x) means we closed a
            # loop. That's only allowed if it's the full loop.
            a, b = [d for d in range(4) if pipe_flow[grid[y][x]][d]]
            if any(grid[ny][nx] == "." for ny, nx in (steps(y, x)[a], steps(y, x)[b])):
                return False  # one end is still open
            d = a
            cy, cx = steps(y, x)[d]
            length = 1
            while (cy, cx) != (y, x):
                r = next(cy, cx, d)
                if r is None:  # hit a "." -> still open
                    return False
                cy, cx, d = r
                length += 1
            return length < total_cells

        dots = [(y, x) for y in range(y_len) for x in range(x_len) if grid[y][x] == "."]

        def solve(i):
            if i == len(dots):
                return True
            y, x = dots[i]
            for pipe in candidates(y, x):
                grid[y][x] = pipe
                ok = not closes_loop(y, x) and all(
                    grid[ny][nx] != "." or candidates(ny, nx)
                    for ny, nx in neighbours(y, x)
                )
                if ok and solve(i + 1):
                    return True
            grid[y][x] = "."
            return False

        if not solve(0):
            print("no path")

        cost = 0
        for y in range(len(grid)):
            for x in range(len(grid[y])):
                if grid[y][x] != "." and grid[y][x] != "#":
                    mult = 1 + y + 1000 * x
                    cost += mult * values[grid[y][x]]
            print("".join(grid[y]))

        print(f"cost is {cost}")
