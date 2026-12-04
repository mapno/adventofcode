const std = @import("std");
const Io = std.Io;

const colors = "roygbv";

pub fn main(init: std.process.Init) !void {
    // In order to do I/O operations need an `Io` instance.
    const io = init.io;

    const allocator = init.arena.allocator();

    const file = try std.Io.Dir.cwd().openFile(io, "input-0", .{});
    defer file.close(io);

    var buffer: [4096]u8 = undefined;
    var reader = file.reader(io, &buffer);

    var all: std.ArrayList(u8) = .empty;
    defer all.deinit(allocator);

    var total: usize = 0;
    while (try reader.interface.takeDelimiter('\n')) |line| {
        total += minSz(line);
        try all.appendSlice(allocator, line);
    }

    std.debug.print("part 1: {d}", .{total});
    std.debug.print("part 2: {d}", .{minSz(all.items)});
}

fn minSz(line: []u8) usize {
    return outer: for (1..line.len) |sz| {
        for (0..sz) |col| {
            if (!eq(line, col, sz)) continue :outer;
        }

        break :outer sz;
    } else line.len;
}

fn eq(seg: []const u8, start: usize, jump: usize) bool {
    var val: u8 = '?';
    var i = start;
    while (i < seg.len) : (i += jump) {
        if (seg[i] == '?') continue;
        if (val == '?') val = seg[i];
        if (val != seg[i]) return false;
    }

    return true;
}
