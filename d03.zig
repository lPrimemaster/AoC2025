const std = @import("std");
const print = std.debug.print;

fn Part1(input: [] const u8) u64
{
    var sum: u64 = 0;
    var it = std.mem.splitScalar(u8, input, '\n');
    while(it.next()) |bank|
    {
        const blen = bank.len;
        if(blen == 0) continue;

        const idx = std.mem.findMax(u8, bank[0..bank.len-1]);
        const max = bank[idx];

        // Now find the max at right
        const idx2 = std.mem.findMax(u8, bank[idx+1..bank.len]);
        const max2 = bank[idx+1..bank.len][idx2];

        const joltage: u64 = (max - '0') * 10 + (max2 - '0');
        sum += joltage;
    }
    return sum;
}

// This does the same as Part1 by choosing t=2
fn Part12(input: [] const u8, t: usize) u64
{
    var sum: u64 = 0;
    var it = std.mem.splitScalar(u8, input, '\n');
    while(it.next()) |bank|
    {
        const blen = bank.len;
        if(blen == 0) continue;
        var joltage: u64 = 0;
        var j: usize = 0;
        var n: usize = t;

        while(n > 0)
        {
            const valid = bank[j..blen - (n - 1)];
            const midx = std.mem.findMax(u8, valid);
            n -= 1;
            j += midx+1;
            joltage += (valid[midx] - '0') * std.math.pow(u64, 10, n);
            // if(valid.len == 1)
            // {
            //     // Early out possible
            // }
        }
        sum += joltage;
    }
    return sum;
}

pub fn main() void
{
    const input = @embedFile("d03.txt");
    const sum = Part12(input, 12);
    print("Total Joltage Sum: {}\n", .{ sum });
}
