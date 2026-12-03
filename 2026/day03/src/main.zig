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

    var squaresPart1: u32 = 0;
    var squaresPart2: u32 = 0;
    for (map.items) |row| {
        for (row.items) |tile| {
            switch (tile.tileType) {
                .tree => {
                    // part 1
                    const gap = @min(height - tile.y, width - tile.x);
                    for (1..gap) |n| {
                        if (row.items[tile.x + n].tileType == .tree and map.items[tile.y + n].items[tile.x].tileType == .tree and map.items[tile.y + n].items[tile.x + n].tileType == .tree) {
                            squaresPart1 += 1;
                        }
                    }
                    // part 2
                    // tile is top left, look for lower left corners
                    for (0..tile.x) |xx| {
                        for (tile.y + 1..height) |yy| {
                            const candidate = map.items[yy].items[xx];
                            switch (candidate.tileType) {
                                .tree => {
                                    // top right = [tile.y-(tile.x-xx),tile.x+(y-tile.y)]
                                    // lower right = [yy-(tile.x-xx),xx+(y-tile.y)]
                                    const shiftVertical = tile.x - xx;
                                    const shiftHorizontal = yy - tile.y;
                                    // std.debug.print("v: {d} h: {d}\n", .{ shiftVertical, shiftHorizontal });
                                    // std.debug.print("trying out [{d}, {d}], [{d}, {d}], [{d}, {d}], [{d}, {d}]\n", .{ tile.y, tile.x, yy, xx, tile.y + shiftVertical, tile.x + shiftHorizontal, yy + shiftVertical, xx + shiftHorizontal });

                                    if (tile.y + shiftVertical < height and tile.x + shiftHorizontal < width and yy + shiftVertical < height and xx + shiftHorizontal < width) {
                                        if (map.items[tile.y + shiftVertical].items[tile.x + shiftHorizontal].tileType == .tree and map.items[yy + shiftVertical].items[xx + shiftHorizontal].tileType == .tree) squaresPart2 += 1;
                                    }
                                },
                                else => {},
                            }
                        }
                    }
                },
                else => {},
            }
        }
    }
    std.debug.print("part 1: {d}, part 2: {d}", .{ squaresPart1, squaresPart1 + squaresPart2 });
}
