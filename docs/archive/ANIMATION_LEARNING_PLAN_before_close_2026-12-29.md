# Pixel-art and animation learning for the corruption direction

> **Current direction — Session 2 close:** next develop **2.1–2.4** and more
> power-ups (including extra life). **From 2.2 onward**, harder enemies and
> less "cute", more "ugly" art make enemies/stages increasingly corrupted
> and harder as part of the story, after an SMB-clone-like opening. Future
> bigger monsters/stages require more pixel-art learning. [Agreed plan](../Levels/WORLD_2_AND_STORY.md).

At Session 2 close, the user accepted Mask Dude at the end of 1.4 and the whole
cherry/inventory/lives/continues behavior. **Next session starts levels 2.1–2.4
and more power-ups, including extra life.** Art learning supports that work;
it is not a requirement to postpone level development.

## Why more pixel art will be needed

The game's opening resembles an SMB clone. **From 2.2 onward**, harder enemies
appear and the art becomes less "cute" and more "ugly". Enemies/stages become
more corrupted and harder as part of the story. The user expects eventually to
learn more pixel art for the **bigger monsters and stages** this direction needs.
See [the narrative/World 2 plan](../Levels/WORLD_2_AND_STORY.md).

## Practical learning path when an asset needs it

1. Inspect a copy of an existing 32×32 strip: frame count, palette, stable feet,
   timing and silhouette. Preserve original game assets.
2. Practice frame/layer editing and one small idle/walk or attack cue in
   **Pixelorama**. Check the user's current setup instead of assuming installation.
3. Explore **PixelLab** assistance where useful; verify available features and
   manually inspect pose consistency, palette, transparent edges and alignment.
4. Develop corruption deliberately: readable silhouettes, purposeful uglier
   shapes, stronger poses and coherent environments. Exact style details remain
   to be chosen; "ugly" should not make collision or attacks unreadable.
5. Learn tileset edges, repeating surfaces and larger environmental forms for
   stages. Save editable source files and export game-ready transparent strips.
6. For a larger monster, agree on frame size, visible silhouette, terrain and
   damage boxes, pivot, camera visibility and clearance; then test in a focused
   encounter before integrating into a stage.

## Current asset/code contract

Current player/enemy frames and terrain are 32×32; one horizontal PNG per state.
Four frames make 128×32, six make 192×32. The animation loader supports explicit
frame sizes, but existing player/enemy physics and visual-template validation
still expect 32×32 for those types. Larger monsters need deliberate code and
placement changes; a bigger image alone does not enlarge the collider.

Dude/Owlet already support one-hit rock defeat and death strips. Mask Dude has
5HP and idle/run/jump/fall/hit/final reaction states using supplied assets. A new
strip does not implement a new attack: state transitions/behavior must use it.
Keep currently accepted gameplay as the regression baseline.

## Useful future milestone

A deliberately designed larger corrupted enemy or a coherent corrupted-stage
tileset that the user understands how to edit/export, with readable animation
and tested collision/placement. No specific such asset or enemy is selected or
claimed created yet. Tool installations/versions remain to be checked when used.

[Resume the next session](../01%20Main%20Docs/SESSION%20HANDOFF.md), [World 2/story](../Levels/WORLD_2_AND_STORY.md),
[enemy guide](../Enemies%20and%20hazards/ENEMIES.md), [Tiled guide](../Levels/TILED_GUIDE.md).
