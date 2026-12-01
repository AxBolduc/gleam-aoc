# aoc

Advent of Code solutions in Gleam, with a CLI that downloads puzzle inputs and runs solutions.

## Setup

Log in to adventofcode.com, copy the value of the `session` cookie from your browser's dev tools, and either:

```sh
echo "<cookie value>" > .aoc_session   # gitignored
# or
export AOC_SESSION="<cookie value>"
```

The AoC maintainer asks automated tools to identify themselves. You can set `AOC_USER_AGENT` to something with your contact info, e.g. `github.com/you/gleam-aoc by you@example.com`.

## Usage

```sh
gleam run -- new 2022 1                 # create the solution and test files
gleam run -- run 2022 1                 # run both parts (downloads the input if needed)
gleam run -- run 2022 1 2               # run only part 2
gleam run -- run 2022 1 --input ex.txt  # run against another file, e.g. an example
gleam run -- fetch 2022 1               # just download the input
gleam run -- fetch 2022 1 --force       # download it again
```

Inputs are cached in `inputs/<year>/day<day>.txt` (gitignored, since AoC asks that inputs not be shared), so each input is downloaded only once.

## Adding a solution

```sh
gleam run -- new 2022 5
```

This creates `src/aoc/solutions/y2022/day5.gleam` with `part1` and `part2` stubs, and `test/solutions/y2022/day5_test.gleam` with a test for each part against an example input. Files that already exist are never overwritten. Paste the puzzle's example into `example_input` and replace the `todo`s in the tests with the expected answers.

You don't need to register anything: the CLI finds the module by name. Parts can return any type. Strings are printed as-is, and anything else is printed with `string.inspect`. A part that still hits a `todo` shows as "todo", and a part that doesn't exist shows as "not implemented".

## Development

```sh
gleam test  # Run the tests
```
