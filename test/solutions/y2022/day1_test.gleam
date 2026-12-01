import aoc/solutions/y2022/day1

const example_input =
  "
1000
2000
3000

4000

5000
6000

7000
8000
9000

10000"

pub fn day1_part1_test() {
  let ans = day1.part1(example_input)

  assert ans == 24_000
}

pub fn day1_part2_test() {
  let ans = day1.part2(example_input)

  assert ans == 45_000
}
