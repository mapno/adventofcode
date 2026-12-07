const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    var map: std.AutoHashMap(u32, bool) = .init(allocator);
    defer map.deinit();

    for (0..9) |i| for (0..9) |j| for (0..9) |k| {
        const n = apply(k, apply(j, apply(i, 0)));
        try map.put(n, true);
    };

    std.debug.print("total sum: {d}\n", .{count(map)});

    map.clearAndFree();

    try dfs(&map, 0);
    std.debug.print("total sum: {d} \n", .{count(map)});
}

fn dfs(map: *std.AutoHashMap(u32, bool), n: u32) !void {
    const gop = try map.getOrPut(n);
    if (gop.found_existing) return;
    gop.value_ptr.* = true;

    for (0..9) |i| {
        const nn = apply(i, n);
        if (digits(nn) > 4) continue;
        try dfs(map, nn);
    }
}

fn digits(n: u32) u32 {
    var d: u32 = 0;
    var nn = n;
    while (nn > 0) : (nn /= 10) d += 1;
    return d;
}

fn count(map: std.AutoHashMap(u32, bool)) u32 {
    var it = map.iterator();
    var sum: u32 = 0;
    while (it.next()) |e| {
        sum += e.key_ptr.*;
    }
    return sum;
}

fn apply(op: usize, n: u32) u32 {
    return switch (op) {
        0 => n / 10, // bksp
        1 => replace(n, 0, 3),
        2 => n * 6,
        3 => n * 10 + 7,
        4 => oct(n),
        5 => n * 8,
        6 => n * 10 + 1,
        7 => replace(n, 1, 9),
        8 => n / 2,
        else => unreachable,
    };
}

fn applyTest(op: usize, n: u32) u32 {
    return switch (op) {
        0 => n * 10 + 9,
        1 => n * 9,
        2 => n / 2,
        3 => oct(n),
        4 => replace(n, 1, 9),
        5 => n / 10,
        else => unreachable,
    };
}

fn replace(num: u32, a: u32, b: u32) u32 {
    if (num == 0 and a == 0) return b;
    var r: u32 = 0;
    var n = num;
    var i: u32 = 0;
    while (n > 0) : (n /= 10) {
        const d = n % 10;
        const mult = std.math.pow(u32, 10, i);
        if (d == a) r += (b * mult) else r += (d * mult);
        i += 1;
    }
    return r;
}

fn oct(num: u32) u32 {
    const highestPower: u32 = switch (num) {
        4096...std.math.maxInt(@TypeOf(num)) => 4,
        512...4095 => 3,
        64...511 => 2,
        8...63 => 1,
        else => 0,
    };
    var n = num;
    var res: u32 = 0;
    for (0..highestPower + 1) |d| {
        const i: u32 = @intCast(highestPower - d);
        const pw = std.math.pow(u32, 8, i);
        res += ((n / pw) * std.math.pow(u32, 10, i));
        n %= pw;
        // std.debug.print("num = {d} ; div = {d} ; rem = {d} \n", .{ n, res, n });
    }
    return res;
}
