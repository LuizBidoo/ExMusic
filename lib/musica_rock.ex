defmodule MusicaRock do
  use ExMusic

  song "rock_simples", bpm: 100 do
    track :bd_pure do                              # bumbo nos tempos 1 e 5
      repeat 2 do
        beat 1.0
        silence 1.0
        silence 1.0
        silence 1.0
      end
    end

    track :drum_snare_soft, volume: 0.9 do         # caixa nos tempos 3 e 7
      repeat 2 do
        silence 1.0
        silence 1.0
        beat 1.0
        silence 1.0
      end
    end

    track :drum_cymbal_closed, volume: 0.6 do      # chimbal em colcheias
      repeat 16 do
        beat 0.5
      end
    end

    track :drum_tom_mid_hard, volume: 0.8, pitch: 1.1 do  # viradinha no fim
      silence 1.0
      silence 1.0
      silence 1.0
      silence 1.0
      silence 1.0
      silence 1.0
      beat 1.0
      beat 1.0
    end

    track :ambi_choir, volume: 0.5, pitch: 0.8, fx: [:reverb] do  # pad 1x por compasso
      beat 1.0
      repeat 7 do
        silence 1.0
      end
    end
  end
end
