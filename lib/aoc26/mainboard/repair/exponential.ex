defmodule Aoc26.Mainboard.Repair.Exponential do
  @moduledoc """
  This algorithm works but runs in exponential time. It returns the correct result in a reasonable amount
  of time on small inputs but runs indefinitely on the real input. The complexity is something like
  `(total_choices / damaged_tiles) ** damaged_tiles`, which is a *very* large overflow integer.

  Let it be a lesson in what *not* to do.
  """

  alias Aoc26.Mainboard

  use Mainboard.Repair

  @up {0, -1}
  @down {0, 1}
  @right {1, 0}
  @left {-1, 0}

  defstruct graph: %{}, repairs: %{}, ntraces: 0, visited: MapSet.new()
  def new(), do: %__MODULE__{}

  def new(%Mainboard{} = mainboard) do
    ntraces =
      Enum.reduce(mainboard.traces, 0, fn {_, row}, acc ->
        acc + Enum.count(row, &(&1 != obstruction()))
      end)

    %__MODULE__{graph: build_graph(mainboard), ntraces: ntraces}
  end

  def repair(%Mainboard{} = mainboard) do
    mainboard
    |> Mainboard.Repair.Simple.repair()
    |> new()
  end

  def build_graph(%Mainboard{} = mainboard) do
    Enum.reduce(mainboard.traces, %{}, fn {y, row}, graph ->
      row =
        row
        |> Stream.with_index()
        |> Enum.reduce(%{}, fn {trace, x}, graph_row -> Map.put(graph_row, x, trace) end)

      Map.put(graph, y, row)
    end)
  end

  def traverse(%__MODULE__{} = repair) do
    current = {0, 0}
    next = apply_diff(@right, current)
    traverse(next, current, repair)
  end

  def traverse({0, 0} = current, _, repair) do
    %{ntraces: ntraces, visited: visited} = repair
    IO.puts("hi")
    IO.puts("visited: #{MapSet.size(visited)}")
    IO.puts("ntraces: #{ntraces}")

    case MapSet.size(visited) + 1 do
      ^ntraces -> {:ok, add_visited(repair, current)}
      _ -> {:error, repair}
    end
  end

  def traverse(current, last, repair) do
    repair = add_visited(repair, current)
    tile = lookup(repair.graph, current)
    valid_moves = valid_moves(tile, current, last, repair.visited)

    with true <- !is_repaired(tile),
         preferred <- next_in_vector(current, last),
         true <- preferred in valid_moves,
         [h | _] <- valid_moves,
         true <- h != preferred do
      valid_moves
      |> Enum.reject(&(&1 == preferred))
      |> List.insert_at(0, preferred)
      |> traverse(current, last, repair)
    else
      _ -> traverse(valid_moves, current, last, repair)
    end
  end

  def traverse([], current, _, repair), do: {:error, remove_visited(repair, current)}

  def traverse([move | rest] = _moves, current, last, repair) do
    case traverse(move, current, repair) do
      {:error, repair} ->
        traverse(rest, current, last, repair)

      {:ok, repair} ->
        diff1 = diff(move, current)
        diff2 = diff(last, current)
        trace = trace(diff1, diff2)
        {:ok, add_repair(repair, current, trace)}
    end
  end

  def add_visited(repair, current) do
    %{repair | visited: MapSet.put(repair.visited, current)}
  end

  def remove_visited(repair, current) do
    %{repair | visited: MapSet.delete(repair.visited, current)}
  end

  def add_repair(repair, current, trace) do
    %{repair | repairs: Map.put(repair.repairs, current, trace)}
  end

  @spec lookup(map(), {integer(), integer()}) :: charlist()
  def lookup(graph, {x, y} = _coordinates), do: graph[y][x]

  @spec next_in_vector({integer(), integer()}, {integer(), integer()}) :: {integer(), integer()}
  def next_in_vector(current, last) do
    diff = diff(current, last)
    apply_diff(diff, current)
  end

  def contained_in_graph?({x, y}, _) when x < 0 or y < 0, do: false

  def contained_in_graph?({x, y}, %{0 => row} = graph) do
    x < map_size(row) and y < map_size(graph)
  end

  ## valid_moves/4 and private functions
  @spec valid_moves(charlist(), tuple(), tuple(), MapSet.t()) :: list()
  def valid_moves(traces, current, last, visited) when is_list(traces) do
    traces
    |> Enum.flat_map(&valid_move(&1, current, last))
    |> MapSet.new()
    |> MapSet.difference(visited)
    |> Enum.to_list()
  end

  @spec valid_move(non_neg_integer(), tuple(), tuple()) :: list(tuple())
  def valid_move(?-, current, last), do: valid_move([@right, @left], current, last)
  def valid_move(?|, current, last), do: valid_move([@up, @down], current, last)
  def valid_move(?F, current, last), do: valid_move([@right, @down], current, last)
  def valid_move(?L, current, last), do: valid_move([@right, @up], current, last)
  def valid_move(?7, current, last), do: valid_move([@left, @down], current, last)
  def valid_move(?J, current, last), do: valid_move([@left, @up], current, last)

  @spec valid_move(list(tuple()), tuple(), tuple()) :: list(tuple())
  def valid_move(diffs, current, last) when is_list(diffs) do
    moves = Stream.map(diffs, &apply_diff(&1, current))

    if last in moves do
      Enum.reject(moves, &(&1 == last))
    else
      []
    end
  end

  def trace(diff1, diff2) do
    case Enum.sort([diff1, diff2]) do
      [@up, @down] -> ~c"|"
      [@left, @right] -> ~c"-"
      [@down, @right] -> ~c"F"
      [@up, @right] -> ~c"L"
      [@left, @down] -> ~c"7"
      [@left, @up] -> ~c"J"
    end
  end

  def diff({x1, y1} = _coord1, {x2, y2} = _coord2), do: {x1 - x2, y1 - y2}

  def apply_diff({dx, dy} = _diff, {x, y} = _coordinates), do: {x + dx, y + dy}
end
