defmodule Demo do
  use ExMusic

  song "demo_beat", bpm: 120 do

    track :bd_haus do
      repeat 4 do
        beat 1.0
      end
    end

    track :sn_dolf, volume: 0.8, fx: [:reverb] do
      repeat 4 do
        silence 1.0
        beat 1.0
      end
    end

    track :drum_cymbal_closed, volume: 0.6, pitch: 1.2, fx: [:echo] do
      repeat 8 do
        beat 0.5
      end
    end

  end
end
