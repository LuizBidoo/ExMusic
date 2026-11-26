defmodule Runtime do
  @moduledoc """
  API runtime para criar músicas sem macros.
  Permite experimentação rápida no iex sem recompilação.
  """

  def beat(duracao) do
    %Beat{tipo: :note, duracao: duracao}
  end

  def silence(duracao) do
    %Beat{tipo: :silence, duracao: duracao}
  end

  def repeat(n, beats) do
    List.duplicate(beats, n) |> List.flatten()
  end

  def song(nome, bpm) do
    %Song{nome: nome, bpm: bpm, tracks: []}
  end

  def add_track(song, sample, beats, opts \\ []) do
    if !Track.is_instrument?(sample) do
      raise "Sample #{inspect(sample)} não é um instrumento válido do Sonic Pi"
    end

    volume = Keyword.get(opts, :volume, 1.0)
    pitch = Keyword.get(opts, :pitch, 1.0)
    fx = Keyword.get(opts, :fx, [])

    track = %Track{
      sample: sample,
      pattern: %Pattern{beats: beats},
      volume: volume,
      pitch: pitch,
      fx: fx
    }

    %Song{song | tracks: song.tracks ++ [track]}
  end
end
