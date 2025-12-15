const std = @import("std");
const print = std.debug.print;

fn CountScalarBounds(array: [] const u8, slice: usize, idx: usize) u64
{
    const bounds = (slice - 1) / 2;
    const lo: usize = idx -| bounds;
    const hi: usize = @min(idx + bounds + 1, array.len);
    const count = std.mem.countScalar(u8, array[lo..hi], '@');
    return count;
}

pub fn main() void
{
    const input = @embedFile("d04.txt");
    var it = std.mem.splitScalar(u8, input, '\n');
    const allocator = std.heap.page_allocator;

    const StateMap = std.ArrayList([]u8);
    var list: StateMap = StateMap.initCapacity(allocator, 256) catch unreachable;
    defer
    {
        for(list.items) |buf| allocator.free(buf);
        list.deinit(allocator);
    }

    while(it.next()) |line|
    {
        if(line.len == 0) continue;
        const buf = allocator.alloc(u8, line.len) catch unreachable;
        std.mem.copyForwards(u8, buf, line);
        list.appendBounded(buf) catch unreachable;
    }

    var ttotal: u64 = 0;
    while(true)
    {
        var prev: ?[] const u8 = null;
        var total: u64 = 0;
        for (list.items, 0..) |line, j|
        {
            const next = if(j < list.items.len - 1) list.items[j+1] else null;
            for (line, 0..) |value, i|
            {
                var count: u64 = 0;
                if(value == '.') continue;

                // Check prev, self and next
                if(prev) |pval|
                {
                    count += CountScalarBounds(pval, 3, i);
                }

                count += (CountScalarBounds(line, 3, i) - 1);

                if(next) |nval|
                {
                    if(nval.len > 0)
                    {
                        count += CountScalarBounds(nval, 3, i);
                    }
                }

                if(count < 4)
                {
                    total += 1;
                    list.items[j][i] = '.'; // Remove for part1
                }
            }

            prev = line;
        }

        ttotal += total;
        if(total == 0) break; // Remove for part1
        // break; // Add for part1
    }

    print("Total count: {}\n", .{ ttotal });
}
