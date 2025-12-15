const std = @import("std");
const print = std.debug.print;
const allocator = std.heap.page_allocator;

const Range = struct
{
    min: u64,
    max: u64
};

const RangeList = std.ArrayList(Range);

fn ComputeMergeRanges(list: *RangeList, min: u64, max: u64) !void
{
    if(list.*.items.len == 0)
    {
        try list.*.append(allocator, Range{ .min = min, .max = max });
        return;
    }

    var changed: bool = false;
    for(list.*.items, 0..) |*item, i|
    {
        if(max < item.*.min or min > item.*.max) continue;

        changed = true;
        const nmin = @min(min, item.*.min);
        const nmax = @max(max, item.*.max);
        _ = list.*.swapRemove(i);

        try ComputeMergeRanges(list, nmin, nmax);
        break;
    }

    // insert
    if(!changed)
    {
        try list.*.append(allocator, Range{ .min = min, .max = max });
    }
}

pub fn main() void
{
    const input = @embedFile("d05.txt");
    var it = std.mem.splitSequence(u8, input, "\n\n");
    const ranges = it.next();
    const ingredients = it.next();

    var irange = std.mem.splitScalar(u8, ranges.?, '\n');
    var iing = std.mem.splitScalar(u8, ingredients.?, '\n');

    var list = RangeList.initCapacity(allocator, 2048) catch unreachable;
    defer list.deinit(allocator);

    while(irange.next()) |r|
    {
        if(r.len == 0) continue;
        var parts = std.mem.splitScalar(u8, r, '-');

        const min = std.fmt.parseInt(u64, parts.next().?, 10) catch unreachable;
        const max = std.fmt.parseInt(u64, parts.next().?, 10) catch unreachable;

        ComputeMergeRanges(&list, min, max) catch unreachable;
    }

    var ftotal: u64 = 0;
    for(list.items) |item|
    {
        ftotal += item.max - item.min + 1;
    }

    print("Total possible fresh ingredients: {}\n", .{ ftotal });

    var fresh: u64 = 0;
    while(iing.next()) |ing|
    {
        if(ing.len == 0) continue;

        const value = std.fmt.parseInt(u64, ing, 10) catch unreachable;

        for(list.items) |range|
        {
            if(value >= range.min and value <= range.max)
            {
                fresh += 1;
                break;
            }
        }
    }

    print("Fresh ingredients: {}\n", .{ fresh });
}
