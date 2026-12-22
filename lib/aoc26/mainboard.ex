defmodule Aoc26.Mainboard do
  alias __MODULE__.Repair

  require Repair

  import Repair, only: [is_mode: 1, is_repaired: 1]

  defstruct traces: %{}, rows: 0, cols: 0

  @traces ~c"|-F7LJ"

  def new(%{} = grid) when map_size(grid) > 2 do
    %__MODULE__{
      traces: grid,
      rows: map_size(grid),
      cols: length(grid[0])
    }
  end

  def repair(mainboard_bin, mode \\ :simple) when is_mode(mode) and is_binary(mainboard_bin) do
    mainboard_bin
    |> String.split()
    |> Stream.with_index(fn row, i ->
      {i,
       row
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
    Enum.reduce(0..(mainboard.rows - 1), [], fn i, acc ->
      row =
        Enum.map(mainboard.traces[i], fn
          tile when is_repaired(tile) -> tile
          _ -> ?.
        end)

      [row | acc]
    end)
    |> Stream.intersperse(?\n)
    |> Enum.reverse()
    |> to_string()
  end

  def calculate_reprint_cost(%__MODULE__{traces: traces, rows: rows} = mainboard) do
    cost = calculate_reprint_cost(_cost = 0, traces, rows, _r = 0)
    {cost, mainboard}
  end

  defp calculate_reprint_cost(cost, _traces, rows, r) when rows == r, do: cost

  defp calculate_reprint_cost(cost, traces, rows, r) do
    cost
    |> add_row_cost(traces[r], {r, 0})
    |> calculate_reprint_cost(traces, rows, r + 1)
  end

  defp add_row_cost(cost, [], {_, _}), do: cost

  defp add_row_cost(cost, [tile | rest], {r, c}) do
    cost
    |> add_tile_cost(tile, {r, c})
    |> add_row_cost(rest, {r, c + 1})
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

  defp factor({r, c}), do: 1 + 1000 * c + r
end
