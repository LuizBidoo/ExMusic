defmodule ExMusic do
  @moduledoc """
  DSL musical em Elixir que compila para Sonic Pi.
  use ExMusic para acessar a lista de macros no módulo.
  """

  defmacro __using__(_) do
    quote do
      import ExMusic
      Module.register_attribute(__MODULE__, :tracks, accumulate: true)
      Module.register_attribute(__MODULE__, :nome, accumulate: false)
      Module.register_attribute(__MODULE__, :bpm, accumulate: false)
      @before_compile ExMusic
    end
  end

  defmacro __before_compile__(env) do
    tracks = Module.get_attribute(env.module, :tracks)
    nome = Module.get_attribute(env.module, :nome)
    bpm = Module.get_attribute(env.module, :bpm)

    quote do
      def compilar do
        %Song{
          nome: unquote(nome),
          bpm: unquote(bpm),
          tracks: unquote(Macro.escape(tracks))
        }
      end
    end
  end

  defmacro beat(duracao) do
    quote do
      @beats %Beat{tipo: :note, duracao: unquote(duracao)}
    end
  end

  defmacro silence(duracao) do
    quote do
      @beats %Beat{tipo: :silence, duracao: unquote(duracao)}
    end
  end

  defmacro track(sample, do: bloco) do
    quote do
      if !Track.is_instrument?(unquote(sample)) do
        raise "Sample #{inspect(unquote(sample))} não é um instrumento válido do Sonic Pi"
      end

      Module.delete_attribute(__MODULE__, :beats)
      Module.register_attribute(__MODULE__, :beats, accumulate: true)
      unquote(bloco)

      @tracks %Track{
        sample: unquote(sample),
        pattern: %Pattern{beats: @beats},
        pitch: 1.0,
        volume: 1.0,
        fx: []
      }
    end
  end

  defmacro track(sample, opts, do: bloco) do
    volume = Keyword.get(opts, :volume, 1.0)
    pitch = Keyword.get(opts, :pitch, 1.0)
    fx = Keyword.get(opts, :fx, [])

    quote do
      if !Track.is_instrument?(unquote(sample)) do
        raise "Sample #{inspect(unquote(sample))} não é um instrumento válido do Sonic Pi"
      end

      Module.delete_attribute(__MODULE__, :beats)
      Module.register_attribute(__MODULE__, :beats, accumulate: true)
      unquote(bloco)

      @tracks %Track{
        sample: unquote(sample),
        pattern: %Pattern{beats: @beats},
        pitch: unquote(pitch),
        volume: unquote(volume),
        fx: unquote(fx)
      }
    end
  end

  defmacro song(nome, [bpm: bpm], do: bloco) do
    quote do
      Module.register_attribute(__MODULE__, :tracks, accumulate: true)
      @nome unquote(nome)
      @bpm unquote(bpm)
      unquote(bloco)
    end
  end

  defmacro repeat(n, do: bloco) do
    quote do
      for _ <- 1..unquote(n), do: unquote(bloco)
    end
  end
end
