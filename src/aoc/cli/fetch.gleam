//// Downloads puzzle inputs from adventofcode.com and caches them on disk so
//// each input is only requested once.

import envoy
import gleam/http/request
import gleam/httpc
import gleam/int
import gleam/result
import gleam/string
import simplifile

const session_file = ".aoc_session"

const default_user_agent = "github.com/gleam-aoc input fetcher"

pub fn input_path(year: Int, day: Int) -> String {
  input_dir(year) <> "/day" <> int.to_string(day) <> ".txt"
}

fn input_dir(year: Int) -> String {
  "inputs/" <> int.to_string(year)
}

/// Returns the cached input, downloading it first if it isn't cached yet.
pub fn get_input(year: Int, day: Int) -> Result(String, String) {
  let path = input_path(year, day)
  case simplifile.read(path) {
    Ok(contents) -> Ok(contents)
    Error(_) -> download(year, day)
  }
}

/// Downloads the input and writes it to the cache, replacing any cached copy.
pub fn download(year: Int, day: Int) -> Result(String, String) {
  use session <- result.try(session_token())
  use body <- result.try(request_input(year, day, session))

  let path = input_path(year, day)
  use _ <- result.try(
    simplifile.create_directory_all(input_dir(year))
    |> result.map_error(file_error(path, _)),
  )
  use _ <- result.try(
    simplifile.write(to: path, contents: body)
    |> result.map_error(file_error(path, _)),
  )
  Ok(body)
}

fn request_input(
  year: Int,
  day: Int,
  session: String,
) -> Result(String, String) {
  let url =
    "https://adventofcode.com/"
    <> int.to_string(year)
    <> "/day/"
    <> int.to_string(day)
    <> "/input"
  let assert Ok(req) = request.to(url)
  let user_agent =
    envoy.get("AOC_USER_AGENT") |> result.unwrap(default_user_agent)
  let req =
    req
    |> request.set_header("cookie", "session=" <> session)
    |> request.set_header("user-agent", user_agent)

  case httpc.send(req) {
    Ok(resp) if resp.status == 200 -> Ok(resp.body)
    Ok(resp) if resp.status == 404 ->
      Error(
        "Input not found (404). The puzzle may not be unlocked yet: " <> url,
      )
    Ok(resp) if resp.status == 400 || resp.status >= 500 ->
      Error(
        "Request rejected with status "
        <> int.to_string(resp.status)
        <> ". Your session cookie is probably invalid or expired.",
      )
    Ok(resp) ->
      Error(
        "Unexpected status "
        <> int.to_string(resp.status)
        <> ": "
        <> string.trim(resp.body),
      )
    Error(error) -> Error("HTTP request failed: " <> string.inspect(error))
  }
}

fn session_token() -> Result(String, String) {
  let from_env = envoy.get("AOC_SESSION") |> result.map(string.trim)
  let from_file =
    simplifile.read(session_file)
    |> result.map(string.trim)
    |> result.replace_error(Nil)

  case result.or(from_env, from_file) {
    Ok(token) if token != "" -> Ok(token)
    _ ->
      Error(
        "No session token found. Set AOC_SESSION or put your adventofcode.com "
        <> "`session` cookie value in "
        <> session_file
        <> ".",
      )
  }
}

fn file_error(path: String, error: simplifile.FileError) -> String {
  "Could not write " <> path <> ": " <> simplifile.describe_error(error)
}
