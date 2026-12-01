const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});
    const test_file = b.option([]const u8, "test-file", "Restrict tests to the day in this file (used by the editor)");
    const test_filter = b.option([]const u8, "test-filter", "Only run tests whose name contains this");
    const only_day = b.option(u8, "day", "Restrict run/test to a single day (1-25)") orelse
        if (test_file) |f| dayFromFileName(std.fs.path.basename(f)) else null;

    const util = b.createModule(.{
        .root_source_file = b.path("src/util.zig"),
        .target = target,
        .optimize = optimize,
    });
    const aoc = b.createModule(.{
        .root_source_file = b.path("src/aoc.zig"),
        .target = target,
        .optimize = optimize,
    });

    // Every src/days/dayNN.zig becomes its own module. A generated `days.zig`
    // imports them all so the runner can iterate over them at comptime.
    // Adding or removing a day file re-runs this configure step automatically.
    b.dependOnDirectoryContents(b.path("src/days"));
    const days = discoverDays(b);

    const days_mod = b.createModule(.{ .target = target, .optimize = optimize });
    var days_src: std.ArrayList(u8) = .empty;
    days_src.appendSlice(b.allocator, "pub const all = .{\n") catch @panic("OOM");

    const test_step = b.step("test", "Run example tests (all days, or -Dday=N)");
    const util_tests = b.addTest(.{ .name = "util", .root_module = util });
    if (only_day == null) test_step.dependOn(&b.addRunArtifact(util_tests).step);

    var found = false;
    for (days) |day| {
        if (only_day) |d| if (d != day) continue;
        found = true;

        const name = b.fmt("day{d:0>2}", .{day});
        const mod = b.createModule(.{
            .root_source_file = b.path(b.fmt("src/days/{s}.zig", .{name})),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "util", .module = util },
                .{ .name = "aoc", .module = aoc },
            },
        });
        days_mod.addImport(name, mod);
        days_src.print(b.allocator, "    .{{ .day = {d}, .mod = @import(\"{s}\") }},\n", .{ day, name }) catch @panic("OOM");

        const tests = b.addTest(.{
            .name = name,
            .root_module = mod,
            .filters = if (test_filter) |f| b.dupeStrings(&.{f}) else &.{},
        });
        test_step.dependOn(&b.addRunArtifact(tests).step);
    }
    days_src.appendSlice(b.allocator, "};\n") catch @panic("OOM");
    days_mod.root_source_file = b.addWriteFiles().add("days.zig", days_src.items);

    if (only_day) |d| if (!found) {
        const fail = b.addFail(b.fmt("src/days/day{d:0>2}.zig does not exist (try `./aoc new {d}`)", .{ d, d }));
        b.getInstallStep().dependOn(&fail.step);
        test_step.dependOn(&fail.step);
    };

    const runner_mod = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "days", .module = days_mod },
            .{ .name = "aoc", .module = aoc },
        },
    });
    const exe = b.addExecutable(.{ .name = "aoc", .root_module = runner_mod });
    b.installArtifact(exe);

    const run = b.addRunArtifact(exe);
    run.setCwd(b.path("."));
    run.step.dependOn(b.getInstallStep());
    run.addPassthruArgs();
    b.step("run", "Solve with real input (all days, or -Dday=N)").dependOn(&run.step);

    // Compile-only step that ZLS uses for build-on-save diagnostics.
    const check_exe = b.addExecutable(.{ .name = "aoc", .root_module = runner_mod });
    b.step("check", "Type-check everything without emitting").dependOn(&check_exe.step);
}

fn discoverDays(b: *std.Build) []const u8 {
    const io = b.graph.io;
    var dir = b.root.openDir(io, "src/days", .{ .iterate = true }) catch return &.{};
    defer dir.close(io);

    var days: std.ArrayList(u8) = .empty;
    var it = dir.iterate();
    while (it.next(io) catch null) |entry| {
        if (entry.kind != .file) continue;
        const day = dayFromFileName(entry.name) orelse continue;
        days.append(b.allocator, day) catch @panic("OOM");
    }
    std.mem.sort(u8, days.items, {}, std.sort.asc(u8));
    return days.items;
}

/// "day07.zig" -> 7
fn dayFromFileName(name: []const u8) ?u8 {
    if (!std.mem.startsWith(u8, name, "day") or !std.mem.endsWith(u8, name, ".zig")) return null;
    return std.fmt.parseInt(u8, name["day".len .. name.len - ".zig".len], 10) catch null;
}
