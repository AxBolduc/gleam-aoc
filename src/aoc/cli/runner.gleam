//// Finds and runs solution modules by name, so new days don't need to be
//// registered anywhere. A solution for year Y, day D lives in
//// `src/aoc/solutions/yY/dayD.gleam` and exposes `pub fn part1(String)` and/or
//// `pub fn part2(String)`.

import gleam/dynamic.{type Dynamic}
import gleam/dynamic/decode
import gleam/int
import gleam/string

pub type RunError {
  ModuleNotFound
  FunctionNotFound
  Todo(message: String)
  Crashed(reason: String)
}

pub type Answer {
  Answer(value: String, microseconds: Int)
}

pub fn module_name(year: Int, day: Int) -> String {
  "aoc@solutions@y" <> int.to_string(year) <> "@day" <> int.to_string(day)
}

pub fn run_part(
  year: Int,
  day: Int,
  part: Int,
  input: String,
) -> Result(Answer, RunError) {
  let function = "part" <> int.to_string(part)
  case ffi_run_part(module_name(year, day), function, input) {
    Ok(#(value, microseconds)) -> Ok(Answer(format_answer(value), microseconds))
    Error(error) -> Error(error)
  }
}

/// Strings are printed as-is; anything else (Int, tuples, ...) is inspected.
fn format_answer(value: Dynamic) -> String {
  case decode.run(value, decode.string) {
    Ok(answer) -> answer
    Error(_) -> string.inspect(value)
  }
}

@external(erlang, "aoc_ffi", "run_part")
fn ffi_run_part(
  module: String,
  function: String,
  input: String,
) -> Result(#(Dynamic, Int), RunError)
