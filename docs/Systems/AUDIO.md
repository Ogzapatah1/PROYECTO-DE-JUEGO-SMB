# Game music

The game uses three MP3s from `assets/sounds/music/`:

| Context | Track |
| --- | --- |
| Stage selector (startup or return with S) | `Stage Selection Theme.mp3` |
| Regular levels, including direct --level launches | `Main Theme.mp3` |
| Castle 1.4 and future castle stages | `Castle Theme Loop.mp3` (45.01 seconds) |

Starting a level stops/releases the previous track and selects regular or castle
music. Castle detection matches the red selector labels: a name ending in `.4`,
or `isCastle = true` in STAGES. Future 2.4/3.4 stages therefore use the loop too.
Returning with S switches to selector music. Only one source plays at a time.
All tracks loop; reload/repeat, respawn and completion keep the current track's
position. Continue switches music when the next stage belongs to a different
category. Quit releases the active source. The original long Castle Theme.mp3
is preserved; playback uses the separate shortened loop.

## Configuration

Edit [src/audio/config.lua](../../src/audio/config.lua):

- `tracks.stage_select`: selector track path.
- `tracks.level`: track for regular levels.
- `tracks.castle`: track for castle levels.
- `volume`: 0–1, default 0.5.
- `enabled`: set false to disable music.

Keep filenames and extensions exact. MP3, WAV and Ogg Vorbis can be used; change
the corresponding path when replacing a track. Renaming an extension does not
convert audio. Music is streamed using
[`love.audio.newSource(path, "stream")`](https://love2d.org/wiki/love.audio.newSource).

Close and relaunch after changing code/configuration. R reloads maps only. Music
is selected by game state, with no Tiled properties required.

## Implementation

- [music.lua](../../src/audio/music.lua) owns one looping source, reuses it for repeated
  requests for the same track, and releases it before switching.
- `main.lua` requests level music in `loadGame`, selector music on normal menu boot
  and completion-screen S, and stops music on quit.
- Missing/invalid files produce a console message and leave the game playable.
  A missing destination stops the previous context's track.
- Automated game tests suppress normal theme playback. Audio tests use mocks and
  zero-volume real sources to verify switching and decoding without audible music.

## Verification

Latest full run: **978/978 across 26 suites**, including **87/87 music checks**.
The music suite exercises all three real MP3s and the actual menu/level callbacks,
including direct launch, repeat, completion, return to selector and quit. It also
checks looping, source reuse/release, optional missing/invalid files and volume.

Run `lovec . --test=music,levels,stage_select` for the relevant suites.
A temporary silent WAV in `Tests Results/` is removed after its decoder check.
Listen during a normal game session to assess track volume and musical loop seams;
automated decoding checks do not establish listening quality.
