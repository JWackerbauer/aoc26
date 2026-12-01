# Advent of Code 2026 in Zig

Workspace setup was created with AI assistance, all solutions are programmed by hand.

Requires Zig 0.17 (`brew install zig zls`).

## One-time setup

Copy the `session` cookie from adventofcode.com (browser dev tools → Application → Cookies) into `.aoc-session`:

```sh
echo 'paste-cookie-here' > .aoc-session
```

Then tell the AoC servers who is fetching (the author asks automated tools to include contact info):

```sh
echo 'github.com/you/aoc-2026 by you@example.com' > .aoc-user-agent
```

Both files are gitignored. `$AOC_SESSION` and `$AOC_USER_AGENT` take precedence over the files if set.

## Daily loop

The day argument is optional everywhere and defaults to today's puzzle.

```sh
./aoc new            # scaffold src/days/dayNN.zig + fetch input/dayNN.txt
./aoc watch          # rerun example tests and real input on every save
./aoc run            # solve once (add -r for ReleaseFast)
./aoc run 3 ex.txt   # solve day 3 with another input file
./aoc submit 1 1234  # submit 1234 as part 1 of today's puzzle
./aoc all -r         # every day, with timings
```

Each `src/days/dayNN.zig` exports `part1` and `part2`:

```zig
pub fn part1(arena: Allocator, input: []const u8) !u64
```

- `arena` is freed after each part, so there is no need to free anything.
- `input` has its trailing newline stripped.
- Return any integer or a string. Return `error.Todo` (the template default) and the part shows as `todo`, with its test skipped.
- Paste the puzzle's example into `example` and its answer into the `expectAnswer` tests.

## Modules

- `@import("util")` → `src/util.zig`: your own helpers, shared by every day. Tests in it run with `zig build test`.
- `@import("aoc")` → `src/aoc.zig`: workspace plumbing (`expectAnswer` for tests, used by the runner too).

## Plain zig build

`./aoc` is a thin wrapper. The same things via `zig build`:

```sh
zig build run -Dday=1 [-Doptimize=ReleaseFast] [-- path/to/input]
zig build test [-Dday=1] [-Dtest-filter="part 2"]
zig build check   # type-check only; ZLS uses this for diagnostics on save
```

New day files are picked up automatically, with no registration step.
