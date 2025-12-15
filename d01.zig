const std = @import("std");
const io = @import("io");
const print = std.debug.print;

fn DialMod(pdial: i16, dial: i16, clicks: *i16) i16
{
    std.debug.assert(pdial >= 0);

    if(dial < 0 and pdial > 0)
    {
        clicks.* += 1;
        return 100 + dial;
    }

    const ndial = @mod(dial, 100);
    if(ndial == 0)
    {
        clicks.* += 1;
    }
    else if(ndial != dial and ndial < pdial)
    {
        clicks.* += 1;
    }

    return ndial;
}

fn Sign(x: anytype) @TypeOf(x)
{
    return if(x > 0) 1 else if(x < 0) -1 else 0;
}

pub fn main() void
{
    var dial: i16 = 50;
    var sum: i64 = 0;
    const input = @embedFile("d01.txt");
    var it = std.mem.splitScalar(u8, input, '\n');

    while(it.next()) |line|
    {
        if(line.len == 0) continue;

        const inst: i16 = std.fmt.parseInt(i16, line[1..], 10) catch unreachable;
        const change: i16 = @mod(inst, 100);
        var clicks: i16 = @divTrunc(inst, 100);
        const pdial = dial;

        if(change > 0)
        {
            if(line[0] == 'R')
            {
                dial += change;
            }
            else
            {
                dial -= change;
            }

            dial = DialMod(pdial, dial, &clicks);
        }
        sum += clicks;
    }

    print("Code: {}\n", .{ sum });
}
