//! Your own helpers, available in every day as `@import("util")`.
//! Tests written here run with `zig build test`.
const std = @import("std");

pub fn Nums(comptime T: type) type {
    return struct {
        const Self = @This();
        tokens: std.mem.TokenIterator(u8, std.mem.DelimiterType.scalar),

        pub fn from_input(input: []const u8) Self {
            return .{ .tokens = std.mem.tokenizeScalar(u8, input, '\n') };
        }

        pub fn next(self: *Self) std.fmt.ParseIntError!?T {
            const token = self.tokens.next() orelse return null;
            return try std.fmt.parseInt(T, token, 10);
        }
    };
}
