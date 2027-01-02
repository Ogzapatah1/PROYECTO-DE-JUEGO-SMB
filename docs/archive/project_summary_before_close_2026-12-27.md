# Platformer project — vision and current summary

Updated at session close: **December 23, 2026**. The maintained project entry point is [README](../../README.md); the next-session handoff is [SESSION](../01%20Main%20Docs/SESSION%20HANDOFF.md).

## Purpose

Build a Super Mario Bros-inspired platformer as a learning project and a playable game. Understand how input, sprite animation, movement, collision, cameras, entity behavior and level data fit together through focused Lua modules.

The project uses LÖVE2D because its code-first loop exposes those systems directly. Lua is the implementation language; bump handles rectangle collision, anim8 handles sprite animation, and STI loads Tiled exports. A custom camera and display module handle the view.

The original notes considered heavier editor-driven engines and a fighting game, but the implemented direction remains this platformer. The detailed original rationale is preserved in [the archived vision](project_summary_before_close_2026-12-22.md).

## Current implementation

- Four registered stages: 1.1 (80×11), user-expanded 1.2 (160×11), user-edited 1.3 (150×11), and accepted castle 1.4 (128×11).
- Startup four-column/three-row selector: 1.1–1.4 occupy row one, castle `.4` names are red, and eight unused boxes remain black. Arrows navigate; Z/X/C starts a stage.
- Castle 1.4 combines both enemies and every previous obstacle type with grey brickwork, lava gaps, small ledges and a final staircase; its map uses `theme = castle`.
- Pink Monster moves/runs/jumps with 32×32 animation frames and a logical 32×32 player box.
- Dude avoids gaps; Owlet uses the same shared physics but ignores gaps and activates at its first camera encounter.
- Spikes use a prepared transparent PNG with a forgiving 20×12 damage box.
- Fire bars and 64×16 moving wooden decks are drawn entirely by Lua.
- Procedural 64×64 proximity-triggered crushers warn/drop/return; 64×16 crumbling decks crack, disappear and reform. Both have shared Tiled templates and instance settings.
- Stage Selection Theme.mp3 loops on the selector; Main Theme.mp3 plays in regular levels; Castle Theme Loop.mp3 plays in current/future castle stages. All three tracks are configured. `src/audio/config.lua` controls paths/volume; switching stops the previous track, while reload/respawn preserves Main Theme playback.
- Tiled instances control fire-bar settings and moving-platform speed/distance. The shared project and templates let every stage reuse these behaviors.
- Three lives, 2-second respawn, 3-second game over, 3-second quit delay, Continue/Repeat/Quit and per-stage reload.
- Tab pauses/resumes gameplay with centered white PAUSED text; position/lives are preserved and music continues.
- Internal rendering stays 512×288, enlarged to a crisp 1024×576 window.
- Last recorded full automated validation: **978/978 in 26 suites**, before later user map edits. No fresh game test run was made for this documentation closeout.

The user is happy with **1.1, 1.2 and castle 1.4**. The user edited 1.3/1.4 during the session; preserve those layouts. Crusher rail/anchor and platform-entry fixes are implemented. The next priority is animation learning, then more complex enemies.

## Art workflow

Existing Pink/Dude/Owlet strips provide animated characters. This session used AI concept previews to explore spikes, fire bars and platforms; the selected spike became a prepared tile, while the other two obstacles were implemented procedurally. General image previews are not automatically native-sized sprites.

At close, the user specifically chose to learn more about animation in
**Pixelorama and PixelLab** before creating more complex enemies. See
[the learning plan](../Art/ANIMATION_LEARNING_PLAN.md). Tool setup/versions and
specific features have not yet been verified; no new animation is claimed.

The shared Tiled project exposes implemented assets. Additional raw images still need suitable tilesets or game behavior before becoming gameplay objects.

## Still planned

First: practice a small animation, export a compatible strip, then choose one
more complex enemy and its required states/behavior. The exact new enemy remains
undecided. Level 1.3 tuning, sound effects, collectibles/score, HUD and SceneManager
remain background backlog items. Castle 1.4 is accepted. Refer to
[PROGRESS](../01%20Main%20Docs/PROGRESS.md) rather than older milestone counts.

Git is present, but this session's implementation and documentation changes remain local/uncommitted. No repository synchronization is asserted.
