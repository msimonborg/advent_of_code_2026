defmodule Aoc26.LightGrid do
  defstruct connections: %{}, layout: []

  @corners 4

  @corner_conns 2
  @face_conns 3
  @inner_conns 4

  def new(connections) when is_map(connections), do: %__MODULE__{connections: connections}

  @doc """
  Parses a schematic of wiring connections and returns the IDs in a two element tuple.

      iex> parse("7-8")
      {"7", ["8"]}

      iex> parse("5-7,6,2")
      {"5", ["7", "6", "2"]}

      iex> parse("54-6")
      {"54", ["6"]}
  """
  def parse(schematic) when is_binary(schematic) do
    [id | [connections | []]] = String.split(schematic, "-")
    {id, String.split(connections, ",")}
  end

  @doc """
  Updates a map of connections with new information in a schematic. The primary ID
  and all connected IDs in the map are updated as well, but only if there is new
  information. Duplicates are automatically removed.

  iex> update_connections(%{}, {"57", ["8", "8"]})
  %{"57" => ["8"], "8" => ["57"]}

  iex> update_connections( %{"57" => ["8"], "8" => ["57"]}, {"57", ["8", "7"]})
  %{"57" => ["8", "7"], "7" => ["57"], "8" => ["57"]}

  """
  def update_connections(connections, schematic)
      when is_map(connections) and is_tuple(schematic) do
    {primary, secondaries} = schematic
    secondaries = Enum.uniq(secondaries)

    update_fun =
      fn others ->
        fn current ->
          new_connections =
            for o <- others,
                o not in current,
                do: o

          current ++ new_connections
        end
      end

    secondaries
    |> Enum.reduce(connections, fn sec, conn ->
      Map.update(conn, sec, [primary], update_fun.([primary]))
    end)
    |> Map.update(primary, secondaries, update_fun.(secondaries))
  end

  def center_node(light_grid) when is_struct(light_grid, __MODULE__) do
    %{layout: layout} = light_grid
    center_index = div(length(layout), 2)
    center_row = Enum.at(layout, center_index, [])
    Enum.at(center_row, center_index)
  end

  def map_coordinates(light_grid, samples)
      when is_struct(light_grid, __MODULE__) and is_list(samples) do
    # samples = [{"1", {47, 30}}, {"2", {29, 59}}, {"3", {56, 35}}]
    %{layout: layout} = light_grid

    flat_grid =
      layout
      |> Stream.flat_map(& &1)
      |> Stream.with_index()

    grid_length = length(layout)

    _phys_coords =
      Enum.map(samples, fn {id, {_x, _y}} ->
        {^id, index} = Enum.find(flat_grid, fn {n, _} -> n == id end)
        coords = index_to_coords(grid_length, index)
        {id, coords}
      end)
  end

  defp index_to_coords(grid_length, index) do
    y = div(index, grid_length)
    x = rem(index, y ** grid_length)

    {x, y}
  end

  def build_grid!(light_grid) when is_struct(light_grid, __MODULE__) do
    case build_grid(light_grid) do
      {:ok, light_grid} -> light_grid
      {:error, :incomplete} -> raise("Cannot build a square grid with the given input")
    end
  end

  def build_grid(light_grid) do
    case verify_connections(light_grid.connections) do
      :ok -> {:ok, do_build_grid(light_grid)}
      :error -> {:error, :incomplete}
    end
  end

  defp do_build_grid(light_grid) do
    %{connections: connections} = light_grid
    length = abs_sqrt(map_size(connections))

    state = %{
      grid: [],
      length: length,
      connections: connections,
      corner_nodes: corner_nodes(connections),
      face_nodes: face_nodes(connections),
      inner_nodes: inner_nodes(connections)
    }

    state = Enum.reduce(1..length, state, &build_row/2)
    struct!(light_grid, layout: state.grid)
  end

  defp build_row(last, %{length: length} = state) when last == length do
    %{connections: connections, grid: grid} = state
    [last_row | _] = grid
    [last_head | _] = last_row

    first_id =
      Enum.find(connections[last_head], fn n ->
        n in state.corner_nodes and n not in Enum.at(grid, -1)
      end)

    acc = %{forwarder: nil, next: first_id, row: []}

    row =
      Enum.reduce(1..length, acc, fn
        ^length, %{next: id, row: row} ->
          row = [id | row]
          Enum.reverse(row)

        x, %{next: id, row: row} ->
          connected = connections[id]

          next =
            Enum.find(connected, fn n ->
              n in connections[Enum.at(last_row, x)] and n not in List.flatten(grid)
            end)

          %{next: next, row: [id | row]}
      end)

    %{state | grid: [row | grid]}
  end

  defp build_row(1, state) do
    %{length: length, connections: connections} = state
    acc = %{forwarder: nil, next: nil, row: []}

    row =
      Enum.reduce(1..length, acc, fn
        1, _acc ->
          [id | _] = state.corner_nodes
          connected = connections[id]
          [next | _] = connected
          %{forwarder: id, next: next, row: [id]}

        ^length, %{next: id, row: row} ->
          row = [id | row]
          Enum.reverse(row)

        _x, acc ->
          %{forwarder: f, next: id, row: row} = acc
          connected = connections[id]

          next =
            Enum.find(connected, fn n ->
              length(connections[n]) != @inner_conns && n != f
            end)

          row = [id | row]
          %{acc | forwarder: id, next: next, row: row}
      end)

    %{state | grid: [row]}
  end

  defp build_row(_y, state) do
    %{length: length, grid: grid, connections: connections} = state

    [last_row | _] = grid
    [last_head | _] = last_row

    first_id = Enum.find(connections[last_head], &(&1 not in List.flatten(grid)))

    acc = %{forwarder: nil, next: first_id, row: []}

    row =
      Enum.reduce(1..length, acc, fn
        1, %{next: id} ->
          connected = connections[id]
          next = Enum.find(connected, &(length(connections[&1]) == @inner_conns))
          %{forwarder: id, next: next, row: [id]}

        ^length, %{next: id, row: row} ->
          row = [id | row]
          Enum.reverse(row)

        x, acc ->
          %{forwarder: _f, next: id, row: row} = acc
          connected = connections[id]

          next =
            Enum.find(connected, fn n ->
              n in connections[Enum.at(last_row, x)] and n not in List.flatten(grid)
            end)

          row = [id | row]
          %{acc | forwarder: id, next: next, row: row}
      end)

    %{state | grid: [row | grid]}
  end

  def verify_connections(connections) do
    size = map_size(connections)

    with true <- square?(size),
         %{nface: nface, nbody: nbody} <- square_stats(size),
         @corners <- length(corner_nodes(connections)),
         ^nface <- length(face_nodes(connections)),
         ^nbody <- length(inner_nodes(connections)) do
      :ok
    else
      _ -> :error
    end
  end

  def corner_nodes(connections), do: node_group(connections, connected: @corner_conns)

  def face_nodes(connections), do: node_group(connections, connected: @face_conns)

  def inner_nodes(connections), do: node_group(connections, connected: @inner_conns)

  defp node_group(connections, connected: num) do
    connections
    |> Stream.filter(fn {_node, conn} -> length(conn) == num end)
    |> Enum.map(fn {id, _} -> id end)
  end

  def square?(size), do: abs_sqrt(size) ** 2 == size

  def square_stats(size) do
    nface = (abs_sqrt(size) - 2) * 4
    nbody = size - nface - @corners
    %{nface: nface, nbody: nbody}
  end

  defp abs_sqrt(size), do: trunc(:math.sqrt(size))
end
