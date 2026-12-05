import Aoc26

alias Aoc26.Forest
require Forest

opts = get_opts()

rotation = Enum.at(Forest.rotations(), 1 - opts[:part])

execute(fn ->
  opts[:input]
  |> absolute_path()
  |> File.read!()
  |> String.split("\n-\n")
  |> Enum.each(fn forest_map ->
    forest_map
    |> Forest.scan(rotation: rotation)
    |> then(&Enum.count(&1.squares))
    |> IO.puts()
  end)
end)
