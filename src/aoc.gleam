import aoc/cli/fetch
import aoc/cli/runner
import aoc/cli/scaffold
import argv
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import simplifile

const usage =
  "Usage:
  gleam run -- new <year> <day>
      Create the solution and test files for a day. Existing files are
      left alone.

  gleam run -- run <year> <day> [part] [--input <file>]
      Run a solution. Downloads and caches the input first if needed.
      Runs both parts unless a part (1 or 2) is given.
      --input <file>  use this file instead of the real input

  gleam run -- fetch <year> <day> [--force]
      Download the input to inputs/<year>/day<day>.txt.
      --force  download again even if the input is already cached

The adventofcode.com session cookie is read from AOC_SESSION or .aoc_session."

type Command {
  Run(year: Int, day: Int, parts: List(Int), input_file: Result(String, Nil))
  Fetch(year: Int, day: Int, force: Bool)
  New(year: Int, day: Int)
  Help
}

pub fn main() -> Nil {
  let outcome = {
    use command <- result.try(parse_args(argv.load().arguments))
    execute(command)
  }

  case outcome {
    Ok(Nil) -> Nil
    Error(message) -> {
      io.println_error("error: " <> message)
      halt(1)
    }
  }
}

fn parse_args(args: List(String)) -> Result(Command, String) {
  case args {
    [] | ["help"] | ["-h"] | ["--help"] -> Ok(Help)

    ["run", year, day, ..rest] -> {
      use year <- result.try(parse_year(year))
      use day <- result.try(parse_day(day))
      parse_run_options(
        rest,
        Run(year:, day:, parts: [1, 2], input_file: Error(Nil)),
      )
    }

    ["new", year, day] -> {
      use year <- result.try(parse_year(year))
      use day <- result.try(parse_day(day))
      Ok(New(year:, day:))
    }

    ["fetch", year, day, ..rest] -> {
      use year <- result.try(parse_year(year))
      use day <- result.try(parse_day(day))
      case rest {
        [] -> Ok(Fetch(year:, day:, force: False))
        ["--force"] -> Ok(Fetch(year:, day:, force: True))
        _ -> Error("unexpected arguments: " <> string.join(rest, " "))
      }
    }

    _ -> Error("invalid arguments\n\n" <> usage)
  }
}

fn parse_run_options(
  args: List(String),
  command: Command,
) -> Result(Command, String) {
  case args, command {
    [], _ -> Ok(command)
    ["--input", path, ..rest], Run(..) ->
      parse_run_options(rest, Run(..command, input_file: Ok(path)))
    ["1", ..rest], Run(..) ->
      parse_run_options(rest, Run(..command, parts: [1]))
    ["2", ..rest], Run(..) ->
      parse_run_options(rest, Run(..command, parts: [2]))
    [arg, ..], _ -> Error("unexpected argument: " <> arg)
  }
}

fn parse_year(arg: String) -> Result(Int, String) {
  case int.parse(arg) {
    Ok(year) if year >= 2015 -> Ok(year)
    _ -> Error("invalid year: " <> arg)
  }
}

fn parse_day(arg: String) -> Result(Int, String) {
  case int.parse(arg) {
    Ok(day) if day >= 1 && day <= 25 -> Ok(day)
    _ -> Error("invalid day: " <> arg <> " (expected 1-25)")
  }
}

fn execute(command: Command) -> Result(Nil, String) {
  case command {
    Help -> Ok(io.println(usage))

    New(year:, day:) -> {
      use files <- result.try(scaffold.create(year, day))
      list.each(files, fn(file) {
        case file {
          scaffold.Created(path) -> io.println("Created " <> path)
          scaffold.AlreadyExists(path) ->
            io.println("Already exists, skipped " <> path)
        }
      })
      Ok(Nil)
    }

    Fetch(year:, day:, force:) -> {
      let path = fetch.input_path(year, day)
      case force, simplifile.is_file(path) {
        False, Ok(True) -> Ok(io.println("Already cached: " <> path))
        _, _ -> {
          use _ <- result.try(fetch.download(year, day))
          Ok(io.println("Saved " <> path))
        }
      }
    }

    Run(year:, day:, parts:, input_file:) -> {
      use input <- result.try(case input_file {
        Ok(path) ->
          simplifile.read(path)
          |> result.map_error(fn(error) {
            "could not read "
            <> path
            <> ": "
            <> simplifile.describe_error(error)
          })
        Error(Nil) -> fetch.get_input(year, day)
      })

      io.println(
        "Advent of Code "
        <> int.to_string(year)
        <> ", day "
        <> int.to_string(day),
      )
      parts
      |> list.map(fn(part) { run_and_report(year, day, part, input) })
      |> result.all
      |> result.replace(Nil)
    }
  }
}

fn run_and_report(
  year: Int,
  day: Int,
  part: Int,
  input: String,
) -> Result(Nil, String) {
  let label = "  part " <> int.to_string(part) <> ": "
  case runner.run_part(year, day, part, input) {
    Ok(runner.Answer(value:, microseconds:)) -> {
      io.println(
        label <> value <> "  (" <> format_duration(microseconds) <> ")",
      )
      Ok(Nil)
    }
    Error(runner.FunctionNotFound) -> {
      io.println(label <> "not implemented")
      Ok(Nil)
    }
    Error(runner.Todo(message)) -> {
      io.println(label <> "todo (" <> message <> ")")
      Ok(Nil)
    }
    Error(runner.Crashed(reason)) -> {
      io.println(label <> "crashed")
      Error("part " <> int.to_string(part) <> " crashed: " <> reason)
    }
    Error(runner.ModuleNotFound) ->
      Error(
        "no solution found at "
        <> scaffold.solution_path(year, day)
        <> ". Create it with `gleam run -- new "
        <> int.to_string(year)
        <> " "
        <> int.to_string(day)
        <> "`.",
      )
  }
}

fn format_duration(microseconds: Int) -> String {
  case microseconds {
    us if us < 1000 -> int.to_string(us) <> "µs"
    us if us < 1_000_000 -> int.to_string(us / 1000) <> "ms"
    us ->
      int.to_string(us / 1_000_000)
      <> "."
      <> string.pad_start(int.to_string(us % 1_000_000 / 1000), 3, "0")
      <> "s"
  }
}

@external(erlang, "aoc_ffi", "halt")
fn halt(code: Int) -> Nil
