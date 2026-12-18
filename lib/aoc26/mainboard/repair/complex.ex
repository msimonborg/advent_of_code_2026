defmodule Aoc26.Mainboard.Repair.Complex do
  alias Aoc26.Mainboard

  use Mainboard.Repair

  defstruct graph: %{}, visited: MapSet.new(), unvisited: MapSet.new()

  def new(), do: new(%{})

  def new(%Mainboard{} = mainboard) do
    graph = build_graph(mainboard)
    unvisited = build_unvisited_set(graph)
    %__MODULE__{graph: graph, unvisited: unvisited}
  end

  def new(%{} = graph), do: %__MODULE__{graph: graph}

  def repair(%Mainboard{} = mainboard) do
    mainboard
    |> Mainboard.Repair.Simple.repair()
    |> new()
  end

  defp build_unvisited_set(%{} = graph) do
    Enum.reduce(graph, MapSet.new(), fn {y, row}, unvisited ->
      Enum.reduce(row, unvisited, fn {x, _}, unvisited -> MapSet.put(unvisited, {x, y}) end)
    end)
  end

  defp build_graph(%Mainboard{} = mainboard) do
    Enum.reduce(mainboard.traces, %{}, fn {y, row}, graph ->
      row =
        row
        |> Stream.with_index()
        |> Enum.reduce(%{}, fn {tile, x}, graph_row -> Map.put(graph_row, x, tile) end)

      Map.put(graph, y, row)
    end)
  end

  def lookup(graph, {x, y} = _coordinates), do: graph[y][x]
end
