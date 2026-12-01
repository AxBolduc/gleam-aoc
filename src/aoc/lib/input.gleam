import gleam/list
import gleam/string

pub fn split_input_by_line(input: String) -> List(String) {
  input
  |> string.split("\n")
  |> list.map(string.trim)
  |> trim_trailing_whitespace
}

fn trim_trailing_whitespace(split_input: List(String)) -> List(String) {
  let reversed_list = split_input |> list.reverse

  case reversed_list {
    [x, ..xs] if x == "" -> xs
    _ -> reversed_list
  }
  |> list.reverse
}

/// Chunks input by blank lines, lists are reverse order
pub fn chunk_lines_by_blank_line(lines: List(String)) -> List(List(String)) {
  lines
  |> list.fold([], fn(acc, line) {
    case acc {
      [] -> [[line]]
      [_x, ..] if line == "" -> [[], ..acc]
      [x, ..xs] -> [[line, ..x], ..xs]
    }
  })
}
