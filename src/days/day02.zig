//! Day 2: https://adventofcode.com/2026/day/2
const std = @import("std");
const util = @import("util");
const aoc = @import("aoc");
const Allocator = std.mem.Allocator;

/// Waypoint distance lookup table
const wp_lookup_table = [6][6]u8{
    // r  o  y  g  b  v
    .{ 6, 1, 2, 3, 4, 5 }, //r
    .{ 5, 6, 1, 2, 3, 4 }, //o
    .{ 4, 5, 6, 1, 2, 3 }, //y
    .{ 3, 4, 5, 6, 1, 2 }, //g
    .{ 2, 3, 4, 5, 6, 1 }, //b
    .{ 1, 2, 3, 4, 5, 6 }, //v
};

fn wpIndex(letter: u8) u8 {
    return switch (letter) {
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        else => @panic("Invalid waypoint"),
    };
}

fn wpDist(a: u8, b: u8) u8 {
    return wp_lookup_table[wpIndex(a)][wpIndex(b)];
}

/// `arena` is reset after each part, so there is no need to free anything.
/// `input` has its trailing newline stripped. Return any integer or a string.
pub fn part1(arena: Allocator, input: []const u8) !u64 {
    _ = arena;
    var res: u32 = wpDist('r', input[0]);
    for (input[0 .. input.len - 1], input[1..]) |from, to| {
        res += wpDist(from, to);
    }
    return res;
}

pub fn part2(arena: Allocator, input: []const u8) !u64 {
    _ = arena;
    // Collect counts of instructions
    var instrs: [6]u32 = @splat(0);
    for (input) |inst| {
        instrs[wpIndex(inst)] += 1;
    }
    var last_wp: u8 = 'r';
    var res: u32 = 0;
    // Colors sorted descending by distance from r, because the
    // robot always starts at r. Would need to be sorted by distance
    // from starting waypoint in case of dynamic starting point.
    const wp_colors = [6]u8{ 'r', 'v', 'b', 'g', 'y', 'o' };
    for (wp_colors) |wp_color| {
        const instr_amt = instrs[wpIndex(wp_color)];
        if (instr_amt == 0) continue;
        res += wpDist(last_wp, wp_color);
        res += wpDist(wp_color, wp_color) * (instr_amt - 1);
        last_wp = wp_color;
    }
    return res;
}

test "part 1" {
    try aoc.expectAnswer(part1, "obbvb", 16);
    try aoc.expectAnswer(part1, "roygbv", 11);
    try aoc.expectAnswer(part1, "vbgyor", 30);
    try aoc.expectAnswer(part1, "vvvvvv", 35);
}

test "part 2" {
    try aoc.expectAnswer(part2, "rybryb", 32);
    try aoc.expectAnswer(part2, "vrvbvg", 33);
    try aoc.expectAnswer(part2, "groovyyoyo", 55);
    try aoc.expectAnswer(part2, "roygbvroygbvroygbv", 103);
}
