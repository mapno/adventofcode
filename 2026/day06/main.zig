const std = @import("std");

const input = @embedFile("input-test");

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

    for (adj.items, 0..) |e, i| {
        std.debug.print("{d} -> {any}\n", .{ i + 1, e.items });
    }

    var q: std.Deque(usize) = .empty;
    // const dist = try gpa.alloc(usize, adj.items.len);
    const visited = try gpa.alloc(bool, adj.items.len);
    // @memset(dist, 0);
    @memset(visited, false);

    for (adj.items, 0..) |neighbors, i| {
        if (neighbors.items.len == 2) {
            visited[i] = true;
            try q.pushBack(gpa, i);
        }
    }

    var center: usize = 0;
    while (q.popFront()) |s| {
        center = s;
        for (adj.items[s].items) |u| {
            if (visited[u]) continue;
            visited[u] = true;
            try q.pushBack(gpa, u);
        }
    }
    std.debug.print("{d}", .{center + 1});
}
