import aoc/solutions/y2026/day2

const example_input = "obbvb"

const example_input_two = "roygbv"

const example_input_three = "vbgyor"

const example_input_four = "vvvvvv"

pub fn day2_part1_test() {
  assert day2.part1(example_input) == 16
  assert day2.part1(example_input_two) == 11
  assert day2.part1(example_input_three) == 30
  assert day2.part1(example_input_four) == 35
}

pub fn day2_part2_test() {
  assert day2.part2("rybryb") == 32
}
