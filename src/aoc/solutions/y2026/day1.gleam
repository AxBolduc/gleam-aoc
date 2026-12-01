import aoc/lib/input
import aoc/lib/math
import gleam/dict
import gleam/int
import gleam/list
import gleam/option
import gleam/order
import gleam/result

pub fn part1(input: String) -> Int {
  input
  |> input.split_input_by_line
  |> create_part_frequency_dict
  |> dict.to_list
  |> list.sort(sort_by_frequency)
  |> list.take(3)
  |> list.map(fn(item) { item.0 |> int.parse |> result.unwrap(0) })
  |> math.mult_list
}

fn sort_by_frequency(a: #(String, Int), b: #(String, Int)) -> order.Order {
  case a {
    _ if a.1 > b.1 -> order.Lt
    _ if a.1 < b.1 -> order.Gt
    _ -> order.Eq
  }
}

fn create_part_frequency_dict(lines: List(String)) {
  lines
  |> list.fold(dict.new(), fn(acc, part) {
    case part {
      "" -> acc
      _ ->
        acc
        |> dict.upsert(part, fn(dict_val) {
          case dict_val {
            option.Some(val) -> val + 1
            option.None -> 1
          }
        })
    }
  })
}

pub fn part2(input: String) -> Int {
  input
  |> input.split_input_by_line
  |> create_part_frequency_dict
  |> dict.to_list
  |> list.sort(sort_by_frequency)
  |> list.reverse()
  |> list.take(3)
  |> list.map(fn(item) { item.0 |> int.parse |> result.unwrap(0) })
  |> math.mult_list()
}
