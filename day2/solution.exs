import Aoc26

alias Aoc26.Robot

opts = get_opts()

execute(fn ->
  opts[:input]
  |> absolute_path()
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
end)
