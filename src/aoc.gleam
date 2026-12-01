import aoc/day1
import gleam/int
import gleam/io

pub fn main() -> Nil {
  let ans = day1.part1("")

  io.println(int.to_string(ans))
}
