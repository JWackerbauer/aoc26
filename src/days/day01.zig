//! Day 1: https://adventofcode.com/2026/day/1
const std = @import("std");
const util = @import("util");
const aoc = @import("aoc");
const Allocator = std.mem.Allocator;

fn constructCounts(arena: std.mem.Allocator, input: []const u8) !std.AutoArrayHashMapUnmanaged(u32, u32) {
    var counts: std.AutoArrayHashMapUnmanaged(u32, u32) = .empty;
    var nums = util.Nums(u32).from_input(input);
    while (try nums.next()) |num| {
        const entry = try counts.getOrPut(arena, num);
        if (!entry.found_existing) entry.value_ptr.* = 0;
        entry.value_ptr.* += 1;
    }

    const ByCountDesc = struct {
        values: []const u32,

        pub fn lessThan(ctx: @This(), a: usize, b: usize) bool {
            return ctx.values[a] > ctx.values[b];
        }
    };
    counts.sort(ByCountDesc{ .values = counts.values() });
    return counts;
}

/// `arena` is reset after each part, so there is no need to free anything.
/// `input` has its trailing newline stripped. Return any integer or a string.
pub fn part1(arena: Allocator, input: []const u8) !u64 {
    var counts = try constructCounts(arena, input);
    var res: u64 = 1;
    for (counts.keys()[0..3]) |key| {
        res *= key;
    }
    return res;
}

pub fn part2(arena: Allocator, input: []const u8) !u64 {
    var counts = try constructCounts(arena, input);
    var res: u64 = 1;
    const keys = counts.keys();
    for (keys[keys.len - 3 ..]) |key| {
        res *= key;
    }
    return res;
}

const example =
    \\57
    \\57
    \\55
    \\57
    \\76
    \\78
    \\57
    \\45
    \\43
    \\78
    \\43
    \\76
    \\43
    \\78
    \\57
    \\45
    \\57
    \\76
    \\43
    \\43
    \\76
;

test "part 1" {
    try aoc.expectAnswer(part1, example, 186276);
}

test "part 2" {
    try aoc.expectAnswer(part2, example, 193050);
}
