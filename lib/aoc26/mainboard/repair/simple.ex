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
    Enum.reduce(0..(mainboard.breadth - 1), {mainboard, 0}, &scan_by_row(&2, &1))
  end

  defp scan_by_row({mainboard, changes = 0}, i = 0) do
    prev = Enum.map(1..mainboard.depth, fn _ -> obstruction() end)
    row = mainboard.traces[i]
    next = mainboard.traces[i + 1]
    acc = []

    scan_row(mainboard, row, prev, next, acc, changes, i)
  end

  defp scan_by_row({%{breadth: breadth} = mainboard, changes}, i) when i == breadth - 1 do
    prev = mainboard.traces[i - 1]
    row = mainboard.traces[i]
    next = Enum.map(1..mainboard.depth, fn _ -> obstruction() end)
    acc = []

    scan_row(mainboard, row, prev, next, acc, changes, i)
  end

  defp scan_by_row({mainboard, changes}, i) do
    prev = mainboard.traces[i - 1]
    row = mainboard.traces[i]
    next = mainboard.traces[i + 1]
    acc = []

    scan_row(mainboard, row, prev, next, acc, changes, i)
  end

  defp scan_row(mainboard, [] = _row, _prev, _next, acc, changes, i) do
    {%{mainboard | traces: Map.put(mainboard.traces, i, Enum.reverse(acc))}, changes}
  end

  defp scan_row(mainboard, row, prev, next, acc, changes, i) do
    [r | row] = row
    [p | prev] = prev
    [n | next] = next

    {r, changes} =
      if is_repaired(r) do
        {r, changes}
      else
        pre_filter_length = length(r)
        r = filter_candidates(r, p, n, row, acc)
        {r, (length(r) < pre_filter_length && changes + 1) || changes}
      end

    scan_row(mainboard, row, prev, next, [r | acc], changes, i)
  end

  defp filter_candidates(r, p, n, row, acc) do
    r
    |> compare_left(List.first(acc, obstruction()))
    |> compare_right(List.first(row, obstruction()))
    |> compare_above(p)
    |> compare_below(n)
  end

  defp compare_left(r, left) when is_repaired(left) do
    case left do
      [trace] when trace in right_conns() -> reject(r, anti_left_conns())
      [trace] when trace in anti_right_conns() -> reject(r, left_conns())
    end
  end

  defp compare_left(r, left) do
    if none?(left, right_conns()), do: reject(r, left_conns()), else: r
  end

  defp compare_right(r, right) when is_repaired(right) do
    case right do
      [trace] when trace in left_conns() -> reject(r, anti_right_conns())
      [trace] when trace in anti_left_conns() -> reject(r, right_conns())
    end
  end

  defp compare_right(r, right) do
    if none?(right, left_conns()), do: reject(r, right_conns()), else: r
  end

  defp compare_above(r, above) when is_repaired(above) do
    case above do
      [trace] when trace in down_conns() -> reject(r, anti_up_conns())
      [trace] when trace in anti_down_conns() -> reject(r, up_conns())
    end
  end

  defp compare_above(r, above) do
    if none?(above, down_conns()), do: reject(r, up_conns()), else: r
  end

  defp compare_below(r, below) when is_repaired(below) do
    case below do
      [trace] when trace in up_conns() -> reject(r, anti_down_conns())
      [trace] when trace in anti_up_conns() -> reject(r, down_conns())
    end
  end

  defp compare_below(r, below) do
    if none?(below, up_conns()), do: reject(r, down_conns()), else: r
  end

  defp reject(tile, conns), do: Enum.reject(tile, &(&1 in conns))
  defp any?(tile, conns), do: Enum.any?(tile, &(&1 in conns))
  defp none?(tile, conns), do: !any?(tile, conns)
end
