defmodule Aoc26.Shovel do
  defstruct instructions: %{}

  def new(instructions) when is_map(instructions), do: %__MODULE__{instructions: instructions}

  def location(shovel) when is_struct(shovel, __MODULE__), do: location(shovel, "SHOVEL")

  def location(shovel, id) when is_struct(shovel, __MODULE__) do
    %{instructions: instructions} = shovel

    case instructions[id] do
      location when is_tuple(location) -> location
      location when is_function(location) -> location.(instructions)
    end
  end

  def read_instructions(instructions) do
    instructions
    |> String.split("\n")
    |> Enum.reduce(%{}, fn instruction, acc ->
      {id, location} = parse(instruction)
      Map.put(acc, id, location)
    end)
    |> then(fn instructions -> new(instructions) end)
  end

  def parse(instruction) when is_binary(instruction) do
    [id, rest] = String.split(instruction, " is ")

    case rest do
      <<"at ", rest::binary>> ->
        location = rest |> String.split(",") |> Enum.map(&String.to_integer/1)
        is_at(id, location)

      <<"between ", rest::binary>> ->
        is_between(id, String.split(rest, " and "))

      from ->
        [distance, other_id] = String.split(from, " from ")
        # +17,-161
        distance = String.split(distance, ",")

        distance =
          Enum.map(distance, fn
            <<"+", num::binary>> -> String.to_integer(num)
            <<"-", num::binary>> -> -String.to_integer(num)
          end)

        is_from(id, other_id, distance)
    end
  end

  def is_at(id, [x, y]), do: {id, {x, y}}

  def is_between(id, [a, b]) do
    fun = fn inst ->
      {x1, y1} =
        case inst[a] do
          a when is_tuple(a) -> a
          a when is_function(a) -> a.(inst)
        end

      {x2, y2} =
        case inst[b] do
          b when is_tuple(b) -> b
          b when is_function(b) -> b.(inst)
        end

      x = trunc(x1 - (x1 - x2) / 2)
      y = trunc(y1 - (y1 - y2) / 2)
      {x, y}
    end

    {id, fun}
  end

  def is_from(id, other_id, [a, b] = _distance) do
    fun = fn inst ->
      {x, y} =
        case inst[other_id] do
          o when is_tuple(o) -> o
          o when is_function(o) -> o.(inst)
        end

      {x + a, y + b}
    end

    {id, fun}
  end
end
