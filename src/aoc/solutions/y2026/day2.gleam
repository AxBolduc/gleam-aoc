import gleam/dict
import gleam/list
import gleam/option
import gleam/result
import gleam/string

pub type Color {
  Red
  Orange
  Yellow
  Green
  Blue
  Violet
  Other
}

fn new_color(char: String) {
  case char {
    "r" -> Ok(Red)
    "o" -> Ok(Orange)
    "y" -> Ok(Yellow)
    "g" -> Ok(Green)
    "b" -> Ok(Blue)
    "v" -> Ok(Violet)
    _ -> Error(Other)
  }
}

fn create_next_waypoints(cur_waypoint: List(Color)) {
  case cur_waypoint {
    [head, ..rest] -> [head, ..rest |> list.reverse] |> list.reverse
    [] -> []
  }
}

pub fn get_travel_distance(
  state: #(Int, List(Color)),
  instruction: Color,
) -> #(Int, List(Color)) {
  case state.1 {
    [_, next, ..] if next == instruction -> #(
      state.0 + 1,
      create_next_waypoints(state.1),
    )
    [_, ..] ->
      get_travel_distance(
        #(state.0 + 1, create_next_waypoints(state.1)),
        instruction,
      )
    [] -> #(0, [])
  }
}

fn calculate_distance(program: List(Color), waypoints: List(Color)) {
  let result =
    program
    |> list.fold(#(0, waypoints), fn(acc, item) {
      get_travel_distance(acc, item)
    })

  result.0
}

pub fn part1(input: String) -> Int {
  let waypoints = "roygbv" |> string.split("") |> list.filter_map(new_color)

  input
  |> string.split("")
  |> list.filter_map(new_color)
  |> calculate_distance(waypoints)
}

fn find_longest_jump(
  waypoints: List(Color),
  program_remaining: dict.Dict(Color, Int),
) {
  let keys =
    program_remaining
    |> dict.keys

  let res =
    list.fold(keys, #(Red, 0, []), fn(acc, item) {
      let dist = get_travel_distance(#(0, waypoints), item)

      case dist.0 > acc.1 {
        True -> #(item, dist.0, dist.1)
        False -> acc
      }
    })

  let chars_remaining = dict.get(program_remaining, res.0) |> result.unwrap(0)

  let new_remaining = case chars_remaining > 1 {
    True -> dict.insert(program_remaining, res.0, chars_remaining - 1)
    False -> dict.delete(program_remaining, res.0)
  }

  case list.length(keys) {
    x if x == 0 -> 0
    _ -> res.1 + find_longest_jump(res.2, new_remaining)
  }
}

fn create_program_freq(program: List(Color)) {
  program
  |> list.fold(dict.new(), fn(acc, item) {
    acc
    |> dict.upsert(item, fn(value) {
      case value {
        option.Some(val) -> val + 1
        option.None -> 1
      }
    })
  })
}

pub fn part2(input: String) -> Int {
  let waypoints = "roygbv" |> string.split("") |> list.filter_map(new_color)

  let program_freq =
    input
    |> string.split("")
    |> list.filter_map(new_color)
    |> create_program_freq()

  find_longest_jump(waypoints, program_freq)
}
