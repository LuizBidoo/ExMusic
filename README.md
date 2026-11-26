# ExMusic

DSL em Elixir para criar padrões de bateria e samples que compila para código
[Sonic Pi](https://sonic-pi.net) — e pode tocar ao vivo, mandando o código direto
para o Sonic Pi aberto na sua máquina via OSC/UDP.

Sem dependências externas.

## Requisitos

- Elixir ~> 1.14
- [Sonic Pi](https://sonic-pi.net) aberto, para tocar ao vivo (gerar o `.rb` funciona sem ele)
- Linux, para tocar ao vivo: o `Player` encontra a porta e o token do Sonic Pi
  lendo `/proc/<pid>/cmdline` do processo `spider-server`

## Começando

```sh
git clone <url-do-repo> ex_music
cd ex_music
mix compile
iex -S mix
```

No `iex`, com o Sonic Pi aberto:

```elixir
Player.info()                  # confere se o Sonic Pi foi detectado
Player.play(Demo.compilar())   # toca a música de exemplo
Player.stop()                  # para tudo
```

## Escrevendo uma música

Crie um módulo com `use ExMusic` e descreva a música com as macros
`song`, `track`, `repeat`, `beat` e `silence`:

```elixir
defmodule MinhaMusica do
  use ExMusic

  song "minha_musica", bpm: 120 do
    track :bd_haus do                          # bumbo em todos os tempos
      repeat 4 do
        beat 1.0
      end
    end

    track :sn_dolf, volume: 0.8, fx: [:reverb] do   # caixa nos tempos 2 e 4
      repeat 2 do
        silence 1.0
        beat 1.0
      end
    end

    track :drum_cymbal_closed, volume: 0.6, pitch: 1.2 do   # chimbal em colcheias
      repeat 8 do
        beat 0.5
      end
    end
  end
end
```

O módulo ganha uma função `compilar/0` que devolve a `%Song{}`:

```elixir
MinhaMusica.compilar() |> Player.play()
```

### Vocabulário

| Macro | O que faz |
| --- | --- |
| `song nome, bpm: n do ... end` | Define a música e o andamento |
| `track sample, opts do ... end` | Uma faixa tocando um sample do Sonic Pi |
| `beat duracao` | Toca o sample e espera `duracao` tempos |
| `silence duracao` | Espera `duracao` tempos sem tocar |
| `repeat n do ... end` | Repete o bloco `n` vezes |

Opções de `track`:

- `volume:` — amplitude do sample (padrão `1.0`)
- `pitch:` — velocidade de reprodução, que também muda a altura (padrão `1.0`)
- `fx:` — lista de efeitos do Sonic Pi, aplicados em camadas (ex.: `[:reverb, :echo]`)

O sample precisa estar na lista de `Track.instruments/0` (bumbos `bd_*`, caixas
`sn_*`, `drum_*`, `elec_*`, `bass_*`, `ambi_*`, `loop_*` etc.); caso contrário
a compilação lança um erro.

Veja exemplos prontos em `lib/demo.ex`, `lib/musica_house.ex`,
`lib/musica_rock.ex` e `lib/musica_edit.ex`.

## Usando no iex, sem recompilar

O módulo `Runtime` tem o mesmo vocabulário em forma de funções:

```elixir
import Runtime

musica =
  song("ao_vivo", 128)
  |> add_track(:bd_haus, repeat(4, [beat(1.0)]))
  |> add_track(:drum_cymbal_closed, repeat(8, [beat(0.5)]), volume: 0.6)

Player.play(musica)
```

## Editando uma música

`Edit` tem transformações puras `%Song{} -> %Song{}`. As faixas são
identificadas pelo nome do sample:

```elixir
MusicaEdit.compilar()
|> Edit.change_bpm(140)
|> Edit.subs_instrument(:sn_dolf, :drum_snare_hard)
|> Edit.change_volume(:bd_haus, 0.7)
|> Edit.add_fx(:drum_cymbal_closed, :echo)
|> Player.play()
```

Funções disponíveis: `change_bpm`, `change_nome`, `add_track`, `remove_track`,
`subs_instrument`, `change_volume`, `change_pitch`, `add_fx`, `remove_fx`,
`repeat_song` e `shift_pattern`.

## Gerando o código Sonic Pi

```elixir
Compile.compilar_song(Demo.compilar())   # devolve o código como string
Compile.salvar(Demo.compilar())          # grava em output.rb
Compile.salvar(Demo.compilar(), "x.rb")  # grava em outro arquivo

Loop.new(Demo.compilar(), 4) |> Loop.salvar()   # repete a música 4 vezes
Player.play_and_save(Demo.compilar())           # toca e grava ao mesmo tempo
```

Cada faixa vira um `live_loop` com o nome do sample, e os efeitos viram blocos
`with_fx` aninhados:

```ruby
use_bpm 120

live_loop :sn_dolf do
  with_fx :reverb do
    sleep 1.0
    sample :sn_dolf, amp: 0.8, rate: 1.0
    sleep 1.0
    # ...
  end
end
```
## Exemplos sonoros

Exemplos gerados pela ExMusic (pasta [`midia/`](midia)):

- [demo](midia/demo.wav) — exemplo do manual
- [rock_simples](midia/rock_simples.wav) — estudo de caso
- [house_exemplo](midia/house_exemplo.wav) — música de teste
- [runtime_demo](midia/runtime_demo.wav) — criação via API de runtime
- [edicao_ao_vivo](midia/edicao_ao_vivo.mp4) — edição ao vivo (vídeo)

## Limitações conhecidas

- Duas faixas com o mesmo sample geram dois `live_loop` com o mesmo nome,
  e uma sobrescreve a outra no Sonic Pi.
  normal, então padrões assimétricos saem invertidos ao compilar.
- Tocar ao vivo só funciona no Linux.
