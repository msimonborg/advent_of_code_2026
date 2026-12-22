defmodule Aoc26.Mainboard.Repair.Simple do
  alias Aoc26.Mainboard

  use Mainboard.Repair

  def repair(%Mainboard{} = mainboard) do
    case scan_by_row(mainboard) do
      {mainboard, changes} when changes > 0 -> repair(mainboard)
      {mainboard, 0} -> mainboard
    end
  end

  defp scan_by_row(%Mainboard{} = mainboard) do
    Enum.reduce(0..(mainboard.rows - 1), {mainboard, 0}, &scan_by_row(&2, &1))
  end

  defp scan_by_row({mainboard, changes = 0}, r = 0) do
    prev = Enum.map(1..mainboard.cols, fn _ -> obstruction() end)
    row = mainboard.traces[r]
    next = mainboard.traces[r + 1]
    acc = []

    scan_row(mainboard, row, prev, next, acc, changes, r)
  end

  defp scan_by_row({%{rows: rows} = mainboard, changes}, r) when r == rows - 1 do
    prev = mainboard.traces[r - 1]
    row = mainboard.traces[r]
    next = Enum.map(1..mainboard.cols, fn _ -> obstruction() end)
    acc = []

    scan_row(mainboard, row, prev, next, acc, changes, r)
  end

  defp scan_by_row({mainboard, changes}, r) do
    prev = mainboard.traces[r - 1]
    row = mainboard.traces[r]
    next = mainboard.traces[r + 1]
    acc = []

    scan_row(mainboard, row, prev, next, acc, changes, r)
  end

  defp scan_row(mainboard, [] = _row, _prev, _next, acc, changes, r) do
    {%{mainboard | traces: Map.put(mainboard.traces, r, Enum.reverse(acc))}, changes}
  end

  defp scan_row(mainboard, row, prev, next, acc, changes, r) do
    [tile | row] = row
    [p | prev] = prev
    [n | next] = next

    {tile, changes} =
      if is_repaired(tile) do
        {tile, changes}
      else
        pre_filter_length = length(tile)
        tile = filter_candidates(tile, p, n, row, acc)
        {tile, (length(tile) < pre_filter_length && changes + 1) || changes}
      end

    scan_row(mainboard, row, prev, next, [tile | acc], changes, r)
  end

  defp filter_candidates(tile, p, n, row, acc) do
    tile
    |> compare_left(List.first(acc, obstruction()))
    |> compare_right(List.first(row, obstruction()))
    |> compare_above(p)
    |> compare_below(n)
  end

  defp compare_left(tile, left) when is_repaired(left) do
    case left do
      [trace] when trace in right_conns() -> reject(tile, anti_left_conns())
      [trace] when trace in anti_right_conns() -> reject(tile, left_conns())
    end
  end

  defp compare_left(tile, left) do
    if none?(left, right_conns()), do: reject(tile, left_conns()), else: tile
  end

  defp compare_right(tile, right) when is_repaired(right) do
    case right do
      [trace] when trace in left_conns() -> reject(tile, anti_right_conns())
      [trace] when trace in anti_left_conns() -> reject(tile, right_conns())
    end
  end

  defp compare_right(tile, right) do
    if none?(right, left_conns()), do: reject(tile, right_conns()), else: tile
  end

  defp compare_above(tile, above) when is_repaired(above) do
    case above do
      [trace] when trace in down_conns() -> reject(tile, anti_up_conns())
      [trace] when trace in anti_down_conns() -> reject(tile, up_conns())
    end
  end

  defp compare_above(tile, above) do
    if none?(above, down_conns()), do: reject(tile, up_conns()), else: tile
  end

  defp compare_below(tile, below) when is_repaired(below) do
    case below do
      [trace] when trace in up_conns() -> reject(tile, anti_down_conns())
      [trace] when trace in anti_up_conns() -> reject(tile, down_conns())
    end
  end

  defp compare_below(tile, below) do
    if none?(below, up_conns()), do: reject(tile, down_conns()), else: tile
  end

  defp reject(tile, conns), do: Enum.reject(tile, &(&1 in conns))
  defp any?(tile, conns), do: Enum.any?(tile, &(&1 in conns))
  defp none?(tile, conns), do: !any?(tile, conns)
end
