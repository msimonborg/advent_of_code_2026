defmodule Aoc26.Forest do
  defstruct depth: 0, current_pos: [x: 0, y: 0], squares: [], trees: [], map: ""

  @type t() :: %__MODULE__{}

  # The list of rotations is expressed as a macro so it can be used in guards
  @spec rotations() :: list(atom())
  defmacro rotations do
    quote do
      [:none, :any]
    end
  end

  @spec scan(binary(), [{:rotation, :any | :none}]) :: t()
  def scan(forest_map, rotation: rotation)
      when is_binary(forest_map) and rotation in rotations() do
    %__MODULE__{}
    |> chart_map(forest_map)
    |> scan_by_line(line: 0)
    |> struct!(current_pos: [x: 0, y: 0])
    |> find_squares(rotation: rotation)
  end

  defp chart_map(forest, forest_map) do
    forest_map = String.split(forest_map, "\n")
    depth = Enum.count(forest_map)
    struct!(forest, map: forest_map, depth: depth)
  end

  defp scan_by_line(%{depth: depth} = forest, line: line_num) when line_num < depth do
    line = Enum.at(forest.map, line_num)
    forest = scan_line(forest, line)
    scan_by_line(forest, line: line_num + 1)
  end

  defp scan_by_line(%{depth: depth} = forest, line: line_num) when line_num >= depth do
    struct!(forest, trees: Enum.reverse(forest.trees))
  end

  defp scan_line(forest, ""), do: forest

  defp scan_line(forest, <<"#", line::binary>> = _line) do
    %{current_pos: current_pos, trees: trees} = forest
    trees = [current_pos | trees]

    forest
    |> struct!(trees: trees)
    |> move_position()
    |> scan_line(line)
  end

  defp scan_line(forest, <<".", line::binary>> = _line) do
    forest
    |> move_position()
    |> scan_line(line)
  end

  defp move_position(forest) do
    %{current_pos: [x: x, y: y], depth: depth} = forest

    with false <- x < depth - 1,
         true <- y < depth - 1 do
      struct!(forest, current_pos: [x: 0, y: y + 1])
    else
      true -> struct!(forest, current_pos: [x: x + 1, y: y])
      false -> forest
    end
  end

  defp find_squares(forest, rotation: rotation) do
    %{trees: trees} = forest

    tree_matrix = Enum.chunk_by(trees, & &1[:y])
    squares = find_squares(tree_matrix, _squares = [], rotation: rotation)
    struct!(forest, squares: squares)
  end

  # Stop scanning at the last line
  defp find_squares([_ | []], squares, _rotation), do: squares

  defp find_squares([line | rest] = _tree_matrix, squares, rotation: rotation) do
    squares = find_squares_by_line(line, rest, squares, rotation: rotation)
    find_squares(rest, squares, rotation: rotation)
  end

  # Stop scanning at the end of the line
  defp find_squares_by_line([] = _line, _rest, squares, _rotation), do: squares

  defp find_squares_by_line(line, rest, squares, rotation: rotation) do
    [head | tail] = line
    squares = find_squares_by_line_pos(head, tail, rest, squares, rotation: rotation)
    find_squares_by_line(tail, rest, squares, rotation: rotation)
  end

  defp find_squares_by_line_pos(head, tail, rest, squares, rotation: :any) do
    squares = find_squares_by_line_pos(head, tail, rest, squares, rotation: :none)
    find_rotated_squares_by_line_pos(_pos = head, rest, squares)
  end

  # Stop scanning for unrotated squares at the last position
  defp find_squares_by_line_pos(_head, [], _rest, squares, rotation: :none), do: squares

  defp find_squares_by_line_pos(head, [next | tail], rest, squares, rotation: :none) do
    [x: x1, y: y] = head
    [x: x2, y: ^y] = next

    length = x2 - x1

    base_line =
      Enum.find(rest, _default = [], fn line ->
        List.first(line)[:y] - y == length
      end)

    base_vertex2 = Enum.find(base_line, &(&1[:x] == x2))
    base_vertex1 = Enum.find(base_line, &(&1[:x] == x1))

    case base_vertex1 && base_vertex2 do
      nil ->
        find_squares_by_line_pos(head, tail, rest, squares, rotation: :none)

      _ ->
        square = [head, next, base_vertex1, base_vertex2]
        find_squares_by_line_pos(head, tail, rest, [square | squares], rotation: :none)
    end
  end

  defp find_rotated_squares_by_line_pos(pos, rest, squares) do
    [x: x1, y: y1] = pos

    flat_rest = Enum.flat_map(rest, & &1)

    vertex2_candidates =
      Stream.filter(flat_rest, fn [x: x2, y: y2] = _cand ->
        x2 > x1 && y2 - y1 <= x1
      end)

    Enum.reduce(vertex2_candidates, squares, fn v2, squares ->
      [x: x2, y: y2] = v2

      span1 = x2 - x1
      span2 = y2 - y1

      x3 = x2 - span2
      x4 = x3 - span1

      y3 = y2 + span1
      y4 = y3 - span2

      v3 = Enum.find(flat_rest, &(&1[:x] == x3 && &1[:y] == y3))
      v4 = Enum.find(flat_rest, &(&1[:x] == x4 && &1[:y] == y4))

      if v3 && v4, do: [[pos, v2, v3, v4] | squares], else: squares
    end)
  end
end
