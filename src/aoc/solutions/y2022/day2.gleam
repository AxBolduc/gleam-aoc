import aoc/lib/input
import aoc/lib/math
import gleam/list
import gleam/string

type Shape {
  Rock
  Paper
  Scisors
  Other
}

type Outcome {
  Win
  Loss
  Draw
}

fn new_shape(input: String) {
  case input {
    "A" -> Rock
    "X" -> Rock
    "B" -> Paper
    "Y" -> Paper
    "C" -> Scisors
    "Z" -> Scisors
    _ -> Other
  }
}

fn new_outcome(input: String) {
  case input {
    "X" -> Loss
    "Y" -> Draw
    "Z" -> Win
    _ -> Loss
  }
}

fn determine_outcome(game: #(Shape, Shape)) {
  case game.0, game.1 {
    Rock, Rock -> Draw
    Rock, Paper -> Win
    Rock, Scisors -> Loss
    Rock, Other -> Loss
    Paper, Paper -> Draw
    Paper, Rock -> Loss
    Paper, Scisors -> Win
    Paper, Other -> Loss
    Scisors, Scisors -> Draw
    Scisors, Rock -> Win
    Scisors, Paper -> Loss
    Scisors, Other -> Loss
    _, _ -> Loss
  }
}

fn score_shape(shape: Shape) {
  case shape {
    Rock -> 1
    Paper -> 2
    Scisors -> 3
    Other -> 0
  }
}

fn score_outcome(outcome: Outcome) {
  case outcome {
    Win -> 6
    Draw -> 3
    Loss -> 0
  }
}

fn score_game(game: #(Shape, Shape)) {
  let outcome_score = game |> determine_outcome |> score_outcome
  let shape_score = game.1 |> score_shape

  outcome_score + shape_score
}

pub fn part1(input: String) -> Int {
  input
  |> input.split_input_by_line
  |> list.map(fn(line) {
    case string.split(line, " ") {
      [opp, you, ..] -> #(new_shape(opp), new_shape(you))
      _ -> #(Other, Other)
    }
    |> score_game
  })
  |> math.sum_list
}

fn get_required_throw(opp_throw: Shape, desired_outcome: Outcome) {
  case opp_throw, desired_outcome {
    Rock, Win -> Paper
    Rock, Draw -> Rock
    Rock, Loss -> Scisors
    Paper, Win -> Scisors
    Paper, Draw -> Paper
    Paper, Loss -> Rock
    Scisors, Win -> Rock
    Scisors, Draw -> Scisors
    Scisors, Loss -> Paper
    Other, Win -> Other
    Other, Loss -> Other
    Other, Draw -> Other
  }
}

pub fn part2(input: String) -> Int {
  input
  |> input.split_input_by_line
  |> list.map(fn(line) {
    case string.split(line, " ") {
      [throw, outcome, ..] -> #(
        new_shape(throw),
        get_required_throw(new_shape(throw), new_outcome(outcome)),
      )
      _ -> #(Other, Other)
    }
    |> score_game
  })
  |> math.sum_list
}
