defmodule Aoc26.Barcode do
  alias Aoc26.Barcode
  defstruct input: ~c"", instructions: ~c"", length: 0, nsteps: 0

  def reprint_instructions(input) when is_binary(input) do
    input
    |> String.to_charlist()
    |> then(fn input -> %Barcode{input: input, length: length(input)} end)
    |> scan()
  end

  defp scan(%{nsteps: 0} = barcode) do
    scan(struct!(barcode, nsteps: 1))
  end

  defp scan(%{nsteps: nsteps, length: length} = barcode) when nsteps == length do
    _instructions = barcode.input
  end

  defp scan(barcode) do
    %{nsteps: nsteps, input: input} = barcode

    case build_instructions(input, nsteps) do
      {:ok, instructions} -> instructions
      {:error, :add_step} -> scan(struct!(barcode, nsteps: nsteps + 1))
    end
  end

  defp build_instructions(input, nsteps) do
    instructions =
      input
      |> Stream.with_index()
      |> Enum.reduce_while([], fn
        {char, index}, inst when index < nsteps ->
          {:cont, inst ++ [char]}

        {??, _index}, inst ->
          {:cont, inst}

        {char, index}, inst ->
          inst_index = rem(index, nsteps)

          case Enum.at(inst, inst_index) do
            ?? -> {:cont, List.replace_at(inst, inst_index, char)}
            ^char -> {:cont, inst}
            _other -> {:halt, :add_step}
          end
      end)

    case instructions do
      instructions when is_list(instructions) -> {:ok, instructions}
      msg when is_atom(msg) -> {:error, msg}
    end
  end
end
