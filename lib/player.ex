defmodule Player do
  @moduledoc """
  Comunicação ao vivo com o Sonic Pi.

  Detecta automaticamente a porta e o token do Sonic Pi
  lendo o processo ruby do spider-server.

  ## Uso

      Player.info()           # verifica conexão
      Player.play(musica)     # toca uma %Song{}
      Player.stop()           # para tudo
  """

  @localhost {127, 0, 0, 1}

  def get_server_config do
    case find_spider_pid() do
      nil ->
        {:error, "Sonic Pi não está rodando. Abra o Sonic Pi primeiro."}

      pid ->
        case read_cmdline(pid) do
          {:ok, args} -> parse_args(args)
          {:error, reason} -> {:error, reason}
        end
    end
  end

  defp find_spider_pid do
    case System.cmd("sh", ["-c", "pgrep -f spider-server"]) do
      {output, 0} ->
        output
        |> String.trim()
        |> String.split("\n")
        |> List.first()

      _ -> nil
    end
  end

  defp read_cmdline(pid) do
    path = "/proc/#{pid}/cmdline"
    case File.read(path) do
      {:ok, content} ->
        args = content
        |> String.split(<<0>>)
        |> Enum.reject(&(&1 == ""))
        {:ok, args}

      {:error, reason} ->
        {:error, "Não foi possível ler #{path}: #{inspect(reason)}"}
    end
  end

  defp parse_args(args) do
    case Enum.find_index(args, &(&1 == "-u")) do
      nil ->
        {:error, "Flag -u não encontrada nos argumentos do spider-server"}

      idx ->
        nums = args
        |> Enum.drop(idx + 1)
        |> Enum.take_while(fn s -> String.match?(s, ~r/^-?\d+$/) end)
        |> Enum.map(&String.to_integer/1)

        case nums do
          [port | _rest] when length(nums) >= 2 ->
            token = List.last(nums)
            {:ok, %{port: port, token: token}}

          _ ->
            {:error, "Formato inesperado dos argumentos do spider-server"}
        end
    end
  end

  def eval(codigo) when is_binary(codigo) do
    case get_server_config() do
      {:ok, %{port: port, token: token}} ->
        mensagem = OSC.encode("/run-code", [{:int, token}, {:string, codigo}])
        enviar(mensagem, port)

      {:error, motivo} ->
        IO.puts("Erro: #{motivo}")
        {:error, motivo}
    end
  end

  def play(%Song{} = song) do
    codigo = Compile.compilar_song(song)
    IO.puts("♪ Tocando: #{song.nome} (#{song.bpm} BPM)")
    eval(codigo)
  end

  def play(%Loop{} = loop) do
    codigo = Loop.compilar(loop)
    IO.puts("♪ Tocando loop...")
    eval(codigo)
  end

  def stop() do
    case get_server_config() do
      {:ok, %{port: port, token: token}} ->
        mensagem = OSC.encode("/stop-all-jobs", [{:int, token}])
        IO.puts("■ Parando...")
        enviar(mensagem, port)

      {:error, motivo} ->
        IO.puts("Erro: #{motivo}")
        {:error, motivo}
    end
  end

  def info do
    case get_server_config() do
      {:ok, config} ->
        IO.puts("Sonic Pi detectado:")
        IO.puts("  Porta: #{config.port}")
        IO.puts("  Token: #{config.token}")
        :ok

      {:error, motivo} ->
        IO.puts("Erro: #{motivo}")
        :error
    end
  end

  def play_and_save(%Song{} = song, caminho \\ "output.rb") do
    play(song)
    Compile.salvar(song, caminho)
  end

  defp enviar(mensagem, porta) do
    case :gen_udp.open(0) do
      {:ok, socket} ->
        resultado = :gen_udp.send(socket, @localhost, porta, mensagem)
        :gen_udp.close(socket)

        case resultado do
          :ok -> :ok
          {:error, reason} ->
            IO.puts("Erro ao enviar: #{inspect(reason)}")
            {:error, reason}
        end

      {:error, reason} ->
        IO.puts("Erro ao abrir socket UDP: #{inspect(reason)}")
        {:error, reason}
    end
  end
end
