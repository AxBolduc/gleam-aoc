import aoc/lib/input
import aoc/lib/math
import gleam/int
import gleam/list
import gleam/result

pub fn part1(input: String) -> Int {
  input
  |> input.split_input_by_line
  |> input.chunk_lines_by_blank_line
  |> sum_elves
  |> list.max(int.compare)
  |> result.unwrap(0)
}

pub fn part2(input: String) -> Int {
  input
  |> input.split_input_by_line
  |> input.chunk_lines_by_blank_line
  |> sum_elves
  |> list.sort(int.compare)
  |> list.reverse
  |> list.take(3)
  |> math.sum_list
}

fn sum_elves(elves: List(List(String))) -> List(Int) {
  elves |> list.map(sum_calories_for_elf)
}

fn sum_calories_for_elf(elf: List(String)) -> Int {
  elf
  |> list.fold(0, fn(acc, cal) {
    let cal_value = int.parse(cal)

    case cal_value {
      Ok(value) -> acc + value
      Error(_) -> acc
    }
  })
}
