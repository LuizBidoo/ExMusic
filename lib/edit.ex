defmodule Edit do
  @moduledoc """
  Funções para editar uma %Song{} existente em tempo de execução.
  Todas recebem %Song{} e devolvem %Song{}.
  """

  def change_bpm(song, new_bpm) do
    %Song{song | bpm: new_bpm}
  end

  def change_nome(song, new_nome) do
    %Song{song | nome: new_nome}
  end

  def remove_track(song, sample) do
    new_tracks = Enum.reject(song.tracks, fn track -> track.sample == sample end)
    %Song{song | tracks: new_tracks}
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

  def subs_instrument(song, old_sample, new_sample) do
    if !Track.is_instrument?(new_sample) do
      raise "Sample #{inspect(new_sample)} não é um instrumento válido do Sonic Pi"
    end

    new_tracks =
      Enum.map(song.tracks, fn track ->
        if track.sample == old_sample do
          %Track{track | sample: new_sample}
        else
          track
        end
      end)

    %Song{song | tracks: new_tracks}
  end

  def change_volume(song, sample, new_volume) do
    new_tracks =
      Enum.map(song.tracks, fn track ->
        if track.sample == sample do
          %Track{track | volume: new_volume}
        else
          track
        end
      end)

    %Song{song | tracks: new_tracks}
  end

  def change_pitch(song, sample, new_pitch) do
    new_tracks =
      Enum.map(song.tracks, fn track ->
        if track.sample == sample do
          %Track{track | pitch: new_pitch}
        else
          track
        end
      end)

    %Song{song | tracks: new_tracks}
  end

  def add_fx(song, sample, new_fx) do
    new_tracks =
      Enum.map(song.tracks, fn track ->
        if track.sample == sample do
          %Track{track | fx: track.fx ++ List.wrap(new_fx)}
        else
          track
        end
      end)

    %Song{song | tracks: new_tracks}
  end

  def remove_fx(song, sample, fx_to_remove) do
    new_tracks =
      Enum.map(song.tracks, fn track ->
        if track.sample == sample do
          %Track{track | fx: track.fx -- List.wrap(fx_to_remove)}
        else
          track
        end
      end)

    %Song{song | tracks: new_tracks}
  end

  def repeat_song(song, n) do
    new_tracks =
      Enum.map(song.tracks, fn track ->
        repeated_beats = List.duplicate(track.pattern.beats, n) |> List.flatten()
        %Track{track | pattern: %Pattern{beats: repeated_beats}}
      end)

    %Song{song | tracks: new_tracks}
  end

  def shift_pattern(song, sample) do
    new_tracks =
      Enum.map(song.tracks, fn track ->
        if track.sample == sample do
          case track.pattern.beats do
            [] -> track
            [first | rest] -> %Track{track | pattern: %Pattern{beats: rest ++ [first]}}
          end
        else
          track
        end
      end)

    %Song{song | tracks: new_tracks}
  end
end
