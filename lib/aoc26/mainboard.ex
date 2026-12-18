defmodule Aoc26.Mainboard do
  alias __MODULE__.Repair

  require Repair

  import Repair, only: [is_mode: 1, is_repaired: 1]

  defstruct traces: %{}, breadth: 0, depth: 0

  @traces ~c"|-F7LJ"

  def new(%{} = grid) when map_size(grid) > 2 do
    %__MODULE__{
      traces: grid,
      breadth: map_size(grid),
      depth: length(grid[0])
    }
  end

  def repair(mainboard_bin, mode \\ :simple) when is_mode(mode) and is_binary(mainboard_bin) do
    mainboard_bin
    |> String.split()
    |> Stream.with_index(fn line, i ->
      {i,
       line
       |> to_charlist()
       |> Enum.map(fn
         ?. -> @traces
         char -> [char]
       end)}
    end)
    |> Enum.into(%{})
    |> new()
    |> Repair.repair(mode)
  end

  def mainboard_to_string(%__MODULE__{} = mainboard) do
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

  def calculate_reprint_cost(%__MODULE__{traces: traces, breadth: breadth} = mainboard) do
    cost = calculate_reprint_cost(_cost = 0, traces, breadth, _y = 0)
    {cost, mainboard}
  end

  defp calculate_reprint_cost(cost, _traces, breadth, y) when breadth == y, do: cost

  defp calculate_reprint_cost(cost, traces, breadth, y) do
    cost
    |> add_row_cost(traces[y], {0, y})
    |> calculate_reprint_cost(traces, breadth, y + 1)
  end

  defp add_row_cost(cost, [], {_, _}), do: cost

  defp add_row_cost(cost, [tile | rest], {x, y}) do
    cost
    |> add_tile_cost(tile, {x, y})
    |> add_row_cost(rest, {x + 1, y})
  end

  defp add_tile_cost(cost, tile, _position) when not is_repaired(tile), do: cost
  defp add_tile_cost(cost, tile, position), do: base_cost(tile) * factor(position) + cost

  defp base_cost(~c"."), do: 0
  defp base_cost(~c"#"), do: 0
  defp base_cost(~c"|"), do: 2
  defp base_cost(~c"-"), do: 3
  defp base_cost(~c"F"), do: 5
  defp base_cost(~c"7"), do: 7
  defp base_cost(~c"L"), do: 11
  defp base_cost(~c"J"), do: 13

  defp factor({x, y}), do: 1 + 1000 * x + y
end
