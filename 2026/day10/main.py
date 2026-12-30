if __name__ == "__main__":
    with open("input-0") as f:
        regions = [[]]
        for line in f:
            line = line.strip()
            if not line:
                regions.append([])
                continue
            regions[len(regions)-1].append(list(line))

        def adj(y, x, y_len, x_len):
            adjs = []
            if y > 0:
                adjs.append((y-1, x))
            if y < y_len - 1:
                adjs.append((y+1,x))
            if x > 0:
                adjs.append((y, x-1))
            if x < x_len-1:
                adjs.append((y, x+1))
            return adjs
        
        def bfs(y, x, region):
            y_len = len(region)
            x_len = len(region[0])
            q = []
            visited = [False] * (y_len * x_len)
            visited[y*y_len+x] = True
            q.append((y, x))
            pred_map = {}
            ty, tx = (0, 0)

            while q:
                cy, cx = q.pop()
                for ny, nx in adj(cy, cx, y_len, x_len):
                    if visited[ny*y_len+nx] or region[ny][nx] == "#": continue
                    pred_map[(ny, nx)] = (cy, cx)

                    if region[ny][nx] == "S":
                        print(f"found solution at {[ny, nx]}")
                        ty, tx = (ny, nx)
                        break

                    visited[ny*y_len+nx] = True
                    q.append((ny, nx))
            
            path = [(ty, tx)]
            while True:
                (ty,tx) = pred_map[(ty,tx)]
                path.append((ty,tx))
                if (ty,tx) == (y, x): return path



        total = 1
        for region in regions:
            sum = 0
            for y, row in enumerate(region):
                for x, c in enumerate(row):
                    if c == "@":
                        path = bfs(y, x, region)
                        sum = sum + len(path)-1
            total = total * sum
        print(total)


        
