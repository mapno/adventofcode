const std = @import("std");

const input = @embedFile("input-0");

const Coord = struct { y: isize, x: isize };

pub fn main(init: std.process.Init) !void {
    const gpa = init.arena.allocator();

    var adj: std.ArrayList(std.ArrayList(usize)) = .empty;
    var lines = std.mem.tokenizeScalar(u8, input, '\n');
    while (lines.next()) |line| {
        var it = std.mem.tokenizeAny(u8, line, "-,\r");
        const u = try std.fmt.parseInt(usize, it.next().?, 10);
        while (it.next()) |tok| {
            const v = try std.fmt.parseInt(usize, tok, 10);
            const needed = @max(u, v);
            while (adj.items.len < needed) try adj.append(gpa, .empty);
            try adj.items[u - 1].append(gpa, v - 1);
            try adj.items[v - 1].append(gpa, u - 1);
        }
    }

    // for (adj.items, 0..) |e, i| {
    //     std.debug.print("{d} -> {any}\n", .{ i + 1, e.items });
    // }

    const corners = try gpa.alloc(usize, 4);
    var dists = try gpa.alloc([]usize, 4);
    var count: usize = 0;
    for (adj.items, 0..) |neighbors, i| {
        if (neighbors.items.len == 2) {
            corners[count] = i;
            const dist = try bfs(gpa, adj, i);
            dists[count] = dist;
            count += 1;
        }
    }

    var center: usize = 0;
    for (0..adj.items.len) |i| {
        const allEq = std.mem.allEqual(usize, &.{ dists[1][i], dists[2][i], dists[3][i] }, dists[0][i]);
        if (allEq) {
            center = i;
            break;
        }
    }
    std.debug.print("center: {d}\n", .{center + 1});

    const n1: Coord = .{ .y = 47, .x = 30 };
    const n2: Coord = .{ .y = 29, .x = 59 };
    const n3: Coord = .{ .y = 56, .x = 35 };

    const anchors: [3]Coord = .{ n1, n2, n3 };

    var topLeft: usize = 0;
    var topRight: usize = 0;
    for (corners, dists, 0..) |_, dist, i| {
        var tl: [3]isize = undefined;
        var tr: [3]isize = undefined;
        for (anchors, 0..) |a, node| {
            const d: isize = @intCast(dist[node]);
            tl[node] = a.x + a.y - d;
            tr[node] = a.x - a.y + d;
        }
        if (std.mem.allEqual(isize, &tl, tl[0])) topLeft = i;
        if (std.mem.allEqual(isize, &tr, tr[0])) topRight = i;
    }
    std.debug.print("top left: {d}\n", .{topLeft});
    std.debug.print("top right: {d}\n", .{topRight});

    const tlSum = (n1.y + n1.x) - @as(isize, @intCast(dists[topLeft][0]));
    const trDiff = (n1.x - n1.y) + @as(isize, @intCast(dists[topRight][0]));
    const cornerSpan: isize = @intCast(dists[topLeft][corners[topRight]]);
    const tlx = @divTrunc(tlSum + trDiff - cornerSpan, 2);
    const tly = tlSum - tlx;
    const trx = tlx + cornerSpan;
    const tlDist: isize = @intCast(dists[topLeft][2025]);
    const trDist: isize = @intCast(dists[topRight][2025]);
    const y = @divExact(tlDist + tlx + 2 * tly - trx + trDist, 2);
    const x = trx - tly - trDist + y;

    std.debug.print("2026: ({d},{d})\n", .{ y, x });
}

fn bfs(gpa: std.mem.Allocator, adj: std.ArrayList(std.ArrayList(usize)), start: usize) ![]usize {
    var q: std.Deque(usize) = .empty;
    const dist = try gpa.alloc(usize, adj.items.len);
    @memset(dist, 0);
    const visited = try gpa.alloc(bool, adj.items.len);
    @memset(visited, false);

    dist[start] = 0;
    visited[start] = true;
    try q.pushBack(gpa, start);

    while (q.popFront()) |s| {
        for (adj.items[s].items) |u| {
            if (visited[u]) continue;
            dist[u] = dist[s] + 1;
            visited[u] = true;
            try q.pushBack(gpa, u);
        }
    }
    return dist;
}
