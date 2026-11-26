defmodule Compile do
  @moduledoc """
  Compila structs %Song{} em código Sonic Pi.
  """

  def compilar_beat(%Beat{tipo: :note, duracao: d}, sample, pitch, volume, indent) do
    "#{indent}sample :#{sample}, amp: #{volume}, rate: #{pitch}\n#{indent}sleep #{d}\n"
  end

  def compilar_beat(%Beat{tipo: :silence, duracao: d}, _sample, _pitch, _volume, indent) do
    "#{indent}sleep #{d}\n"
  end

  defp gerar_indent(nivel) do
    String.duplicate("  ", nivel)
  end

  defp abrir_fx([], _indent), do: ""
  defp abrir_fx([efeito | resto], indent) do
    "#{indent}with_fx :#{efeito} do\n" <> abrir_fx(resto, indent <> "  ")
  end

  defp fechar_fx([], _indent), do: ""
  defp fechar_fx([_efeito | resto], indent) do
    fechar_fx(resto, indent <> "  ") <> "#{indent}end\n"
  end

  def compilar_track(%Track{sample: sample, pattern: %Pattern{beats: beats}, pitch: pitch, volume: volume, fx: fx}) do
    fx_list = fx || []
    nivel_base = 1 + length(fx_list)
    indent = gerar_indent(nivel_base)

    corpo =
      beats
      |> Enum.reverse()
      |> Enum.map(&compilar_beat(&1, sample, pitch, volume, indent))
      |> Enum.join()

    abertura_fx = abrir_fx(fx_list, "  ")
    fechamento_fx = fechar_fx(fx_list, "  ")

    "live_loop :#{sample} do\n" <> abertura_fx <> corpo <> fechamento_fx <> "end\n"
  end

  def compilar_song(%Song{bpm: bpm, tracks: tracks}) do
    cabecalho = "use_bpm #{bpm}\n\n"

    corpo =
      tracks
      |> Enum.reverse()
      |> Enum.map(&compilar_track/1)
      |> Enum.join("\n")

    cabecalho <> corpo
  end

  def salvar(song, caminho \\ "output.rb") do
    codigo = compilar_song(song)
    File.write!(caminho, codigo)
    IO.puts("Salvo em #{caminho}")
    codigo
  end
end
