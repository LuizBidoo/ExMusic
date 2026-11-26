defmodule MusicaHouse do
  use ExMusic

  song "house_basico", bpm: 120 do
    track :bd_haus do                          # bumbo em todos os tempos
      repeat 4 do
        beat 1.0
      end
    end

    track :drum_snare_hard do                  # caixa nos tempos 2 e 4
      repeat 2 do
        silence 1.0
        beat 1.0
      end
    end

    track :drum_cymbal_closed, volume: 0.7 do  # chimbal em colcheias
      repeat 8 do
        beat 0.5
      end
    end

    track :bass_hard_c, volume: 0.9 do         # baixo nos tempos 1 e 3
      repeat 2 do
        beat 1.0
        silence 1.0
      end
    end
  end
end
