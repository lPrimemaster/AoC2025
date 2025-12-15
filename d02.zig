const std = @import("std");
const print = std.debug.print;

// Solution 1
fn CheckIdValid(value: [] const u8) bool
{
    if(value.len == 1 or value.len == 2 and value[0] != value[1]) return true;
    if(@mod(value.len, 2) == 0 and std.mem.eql(u8, value[0..value.len/2], value[value.len/2..])) return false;
    return true;
}

// Solution 2
fn CheckIdValid2(value: [] const u8) bool
{
    for(1..value.len) |stride|
    {
        if(@mod(value.len, stride) != 0)
        {
            continue;
        }

        const size = value.len / stride;
        const template = value[0..stride];
        var all_equal: bool = true;
        for(1..size) |sz|
        {
            const other = value[sz*stride..(sz+1)*stride];
            if(!std.mem.eql(u8, template, other))
            {
                all_equal = false;
                break;
            }
        }

        if(all_equal)
        {
            return false;
        }
    }

    return true;
}

pub fn main() void
{
    const input = @embedFile("d02.txt");
    const tinput = std.mem.trimEnd(u8, input, "\n\r");
    var it = std.mem.splitScalar(u8, tinput, ',');
    var sum: u64 = 0;

    while(it.next()) |range|
    {
        var r = std.mem.splitScalar(u8, range, '-');
        const beg = std.fmt.parseInt(u64, r.first(), 10) catch unreachable;
        const end = std.fmt.parseInt(u64, r.next().?, 10) catch unreachable;

        for (beg..end+1) |id|
        {
            var buffer: [64]u8 = undefined;
            const slice = std.fmt.bufPrint(&buffer, "{}", .{ id }) catch unreachable;
            const valid = CheckIdValid(slice);

            if(!valid)
            {
                sum += id;
            }
        }
    }

    print("Id sum: {}\n", .{ sum });
}
