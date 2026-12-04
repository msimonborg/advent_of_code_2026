require Aoc26

alias Aoc26.Robot

opts = Aoc26.get_opts()

opts[:input]
|> Aoc26.absolute_path()
|> File.read!()
|> String.split("\n")
|> Enum.each(fn instructions ->
  instructions =
    if opts[:part] == 2, do: Robot.maximize_distance(instructions), else: instructions

  instructions
  |> String.split("")
  |> Enum.reject(&(&1 == ""))
  |> Enum.reduce(Robot.new(), fn position, robot -> Robot.traverse(robot, position) end)
  |> then(&IO.puts(&1.distance))
end)
