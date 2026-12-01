//! Workspace plumbing shared by the runner and the day tests. Import with `@import("aoc")`.
const std = @import("std");

/// Runs a part on `input` with a fresh arena and compares against `expected`.
/// Parts that still return `error.Todo` are reported as skipped.
pub fn expectAnswer(part: anytype, input: []const u8, expected: anytype) !void {
    var arena: std.heap.ArenaAllocator = .init(std.testing.allocator);
    defer arena.deinit();
    const actual = part(arena.allocator(), input) catch |err| {
        if (err == error.Todo) return error.SkipZigTest;
        return err;
    };
    if (comptime isString(@TypeOf(actual))) {
        try std.testing.expectEqualStrings(expected, actual);
    } else {
        try std.testing.expectEqual(@as(@TypeOf(actual), expected), actual);
    }
}

pub fn isString(comptime T: type) bool {
    return switch (@typeInfo(T)) {
        .pointer => |p| switch (p.size) {
            .slice => p.child == u8,
            .one => switch (@typeInfo(p.child)) {
                .array => |a| a.child == u8,
                else => false,
            },
            else => false,
        },
        else => false,
    };
}
