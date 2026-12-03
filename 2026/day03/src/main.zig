const std = @import("std");
const Io = std.Io;
const ArrayList = std.ArrayList;

const TileType = enum { tree, soil };
const Tile = struct { tileType: TileType, y: usize, x: usize };

pub fn main(init: std.process.Init) !void {
    // In order to do I/O operations need an `Io` instance.
    const io = init.io;

    const allocator = init.arena.allocator();

    const file = try std.Io.Dir.cwd().openFile(io, "input-0", .{});
    defer file.close(io);

    var buffer: [1024]u8 = undefined;
    var reader = file.reader(io, &buffer);

    var map: ArrayList(ArrayList(Tile)) = .empty;
    defer {
        for (map.items) |*r| r.deinit(allocator);
        map.deinit(allocator);
    }

    var y: usize = 0;
    while (try reader.interface.takeDelimiter('\n')) |line| {
        // std.debug.print("full line: {s}\n", .{line});

        var row: ArrayList(Tile) = .empty;
        for (line, 0..) |tile, x| {
            const tileType: TileType = switch (tile) {
                '#' => .tree,
                '.' => .soil,
                else => return error.InvalidTileType,
            };
            try row.append(allocator, Tile{ .tileType = tileType, .y = y, .x = x });
        }
        try map.append(allocator, row);
        y += 1;
    }

    const height = map.items.len;
    const width = map.getLast().items.len;

    var squares: u32 = 0;

    // std.debug.print("H: {d} W: {d}\n", .{ height, width });
    for (map.items) |row| {
        for (row.items) |tile| {
            switch (tile.tileType) {
                .tree => {
                    // std.debug.print("tree at [{d},{d}]\n", .{ tile.y, tile.x });
                    const gap = @min(height - tile.y, width - tile.x);
                    for (1..gap) |n| {
                        // std.debug.print("checking square a: [{d},{d}], b: [{d},{d}], c: [{d},{d}], d: [{d},{d}]\n", .{ tile.y, tile.x, tile.y + n, tile.x, tile.y, tile.x + n, tile.y + n, tile.x + n });
                        if (row.items[tile.x + n].tileType == .tree and map.items[tile.y + n].items[tile.x].tileType == .tree and map.items[tile.y + n].items[tile.x + n].tileType == .tree) {
                            // std.debug.print("fuck, one square, total {d}\n", .{squares});
                            squares += 1;
                        }
                    }
                },
                else => {},
            }
        }
    }
    std.debug.print("squares: {d}", .{squares});
}
