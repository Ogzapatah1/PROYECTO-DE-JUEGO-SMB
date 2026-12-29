-- Paths are relative to the game folder. Use an actual audio export;
-- renaming a .wav extension to .mp3 does not convert the file.
return {
    enabled = true,
    tracks = {
        stage_select = "assets/sounds/music/Stage Selection Theme.mp3",
        level = "assets/sounds/music/Main Theme.mp3",
        castle = "assets/sounds/music/Castle Theme Loop.mp3",
    }, -- .wav or Ogg Vorbis .ogg also work
    volume = 0.5, -- 0 = silent, 1 = full track volume
}
