//// Creates the solution and test files for a new day from templates.

import gleam/int
import gleam/list
import gleam/result
import gleam/string
import simplifile

pub type Created {
  Created(path: String)
  AlreadyExists(path: String)
}

pub fn solution_path(year: Int, day: Int) -> String {
  "src/aoc/solutions/"
  <> year_dir(year)
  <> "/day"
  <> int.to_string(day)
  <> ".gleam"
}

pub fn test_path(year: Int, day: Int) -> String {
  "test/solutions/"
  <> year_dir(year)
  <> "/day"
  <> int.to_string(day)
  <> "_test.gleam"
}

/// Writes any of the day's files that don't exist yet. Existing files are
/// never overwritten.
pub fn create(year: Int, day: Int) -> Result(List(Created), String) {
  [
    #(solution_path(year, day), solution_template()),
    #(test_path(year, day), test_template(year, day)),
  ]
  |> list.try_map(fn(file) { create_file(file.0, file.1) })
}

fn create_file(path: String, contents: String) -> Result(Created, String) {
  case simplifile.is_file(path) {
    Ok(True) -> Ok(AlreadyExists(path))
    _ -> {
      let describe = fn(error) {
        "could not write " <> path <> ": " <> simplifile.describe_error(error)
      }
      use _ <- result.try(
        simplifile.create_directory_all(parent_dir(path))
        |> result.map_error(describe),
      )
      use _ <- result.try(
        simplifile.write(to: path, contents:) |> result.map_error(describe),
      )
      Ok(Created(path))
    }
  }
}

pub fn solution_template() -> String {
  "pub fn part1(input: String) -> Int {
  todo as \"solve part 1\"
}

pub fn part2(input: String) -> Int {
  todo as \"solve part 2\"
}
"
}

pub fn test_template(year: Int, day: Int) -> String {
  let module = "day" <> int.to_string(day)

  "import aoc/solutions/" <> year_dir(year) <> "/" <> module <> "

const example_input = \"\"

pub fn " <> module <> "_part1_test() {
  assert " <> module <> ".part1(example_input) == todo as \"expected answer for the example\"
}

pub fn " <> module <> "_part2_test() {
  assert " <> module <> ".part2(example_input) == todo as \"expected answer for the example\"
}
"
}

fn year_dir(year: Int) -> String {
  "y" <> int.to_string(year)
}

fn parent_dir(path: String) -> String {
  path
  |> string.split("/")
  |> list.reverse
  |> list.drop(1)
  |> list.reverse
  |> string.join("/")
}
