defmodule Aoc26.Mainboard do
  alias __MODULE__.Repair
  require Repair
  import Repair, only: [is_repaired: 1]

  defstruct traces: %{}, breadth: 0, depth: 0

  def new(grid) when is_map(grid) and map_size(grid) > 2 do
    %__MODULE__{
      traces: grid,
      breadth: map_size(grid),
      depth: length(grid[0])
    }
  end

  def calculate_reprint_cost(%{traces: traces, breadth: breadth} = mainboard) do
    cost = calculate_reprint_cost(traces, breadth, _y = 0, _cost = 0)
    {cost, mainboard}
  end

  def calculate_reprint_cost(_traces, breadth, y, cost) when breadth == y, do: cost

  def calculate_reprint_cost(traces, breadth, y, cost) do
    cost = row_cost(traces[y], {0, y}, cost)
    calculate_reprint_cost(traces, breadth, y + 1, cost)
  end

  def row_cost([], {_, _}, cost), do: cost

  def row_cost([tile | rest], {x, y}, cost) do
    cost = cost + tile_cost(tile, {x, y})
    row_cost(rest, {x + 1, y}, cost)
  end

  def tile_cost(tile, _position) when not is_repaired(tile), do: 0
  def tile_cost(tile, position), do: base_cost(tile) * factor(position)

  def base_cost(~c"."), do: 0
  def base_cost(~c"#"), do: 0
  def base_cost(~c"|"), do: 2
  def base_cost(~c"-"), do: 3
  def base_cost(~c"F"), do: 5
  def base_cost(~c"7"), do: 7
  def base_cost(~c"L"), do: 11
  def base_cost(~c"J"), do: 13

  def factor({x, y}), do: 1 + 1000 * x + y

  def mainboard_to_string(mainboard) do
    Enum.reduce(0..(mainboard.breadth - 1), [], fn i, acc ->
      line =
        Enum.map(mainboard.traces[i], fn
          tile when is_repaired(tile) -> tile
          _ -> ?.
        end)

      [line | acc]
    end)
    |> Stream.intersperse(?\n)
    |> Enum.reverse()
    |> to_string()
  end
end
