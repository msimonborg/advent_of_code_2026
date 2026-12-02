defmodule Robot do
  def new do
    %{
      distance: 0,
      current_position: "r",
      map: %{"o" => 1, "y" => 2, "g" => 3, "b" => 4, "v" => 5, "r" => 6}
    }
  end

  def traverse(%{current_position: pos, map: map} = robot, next) do
    here = map[pos]
    there = map[next]
    offset = if here >= there, do: 6, else: 0
    traversal = offset + there - here
    %{robot | distance: robot.distance + traversal, current_position: next}
  end

  def maximize_distance(instructions) when is_binary(instructions) do
    map = new().map

    instructions
    |> String.split("")
    |> Enum.reject(&(&1 == ""))
    |> Enum.sort(&(map[&1] >= map[&2]))
    |> Enum.join()
  end
end

{[input: input], _, _} = OptionParser.parse_head(System.argv(), switches: [input: :string])

input
|> File.read!()
|> String.split("\n")
|> Enum.each(fn instructions ->
  instructions
  # Comment out the line below to solve part 1
  |> Robot.maximize_distance()
  |> String.split("")
  |> Enum.reject(&(&1 == ""))
  |> Enum.reduce(Robot.new(), fn position, robot -> Robot.traverse(robot, position) end)
  |> then(&IO.puts(&1.distance))
end)
