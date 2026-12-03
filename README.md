# Advent of Code 2026

Ho ho ho! Behold, a merry bundle of solutions to the 2026 Advent of Code, written in Elixir.

## Requirements
This codebase was developed and tested with Elixir version `1.20.4-otp-29` and Erlang/OTP version `29.1.2`. There are no third party dependencies being used, and most likely the source code will be compatible with earlier Elixir/Erlang/OTP versions, but I haven't tested against them.

## Basic usage
Every day of the AoC calendar is contained in its own directory. Within each directory, the solution code is in `solution.exs` and the puzzle input is in `input.txt`. Some directories may have an example input in `example.txt`, which was used to verify correct solution outputs before processing the main puzzle input. Every day of the calendar has two parts, so solutions will output different results for part one or two.

To process a solution, run `mix run day(n)/solution.exs --input (input|example).txt --part (1|2)`

For example, to find the solution to day 1 part 2 with the main puzzle input, type this into your terminal:

```bash
$ mix run day1/solution.exs --input input.txt --part 2
```

The results will be printed to the terminal. Merry xmas!

## Purpose

To practice pure functional programming in Elixir. Every solution should be expressed as an unbroken pipeline from input to output. Joy to the world!

