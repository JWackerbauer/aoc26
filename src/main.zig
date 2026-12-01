//! Runs every day registered by build.zig (or just the one picked with -Dday=N)
//! against its puzzle input and prints answers with timings.
//!
//! Usage: aoc [input-file]   (the file override only makes sense with -Dday=N)
const std = @import("std");
const Io = std.Io;
const days = @import("days");
const aoc = @import("aoc");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    const input_override: ?[]const u8 = if (args.len > 1) args[1] else null;

    var buf: [4096]u8 = undefined;
    var stdout_writer: Io.File.Writer = .init(.stdout(), io, &buf);
    const out = &stdout_writer.interface;
    defer out.flush() catch {};

    if (days.all.len == 0) {
        try out.writeAll("No days yet. Create one with `./aoc new 1`.\n");
        return;
    }
    if (input_override != null and days.all.len > 1) {
        try out.writeAll("An input file can only be passed together with -Dday=N.\n");
        return error.InvalidArguments;
    }

    var total: Io.Duration = .zero;
    inline for (days.all) |entry| {
        const path = input_override orelse std.fmt.comptimePrint("input/day{d:0>2}.txt", .{entry.day});
        total.nanoseconds += (try runDay(io, init.gpa, out, entry.day, entry.mod, path)).nanoseconds;
        try out.flush();
    }
    if (days.all.len > 1) {
        try out.print("\nTotal: ", .{});
        try printDuration(out, total);
        try out.writeAll("\n");
    }
}

fn runDay(io: Io, gpa: std.mem.Allocator, out: *Io.Writer, day: u8, comptime mod: type, path: []const u8) !Io.Duration {
    try out.print("\x1b[1mDay {d:0>2}\x1b[0m  \x1b[2m{s}\x1b[0m\n", .{ day, path });

    const raw = Io.Dir.cwd().readFileAlloc(io, path, gpa, .unlimited) catch |err| {
        try out.print("  \x1b[33mcannot read input ({t}); try `./aoc fetch {d}`\x1b[0m\n", .{ err, day });
        return .zero;
    };
    defer gpa.free(raw);
    const input = std.mem.trimEnd(u8, raw, "\r\n");

    const p1 = try runPart(io, gpa, out, 1, mod.part1, input);
    const p2 = try runPart(io, gpa, out, 2, mod.part2, input);
    return .{ .nanoseconds = p1.nanoseconds + p2.nanoseconds };
}

fn runPart(io: Io, gpa: std.mem.Allocator, out: *Io.Writer, n: u8, part: anytype, input: []const u8) !Io.Duration {
    var arena: std.heap.ArenaAllocator = .init(gpa);
    defer arena.deinit();

    const start: Io.Timestamp = .now(io, .awake);
    const result = part(arena.allocator(), input);
    const elapsed = start.untilNow(io, .awake);

    try out.print("  part {d}: ", .{n});
    if (result) |answer| {
        if (comptime aoc.isString(@TypeOf(answer))) {
            try out.print("\x1b[32m{s}\x1b[0m", .{answer});
        } else {
            try out.print("\x1b[32m{any}\x1b[0m", .{answer});
        }
        try out.writeAll("  \x1b[2m(");
        try printDuration(out, elapsed);
        try out.writeAll(")\x1b[0m\n");
        return elapsed;
    } else |err| {
        if (err == error.Todo) {
            try out.writeAll("\x1b[2mtodo\x1b[0m\n");
        } else {
            try out.print("\x1b[31merror.{t}\x1b[0m\n", .{err});
        }
        return .zero;
    }
}

fn printDuration(out: *Io.Writer, d: Io.Duration) !void {
    const ns: f64 = @floatFromInt(d.nanoseconds);
    if (ns < 1e3) return out.print("{d:.0} ns", .{ns});
    if (ns < 1e6) return out.print("{d:.1} µs", .{ns / 1e3});
    if (ns < 1e9) return out.print("{d:.2} ms", .{ns / 1e6});
    return out.print("{d:.2} s", .{ns / 1e9});
}
