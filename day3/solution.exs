require Aoc26

alias Aoc26.Forest
require Forest

opts = Aoc26.get_opts()

rotation = Enum.at(Forest.rotations(), 1 - opts[:part])

opts[:input]
|> Aoc26.absolute_path()
|> File.read!()
|> String.split("\n-\n")
|> Enum.each(fn forest_map ->
  forest_map
  |> Forest.scan(rotation: rotation)
  |> then(&Enum.count(&1.squares))
  |> IO.puts()
end)
