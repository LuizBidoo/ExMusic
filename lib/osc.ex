defmodule OSC do
  @moduledoc """
  Implementação do protocolo OSC (Open Sound Control) para
  comunicação com o Sonic Pi via UDP.
  """

  def encode(path, args) do
    encoded_path = encode_string(path)
    type_tag = "," <> Enum.map_join(args, "", fn {type, _} -> type_char(type) end)
    encoded_type_tag = encode_string(type_tag)
    encoded_args = Enum.map(args, fn {type, value} -> encode_arg(type, value) end) |> IO.iodata_to_binary()

    encoded_path <> encoded_type_tag <> encoded_args
  end

  defp encode_string(str) do
    bin = str <> <<0>>
    pad_size = rem(4 - rem(byte_size(bin), 4), 4)
    bin <> <<0::size(pad_size * 8)>>
  end

  defp type_char(:string), do: "s"
  defp type_char(:int), do: "i"
  defp type_char(:float), do: "f"

  defp encode_arg(:string, value), do: encode_string(value)
  defp encode_arg(:int, value), do: <<value::big-signed-integer-size(32)>>
  defp encode_arg(:float, value), do: <<value::big-float-size(32)>>
end
