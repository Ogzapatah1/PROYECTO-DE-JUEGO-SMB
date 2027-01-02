# Next session: animation skills for more complex enemies

## User's chosen direction

At the December 23, 2026 close, the user confirmed being **happy with castle
level 1.4**. The next priority is **more complex enemies**, beginning with learning
more about animation using **Pixelorama and PixelLab**.

Use a practical learning session with a small asset exercise before committing
to a new enemy's art and behavior. The next enemy type and exact mechanics have
not been chosen. Installation, versions, accounts and available features of these
tools have not been verified as part of this closeout.

## Suggested learning sequence

1. **Inspect an existing animation.** Start with
   [Dude_Monster_Walk_6.png](../../assets/sprites/enemies/3%20Dude_Monster/Dude_Monster_Walk_6.png).
   Identify its six frames, transparent background, foot alignment and silhouette.
   Keep the original intact and work on a copy.
2. **Practice in Pixelorama.** Learn the frame/layer workflow, playback timing,
   keeping the character aligned, and making a short cycle loop smoothly. Begin
   with a small idle or walk exercise rather than a full enemy animation set.
3. **Explore PixelLab.** Confirm the intended tool/version and available workflow,
   then try its assistance on a small enemy concept or animation exercise. Review
   consistency between frames, readable poses, palette and match with Pink Monster.
   Treat outputs as candidates for inspection and cleanup, not automatically
   game-ready assets.
4. **Export a usable strip.** Save an editable source project and a transparent
   horizontal PNG strip. Check dimensions, ordering and timing before integration.
5. **Choose one more complex enemy.** Define its behavior and readable cues, then
   decide which states need animation. Possible states to discuss include idle,
   movement, warning/wind-up, action and recovery; they are not implemented yet.
6. **Integrate and test.** Add the chosen enemy's animation definitions/behavior,
   a reusable Tiled template and a focused test encounter once its design is agreed.

## Current game asset contract

- Existing character/enemy animation frames default to **32×32** pixels.
- One PNG per animation state, with frames in **one horizontal row**.
- For four 32×32 frames, the strip is **128×32**; six frames are **192×32**.
- Keep frame sizes consistent, with a transparent background and stable foot
  position. Empty pixels are part of the frame; do not crop each pose differently.
- [src/animation.lua](../../src/animation.lua) reads the path, frame count and duration
  per frame. It supports explicit frame-size overrides, but existing enemy physics
  in [src/entities/enemy.lua](../../src/entities/enemy.lua) still uses a 32×32 box.
  A larger enemy needs a deliberate collision/placement review as well as artwork.
- Current enemy definitions wire idle/walk/run/death. Exporting an attack strip alone
  does not add an attack: behavior and state transitions must use it in code.
- Living enemy contact remains harmful overlap. Session 2 added one-hit defeat
  through cherry-powered rocks using the existing death strips; see
  [CHERRY_POWERUP.md](../Systems/CHERRY_POWERUP.md).

## First useful milestone

A short animation the user understands how to edit and export, with consistent
poses and a clean loop, plus a clear concept for one new enemy. Preserve 1.1,
1.2 and the accepted 1.4 as baselines while planning a focused test encounter.

This is a learning plan, not evidence that either tool has been installed, that
an animation has been created, or that a new enemy is already implemented.
Resume from [SESSION.md](../01%20Main%20Docs/SESSION%20HANDOFF.md); existing placement rules are in
[TILED_GUIDE.md](../Levels/TILED_GUIDE.md) and [ENEMIES.md](../Enemies%20and%20hazards/ENEMIES.md).
