const std = @import("std");

fn AddTarget(b: *std.Build, target: anytype, optimize: anytype, day: comptime_int) void {
    comptime var day_str: [3]u8 = undefined;
    comptime _ = std.fmt.bufPrint(&day_str, "d{d:0>2}", .{ day }) catch unreachable;

    const exe = b.addExecutable(.{
        .name = "" ++ day_str,
        .root_module = b.createModule(.{
            .root_source_file = b.path(day_str ++ ".zig"),
            .target = target,
            .optimize = optimize,
        })
    });

    b.installArtifact(exe);

    const build_step = b.step("" ++ day_str, "Build day.");
    build_step.dependOn(&exe.step);

    const run_step = b.step("run-" ++ day_str, "Execute day.");
    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);

    // By making the run step depend on the default step, it will be run from the
    // installation directory rather than directly from within the cache directory.
    run_cmd.step.dependOn(b.getInstallStep());

    // This allows the user to pass arguments to the application in the build
    // command itself, like this: `zig build run -- arg1 arg2 etc`
    if (b.args) |args| {
        run_cmd.addArgs(args);
    }
}

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    AddTarget(b, target, optimize, 1); // Day1
    AddTarget(b, target, optimize, 2); // Day2
    AddTarget(b, target, optimize, 3); // Day3
    AddTarget(b, target, optimize, 4); // Day4
    AddTarget(b, target, optimize, 5); // Day5
}
