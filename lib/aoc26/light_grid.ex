defmodule Aoc26.LightGrid do
  defstruct connections: %{}, grid: []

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
          new_connections = for o <- others, o not in current, do: o
          current ++ new_connections
        end
      end

    Enum.reduce(secondaries, connections, fn sec, conn ->
      Map.update(conn, sec, [primary], update_fun.([primary]))
    end)
    |> Map.update(primary, secondaries, update_fun.(secondaries))
  end

  def center_node(%{grid: grid} = light_grid)
      when is_struct(light_grid, __MODULE__) and rem(length(grid), 2) == 1 do
    center_index = div(length(grid), 2)
    center_row = Enum.at(grid, center_index)
    Enum.at(center_row, center_index)
  end

  def find_coordinates(light_grid, samples, id: target)
      when is_struct(light_grid, __MODULE__) and is_list(samples) do
    %{grid: grid} = light_grid
    grid_length = length(grid)
    real_coords = real_sample_coords(samples, grid, grid_length)
    sample_offsets = offsets(samples)
    real_offsets = offsets(real_coords)

    rotation =
      Enum.zip_with([real_offsets, sample_offsets], fn [real, sample] ->
        rotation_from_offsets(real, sample)
      end)
      |> Enum.reduce(&(&1 == &2 && &1))

    {^target, target_index} = find_flat_index(grid, target)
    {a, b} = index_to_coords(grid_length, target_index)
    real_target_offsets = Enum.map(real_coords, fn {id, {x, y}} -> {id, {a - x, b - y}} end)

    Enum.zip_with([samples, real_target_offsets], fn [sample, real_offset] ->
      {id, {x, y}} = sample
      {^id, offset} = real_offset
      {a, b} = rotate_offset(offset, rotation)
      {x + a, y + b}
    end)
    |> Enum.reduce(&(&1 == &2 && &1))
  end

  defp real_sample_coords(samples, grid, grid_length) do
    Stream.map(samples, fn {id, {_x, _y}} ->
      {^id, index} = find_flat_index(grid, id)
      coords = index_to_coords(grid_length, index)
      {id, coords}
    end)
  end

  defp find_flat_index(grid, id) do
    grid
    |> Stream.flat_map(& &1)
    |> Stream.with_index()
    |> Enum.find(fn {n, _} -> n == id end)
  end

  defp offsets(coords) do
    for {z, {x, y}} <- coords,
        {c, {a, b}} <- coords,
        z != c,
        do: {{z, c}, {a - x, b - y}}
  end

  defp rotation_from_offsets(real, sample) do
    {{z, c}, {a, b}} = real
    {{^z, ^c}, {x, y}} = sample

    cond do
      x == a && y == b -> 0
      x == b && y == -a -> 90
      x == -a && y == -b -> 180
      x == -b && y == a -> 270
    end
  end

  defp rotate_offset({x, y}, 0), do: {x, y}
  defp rotate_offset({x, y}, 90), do: {y, -x}
  defp rotate_offset({x, y}, 180), do: {-x, -y}
  defp rotate_offset({x, y}, 270), do: {-y, x}

  defp index_to_coords(grid_length, index) do
    y = div(index, grid_length)
    x = rem(index, y * grid_length)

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
      connections: connections
    }

    state = Enum.reduce(1..length, state, &build_row/2)
    struct!(light_grid, grid: state.grid)
  end

  defp build_row(1, state) do
    %{length: length, connections: connections} = state
    {first_id, _} = Enum.find(connections, fn {id, _} -> corner_node?(id, connections) end)

    acc = %{forwarder: nil, next: first_id, row: []}

    row =
      Enum.reduce(1..length, acc, fn
        ^length, %{next: id, row: row} ->
          Enum.reverse([id | row])

        _x, %{forwarder: f, next: id, row: row} ->
          connected = connections[id]
          next = Enum.find(connected, &(!inner_node?(&1, connections) && &1 != f))
          %{forwarder: id, next: next, row: [id | row]}
      end)

    %{state | grid: [row]}
  end

  defp build_row(_y, state) do
    %{length: length, grid: grid, connections: connections} = state

    [last_row | rest] = grid
    second_last_row = List.first(rest, [])

    [last_head | _] = last_row

    first_id =
      Enum.find(connections[last_head], fn id ->
        id != Enum.at(last_row, 1) and id not in Enum.take(second_last_row, 2)
      end)

    acc = %{next: first_id, row: []}

    row =
      Enum.reduce(1..length, acc, fn
        ^length, %{next: id, row: row} ->
          Enum.reverse([id | row])

        x, %{next: id, row: row} ->
          connected = connections[id]

          next =
            Enum.find(connected, fn n ->
              n in connections[Enum.at(last_row, x)] and
                n not in Enum.take(last_row, x + 1) and
                n not in Enum.take(second_last_row, x + 1)
            end)

          %{next: next, row: [id | row]}
      end)

    %{state | grid: [row | grid]}
  end

  defp verify_connections(connections) do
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

  defp inner_node?(node, connections), do: length(connections[node]) == @inner_conns
  defp corner_node?(node, connections), do: length(connections[node]) == @corner_conns

  defp corner_nodes(connections), do: node_group(connections, connected: @corner_conns)
  defp face_nodes(connections), do: node_group(connections, connected: @face_conns)
  defp inner_nodes(connections), do: node_group(connections, connected: @inner_conns)

  defp node_group(connections, connected: num) do
    Enum.filter(connections, fn {_node, conn} -> length(conn) == num end)
  end

  defp square?(size), do: abs_sqrt(size) ** 2 == size

  defp square_stats(size) do
    nface = (abs_sqrt(size) - 2) * 4
    nbody = size - nface - @corners
    %{nface: nface, nbody: nbody}
  end

  defp abs_sqrt(size), do: trunc(:math.sqrt(size))
end
