defmodule MusicaEdit do
  use ExMusic

  song "edit_demo", bpm: 110 do
    track :bd_haus do
      repeat 4 do
        beat 1.0
      end
    end

    track :sn_dolf do
      repeat 2 do
        silence 1.0
        beat 1.0
      end
    end

    track :drum_cymbal_closed, volume: 0.7 do
      repeat 8 do
        beat 0.5
      end
    end
  end
end
