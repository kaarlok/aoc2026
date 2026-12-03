const std = @import("std");
const Io = std.Io;

const Position = struct {
    row: u16,
    column: u16,
};



// Main idea:
// each square can be (non-uniquely) identified by its top left point.
// Iterate over all points, check if there are 2 points equidistant in +x and -y directions
// If yes, check that theres a 4th point. If no, then return
// Note: One point might be part of multiple squares, so we check until we hit one of the edges
//
// Part2:
// Allow rotated squares
// instead of checking for +x and -y, we take pairs of points and check for candidates.
// Remember a rotation by 90 deg is just (x,y)->(-y,x)

pub fn getChar(file: []u8, row: u16, column: u16, map_size: usize) u8 {
    return file[(map_size+1) * row + column];
}
pub fn getCharFromPos(file: []u8, pos: Position, map_size: usize) u8 {
    return getChar(file, pos.row, pos.column, map_size);
}
pub fn isBounded(map_size: usize, pos: Position) bool {
    return (pos.column < map_size and pos.row < map_size);
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    // This is appropriate for anything that lives as long as the process.
    const arena: std.mem.Allocator = init.arena.allocator();

    const args = try init.minimal.args.toSlice(arena);
    const firstArg = args[1];
    const part2 = std.mem.eql(u8, firstArg, "part2");

    const dir = Io.Dir.cwd();
    const file = try dir.readFileAlloc(io, "input.txt", arena, .limited(65536));
    const map_size = std.mem.indexOfScalar(u8, file, '\n').?;
    var lineIterator = std.mem.splitAny(u8, file, "\n");
    var row: u16 = 0;
    var points: std.ArrayList(Position) = .empty;
    defer points.deinit(arena);
    std.debug.print("map_size: {d}\n", .{map_size});

    while (lineIterator.next()) |line| {
        var column: u16 = 0;

        for(line) |character| {
            if (character == '#') {
                try points.append(arena, .{.row = row, .column = column});
            }
            column+=1;
        }
        row +=1;
    }


    if (part2) {

        var pairs: std.ArrayList(struct {Position, Position}) = .empty;
        for (points.items, 0..) |point1, i| {
            if (i==points.items.len-1) {
                break;
            }
            for (points.items[i+1..]) |point2| {
                try pairs.append(arena, .{point1, point2});
            }
        }
        var rotatedSquares: u16 = 0;
        std.debug.print("pairs: {}\n", .{pairs});

        //loop over all unique pairs, runs in O(n^2)
        for (pairs.items) |pair| {
            const p1 = pair.@"0";
            const p2 = pair.@"1";
            const dx:i16 = @as(i16, @intCast(p2.column)) - @as(i16,@intCast(p1.column));
            const dy:i16 = @as(i16,@intCast(p2.row)) - @as(i16,@intCast(p1.row));
            // std.debug.print("\n", .{});
            // std.debug.print("dx: {d}, dy: {d}\n", .{dx,dy});
            // for there to be a square, we need to have a point in 
            // ((p1.row+dx,p1.col-dy) AND (p2.row+dx,p2.col-dy)) OR ((p1.row-dx,p1.col+dy) AND (p2.row-dx,p2.col+dy))
            // we have 4 candidates per pair
            const candidate1p1c:i16 = @intCast(@as(i16,@intCast(p1.column))-dy);
            const candidate1p1r:i16 = @intCast(@as(i16,@intCast(p1.row))+dx);

            const candidate1p2c:i16 = @intCast(@as(i16,@intCast(p2.column))-dy);
            const candidate1p2r:i16 = @intCast(@as(i16,@intCast(p2.row))+dx);
            if (candidate1p1c >= 0 and candidate1p1r >= 0 and candidate1p2c>=0 and candidate1p2r >= 0) {
                const candidate1p1: Position = .{.column = @intCast(candidate1p1c), .row = @intCast(candidate1p1r)};
                const candidate1p2: Position = .{.column = @intCast(candidate1p2c), .row = @intCast(candidate1p2r)};
                if (isBounded(map_size, candidate1p1) and isBounded(map_size, candidate1p2)) {
                    if (getCharFromPos(file, candidate1p1, map_size) == '#' and getCharFromPos(file, candidate1p2, map_size) == '#') {
                        std.debug.print("\n", .{});
                        std.debug.print("dx: {d}, dy: {d}\n", .{dx,dy});
                        std.debug.print("p1c: {d}, p1r: {d}\n", .{p1.column,p1.row});
                        std.debug.print("p2c: {d}, p2r: {d}\n", .{p2.column,p2.row});
                        std.debug.print("c1p1c: {d}, c1p1r: {}\n", .{candidate1p1c, candidate1p1r});
                        std.debug.print("c1p2c: {d}, c1p2r: {}\n", .{candidate1p2c, candidate1p2r});
                        rotatedSquares += 1;
                    }
                }
            }


            const candidate2p1c:i16 = @intCast(@as(i16,@intCast(p1.column))+dy);
            const candidate2p1r:i16 = @intCast(@as(i16,@intCast(p1.row))-dx);

            const candidate2p2c:i16 = @intCast(@as(i16,@intCast(p2.column))+dy);
            const candidate2p2r:i16 = @intCast(@as(i16,@intCast(p2.row))-dx);

            if (candidate2p1c >= 0 and candidate2p1r >= 0 and candidate2p2c>=0 and candidate2p2r >= 0) {
                const candidate2p1: Position = .{.column = @intCast(candidate2p1c), .row = @intCast(candidate2p1r)};
                const candidate2p2: Position = .{.column = @intCast(candidate2p2c), .row = @intCast(candidate2p2r)};
                if (isBounded(map_size, candidate2p1) and isBounded(map_size, candidate2p2)) {
                    if (getCharFromPos(file, candidate2p1, map_size) == '#' and getCharFromPos(file, candidate2p2, map_size) == '#') {
                        std.debug.print("\n", .{});
                        std.debug.print("dx: {d}, dy: {d}\n", .{dx,dy});
                        std.debug.print("p1c: {d}, p1r: {d}\n", .{p1.column,p1.row});
                        std.debug.print("p2c: {d}, p2r: {d}\n", .{p2.column,p2.row});
                        std.debug.print("c2p1c: {d}, c2p1r: {}\n", .{candidate2p1c, candidate2p1r});
                        std.debug.print("c2p2c: {d}, c2p2r: {}\n", .{candidate2p2c, candidate2p2r});
                        rotatedSquares += 1;
                    }
                }
            }
        }
        std.debug.print("answer: {d}\n", .{rotatedSquares/4}); // /4 bc we overcount by 4 (a square has 4 sides, we count it from each direction)
        return;
    }

    //part1
    var squareCount: u16 = 0;

    for(points.items) |point| {
        var dist: u16 = 1;
        while(point.row + dist < map_size and point.column + dist < map_size) : (dist+=1) {
            std.debug.print("checking point: {}\n", .{point});
            const candidate1: Position = .{.row = point.row + dist, .column = point.column};
            const candidate2: Position = .{.row = point.row, .column = point.column + dist};
            const candidate3: Position = .{.row = point.row + dist, .column = point.column + dist};
            if (getChar(file, candidate1.row, candidate1.column, map_size) == '#' and getChar(file, candidate2.row, candidate2.column, map_size) == '#') {
                //possible square, we have 3 points
                //i know the if statements look stupid
                if (getChar(file, candidate3.row, candidate3.column, map_size) == '#') {
                    std.debug.print("found a square\n", .{});
                    std.debug.print("p1: {}\n", .{point});
                    std.debug.print("p1: {}\n", .{candidate1});
                    std.debug.print("p2: {}\n", .{candidate2});
                    std.debug.print("p3: {}\n", .{candidate3});
                    squareCount +=1;
                }
            }
        }
    }
    std.debug.print("answer: {d}", .{squareCount});
}
