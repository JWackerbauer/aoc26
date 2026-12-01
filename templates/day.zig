//! Day {{DAY}}: https://adventofcode.com/{{YEAR}}/day/{{DAY}}
const std = @import("std");
const util = @import("util");
const aoc = @import("aoc");
const Allocator = std.mem.Allocator;

/// `arena` is reset after each part, so there is no need to free anything.
/// `input` has its trailing newline stripped. Return any integer or a string.
pub fn part1(arena: Allocator, input: []const u8) !u64 {
    _ = .{ arena, input };
    return error.Todo;
}

pub fn part2(arena: Allocator, input: []const u8) !u64 {
    _ = .{ arena, input };
    return error.Todo;
}

const example =
    \\paste the example input here
;

test "part 1" {
    try aoc.expectAnswer(part1, example, 0);
}

test "part 2" {
    try aoc.expectAnswer(part2, example, 0);
}
