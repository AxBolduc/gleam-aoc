import aoc/solutions/y2026/day1

const example_input =
  "57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76"

pub fn day1_part1_test() {
  assert day1.part1(example_input) == 186_276
}

pub fn day1_part2_test() {
  assert day1.part2(example_input) == 193_050
}
