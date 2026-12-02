const std = @import("std");
const Io = std.Io;

const day02 = @import("day02");

const waypoints = "roygbv";

pub fn main(init: std.process.Init) !void {

    // In order to do I/O operations need an `Io` instance.
    const io = init.io;

    const file = try std.Io.Dir.cwd().openFile(io, "input-0", .{});
    defer file.close(io);

    var buffer: [1024]u8 = undefined;
    var reader = file.reader(io, &buffer);
    const input = try reader.interface.allocRemaining(init.arena.allocator(), .unlimited);

    // Part 1
    std.debug.print("part 1 distance: {d}\n", .{calculateDistance(input)});

    // Part 2
    const inputSorted = try init.arena.allocator().alloc(u8, input.len);
    std.mem.copyForwards(u8, inputSorted, input);

    const Map = std.AutoHashMap(u8, usize);
    var map = Map.init(init.arena.allocator());
    defer map.deinit();
    for ("rvbgyo", 0..) |c, i| {
        try map.put(c, 10 - i);
    }

    std.mem.sort(u8, inputSorted, &map, struct {
        fn lessThan(m: *Map, a: u8, b: u8) bool {
            return m.get(a).? > m.get(b).?;
        }
    }.lessThan);

    std.debug.print("part 2 distance: {d}\n", .{calculateDistance(inputSorted)});
}

fn calculateDistance(input: []u8) usize {
    var wCursor: usize = 1;
    var pCursor: usize = 0;
    var distance: usize = 1;
    while (true) {
        if (input[pCursor] == waypoints[wCursor]) {
            pCursor += 1;
        }
        if (pCursor == input.len) break;
        wCursor += 1;
        if (wCursor == waypoints.len) wCursor = 0;
        distance += 1;
    }
    return distance;
}
