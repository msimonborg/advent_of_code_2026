defmodule Aoc26.Shovel do
  defstruct ids: MapSet.new(), instructions: %{}, map: %{}, refs: [], aliases: %{}

  @noresult :no_result

  defmacrop is_location(location) do
    quote do
      is_tuple(unquote(location))
    end
  end

  def new(instructions \\ %{}) when is_map(instructions),
    do: %__MODULE__{instructions: instructions}

  def read_instructions(instructions) do
    instructions
    |> String.split("\n")
    |> Enum.reduce(new(), fn instruction, shovel ->
      %{instructions: inst, map: map} = shovel

      case parse(instruction) do
        rules when is_list(rules) ->
          {rule_ids, inst} =
            Enum.map_reduce(rules, inst, fn {id, fun, ref}, acc ->
              rule = {fun, ref}
              {id, Map.update(acc, id, [rule], &[rule | &1])}
            end)

          ids = MapSet.union(shovel.ids, MapSet.new(rule_ids))
          %{shovel | ids: ids, instructions: inst}

        {id, location} when is_binary(id) and is_location(location) ->
          %{shovel | ids: MapSet.put(shovel.ids, id), map: Map.put(map, id, location)}
      end
    end)
    |> find_aliases()
    |> map_aliases()
  end

  def map_aliases(shovel) do
    %{map: map} = shovel

    alias_map =
      Enum.reduce(map, %{}, fn {id, location}, acc ->
        case shovel.aliases[id] do
          nil -> acc
          aliases = %MapSet{} -> Enum.reduce(aliases, acc, &Map.put(&2, &1, location))
        end
      end)

    %{shovel | map: Map.merge(alias_map, map)}
  end

  def find_aliases(shovel) do
    aliases =
      for {id1, inst1} <- shovel.instructions,
          {id2, inst2} <- shovel.instructions,
          {fun1, ref1} <- inst1,
          {fun2, ref2} <- inst2,
          fun1 == fun2,
          id1 != id2,
          ref1 != ref2,
          reduce: %{} do
        acc ->
          acc
          |> add_alias(id1, id2)
          |> add_alias(id2, id1)
      end

    %{shovel | aliases: deep_find_aliases(aliases)}
  end

  defp add_alias(aliases, id1, id2) do
    Map.update(aliases, id1, MapSet.new([id2]), &MapSet.put(&1, id2))
  end

  defp deep_find_aliases(aliases) do
    Enum.reduce(aliases, aliases, fn {id, others}, aliases ->
      negation_set = MapSet.new([id])
      cached = negation_set
      deep_aliases = deep_find_aliases(aliases, cached, Enum.to_list(others))
      Map.put(aliases, id, MapSet.difference(deep_aliases, negation_set))
    end)
  end

  defp deep_find_aliases(_aliases, cached = %MapSet{}, []), do: cached

  defp deep_find_aliases(aliases, cached = %MapSet{}, others) do
    [head | tail] = others
    cached = MapSet.put(cached, head)
    next_branch = MapSet.difference(aliases[head], cached)
    cached = deep_find_aliases(aliases, cached, Enum.to_list(next_branch))
    deep_find_aliases(aliases, cached, tail)
  end

  def map_all_locations(shovel) do
    Enum.reduce(shovel.ids, shovel, fn id, shovel ->
      case location(shovel, id) do
        {:ok, _, shovel} -> %{shovel | refs: []}
        {:no_result, shovel} -> %{shovel | refs: []}
      end
    end)
  end

  def location(shovel) when is_struct(shovel, __MODULE__), do: location(shovel, "SHOVEL")

  def location(shovel, id) when is_struct(shovel, __MODULE__) do
    with nil <- shovel.map[id],
         nil <- search_aliases(shovel, id) do
      deep_search_instructions(shovel, id)
    else
      location when is_location(location) -> {:ok, location, shovel}
    end
  end

  defp search_aliases(shovel, id) when is_binary(id) do
    case shovel.aliases[id] do
      nil -> nil
      aliases = %MapSet{} -> search_aliases(shovel, Enum.to_list(aliases))
    end
  end

  defp search_aliases(_shovel, []), do: nil

  defp search_aliases(shovel, aliases) when is_list(aliases) do
    [head | tail] = aliases

    case shovel.map[head] do
      nil -> search_aliases(shovel, tail)
      location when is_location(location) -> location
    end
  end

  defp deep_search_instructions(shovel, id) do
    aliases = Map.get(shovel.aliases, id, [])
    ids = [id | Enum.to_list(aliases)]

    ids
    |> Stream.flat_map(&shovel.instructions[&1])
    |> Stream.filter(fn {_, ref} -> ref not in shovel.refs end)
    |> Enum.reduce_while({@noresult, shovel}, fn {fun, ref}, {_, shovel} ->
      shovel = %{shovel | refs: [ref | shovel.refs]}
      {name, args} = fun
      args = [shovel | args]

      case apply(__MODULE__, name, args) do
        {:ok, res, shovel} ->
          shovel = %{shovel | refs: [], map: Map.put(shovel.map, id, res)}
          {:halt, {:ok, res, shovel}}

        # {:ok, _, _} = result -> {:halt, result}
        {@noresult, _} = no_result ->
          {:cont, no_result}
      end
    end)
  end

  defp parse(instruction) when is_binary(instruction) do
    [id, rest] = String.split(instruction, " is ")
    parse(id, rest)
  end

  defp parse(id, <<"between ", rest::binary>>), do: is_between(id, String.split(rest, " and "))

  defp parse(id, <<"at ", rest::binary>>) do
    location = rest |> String.split(",") |> Enum.map(&String.to_integer/1)
    is_at(id, location)
  end

  defp parse(id, from) do
    [offset, other_id] = String.split(from, " from ")
    # +17,-161
    offset = String.split(offset, ",")

    offset =
      Enum.map(offset, fn
        <<"+", num::binary>> -> String.to_integer(num)
        <<"-", num::binary>> -> -String.to_integer(num)
      end)

    is_from(id, other_id, offset)
  end

  defp is_at(id, [x, y]), do: {id, {x, y}}

  defp is_between(id, [a, b]) do
    fun = {:between, [{a, b}]}
    afun = {:around, [id, {:with, b}]}
    bfun = {:around, [id, {:with, a}]}

    [{id, fun, make_ref()}, {a, afun, make_ref()}, {b, bfun, make_ref()}]
  end

  def between(shovel, {a, b}) do
    with {:ok, {ax, ay}, shovel} <- location(shovel, a),
         {:ok, {bx, by}, shovel} <- location(shovel, b) do
      x = trunc((ax + bx) / 2)
      y = trunc((ay + by) / 2)
      {:ok, {x, y}, shovel}
    else
      {@noresult, shovel} -> {@noresult, shovel}
    end
  end

  def around(shovel, a, {:with, b}) do
    with {:ok, {ax, ay}, shovel} <- location(shovel, a),
         {:ok, {bx, by}, shovel} <- location(shovel, b) do
      x = ax * 2 - bx
      y = ay * 2 - by
      {:ok, {x, y}, shovel}
    else
      {@noresult, shovel} -> {@noresult, shovel}
    end
  end

  defp is_from(id, other_id, [a, b] = _offset) do
    fun = {:from, [other_id, {a, b}]}
    other_fun = {:from, [id, {-a, -b}]}
    [{id, fun, make_ref()}, {other_id, other_fun, make_ref()}]
  end

  def from(shovel, other_id, {ox, oy}) do
    case location(shovel, other_id) do
      {:ok, {x, y}, shovel} ->
        {:ok, {x + ox, y + oy}, shovel}

      {@noresult, shovel} ->
        {@noresult, shovel}
    end
  end

  # defp others(shovel, id, als) do
  #   Enum.to_list(shovel.aliases[als]) |> Enum.reject(&(&1 == id))
  # end

  # defp report(id, a, b, opts) do
  #   IO.puts("ID: #{id}, A: #{a}, B: #{b}")
  #   IO.inspect(opts)
  # end
end
