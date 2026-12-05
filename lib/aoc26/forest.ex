defmodule Aoc26.Forest do
  defstruct depth: 0, current_pos: [x: 0, y: 0], squares: [], trees: [], map: ""

  @type t() :: %__MODULE__{}

  # The list of rotations is expressed as a macro so it can be used in guards
  @spec rotations() :: list(atom())
  defmacrop rotations do
    quote do
      [:none, :any]
    end
  end

  def rotation(part: part), do: Enum.at(rotations(), 1 - part)

  @spec scan(binary(), [{:rotation, :any | :none}]) :: t()
  def scan(forest_map, rotation: rotation)
      when is_binary(forest_map) and rotation in rotations() do
    %__MODULE__{}
    |> chart_map(forest_map)
    |> scan_trees_by_line(line: 0)
    |> find_squares(rotation: rotation)
  end

  defp chart_map(forest, forest_map) do
    forest_map = String.split(forest_map, "\n")
    depth = Enum.count(forest_map)
    struct!(forest, map: forest_map, depth: depth)
  end

  defp scan_trees_by_line(%{depth: depth} = forest, line: line_num) when line_num < depth do
    line = Enum.at(forest.map, line_num)
    forest = scan_line(forest, line)
    scan_trees_by_line(forest, line: line_num + 1)
  end

  defp scan_trees_by_line(%{depth: depth} = forest, line: line_num) when line_num >= depth do
    struct!(forest, trees: Enum.reverse(forest.trees), current_pos: [x: 0, y: 0])
  end

  # Stop the recursion at the end of the line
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
      # We are at the end of the line and not on the last row
      struct!(forest, current_pos: [x: 0, y: y + 1])
    else
      # We are not at the end of the line yet
      true -> struct!(forest, current_pos: [x: x + 1, y: y])
      # We are at the end of the line on the last row, do nothing
      false -> forest
    end
  end

  # find_squares/2 starts the recursion by calling find_squares/3, which takes a 2-dimensional
  # matrix of tree positions still to be scanned and a list of the squares already found.
  defp find_squares(forest, rotation: rotation) when rotation in rotations() do
    %{trees: trees} = forest

    tree_matrix = Enum.chunk_by(trees, & &1[:y])
    squares = find_squares(tree_matrix, _squares = [], rotation: rotation)
    struct!(forest, squares: squares)
  end

  # This is the last line of trees so no more squares can be found, stop the recursion
  defp find_squares([_ | []] = _tree_matrix, squares, _rotation), do: squares

  defp find_squares([line | rest] = _tree_matrix, squares, rotation: rotation) do
    squares = find_squares_by_line(line, rest, squares, rotation: rotation)
    find_squares(rest, squares, rotation: rotation)
  end

  # End of the line, stop the recursion
  defp find_squares_by_line([] = _line, _rest, squares, _rotation), do: squares

  defp find_squares_by_line(line, rest, squares, rotation: rotation) do
    [tree | line] = line
    squares = find_squares_by_tree(tree, line, rest, squares, rotation: rotation)
    find_squares_by_line(line, rest, squares, rotation: rotation)
  end

  defp find_squares_by_tree(tree, line, rest, squares, rotation: :any) do
    squares = find_squares_by_tree(tree, line, rest, squares, rotation: :none)
    find_rotated_squares_by_tree(tree, rest, squares)
  end

  # Last tree, stop the recursion
  defp find_squares_by_tree(_tree, [] = _line, _rest, squares, rotation: :none), do: squares

  defp find_squares_by_tree(tree, [next | line] = _line, rest, squares, rotation: :none) do
    [x: x1, y: y] = tree
    [x: x2, y: ^y] = next

    face_length = x2 - x1

    base_row =
      Enum.find(rest, _default = [], fn row ->
        List.first(row)[:y] - y == face_length
      end)

    base_tree1 = Enum.find(base_row, &(&1[:x] == x1))
    base_tree2 = Enum.find(base_row, &(&1[:x] == x2))

    case base_tree1 && base_tree2 do
      nil ->
        find_squares_by_tree(tree, line, rest, squares, rotation: :none)

      _ ->
        square = [tree, next, base_tree1, base_tree2]
        find_squares_by_tree(tree, line, rest, [square | squares], rotation: :none)
    end
  end

  defp find_rotated_squares_by_tree(tree, rest, squares) do
    [x: x1, y: y1] = tree

    tree2_candidates =
      rest
      |> Stream.flat_map(& &1)
      |> Stream.filter(fn [x: x2, y: y2] = _cand ->
        x2 > x1 && y2 - y1 <= x1
      end)

    Enum.reduce(tree2_candidates, squares, fn tree2, squares ->
      [x: x2, y: y2] = tree2

      span1 = x2 - x1
      span2 = y2 - y1

      x3 = x2 - span2
      y3 = y2 + span1

      x4 = x3 - span1
      y4 = y3 - span2

      row3 =
        Enum.find(rest, _default = [], fn row ->
          List.first(row)[:y] == y3
        end)

      row4 =
        Enum.find(rest, _default = [], fn row ->
          List.first(row)[:y] == y4
        end)

      tree3 = Enum.find(row3, &(&1[:x] == x3 && &1[:y] == y3))
      tree4 = Enum.find(row4, &(&1[:x] == x4 && &1[:y] == y4))

      if tree3 && tree4, do: [[tree, tree2, tree3, tree4] | squares], else: squares
    end)
  end
end
