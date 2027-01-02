# Game music tracks

> **Current direction — Session 2 close:** next develop **2.1–2.4** and more
> power-ups (including extra life). **From 2.2 onward**, harder enemies and
> less "cute", more "ugly" art make enemies/stages increasingly corrupted
> and harder as part of the story, after an SMB-clone-like opening. Future
> bigger monsters/stages require more pixel-art learning. [Agreed plan](../../../docs/Levels/WORLD_2_AND_STORY.md).

- **Stage Selection Theme.mp3** loops on the stage selector.
- **Main Theme.mp3** loops during regular levels.
- **Castle Theme Loop.mp3** loops during 1.4 and future castle stages.

The paths, volume (default 0.5) and enabled flag are in
[the audio config](../../../src/audio/config.lua). Keep actual extensions when
replacing tracks; MP3, WAV and Ogg Vorbis are supported. Relaunch after changes.

Starting a level chooses regular/castle music; returning with S restores selector
music. Castle stages match the red labels (`.4` or `isCastle = true`).
Reloads/respawns keep the current track playing. Tracks stream from disk and do
not overlap. Missing/unreadable files leave the game playable.

Other generated candidates and production originals are retained for comparison;
only the three configured tracks play. The original long Castle Theme.mp3 is
preserved; the shortened loop is used in game. See [the audio guide](../../../docs/Systems/AUDIO.md).
