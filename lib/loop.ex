defmodule Loop do
  @moduledoc """
  Representa um loop que repete uma song N vezes.
  Conecta com o Compile para gerar código Sonic Pi com repetições.
  """

  defstruct [:song, repeticoes: 1]

  def new(song, repeticoes \\ 1) do
    %Loop{song: song, repeticoes: repeticoes}
  end

  def compilar(%Loop{song: song, repeticoes: n}) do
    song_repetida = Edit.repeat_song(song, n)
    Compile.compilar_song(song_repetida)
  end

  def salvar(%Loop{} = loop, caminho \\ "output.rb") do
    codigo = compilar(loop)
    File.write!(caminho, codigo)
    IO.puts("Salvo em #{caminho}")
    codigo
  end
end
