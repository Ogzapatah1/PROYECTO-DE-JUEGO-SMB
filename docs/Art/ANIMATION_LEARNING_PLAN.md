# Pixel art and animation — Session 3 handoff

**2.1 is finished.** PixelLab successfully supplied the first mutated Dude's
walk/run animations with manageable effort; user confirmed they work in-game.
Next art: **mutated Owlet for 2.2** and **second-mutation Dude boss for 2.4**.
Normal 2.3 is deliberate. [Story plan](../Levels/WORLD_2_AND_STORY.md).

## Workflow demonstrated

1. Study the original enemy and design recognizable corruption variants.
2. User chose Parasite Dude; prepare exact 48×48 transparent references.
3. PixelLab produced six east-facing frames each for walking/running. PNG+JSON
   explained the shared sheet: rotations row, walking row, running row.
4. Export was **64px cells**, despite a previously discussed 56px canvas.
   Inspect actual metadata/dimensions rather than assume the UI/reference size.
5. Preserve originals in art/imports/parasitic_dude_pixellab/; crop transparent
   padding losslessly to aligned 48px frames and split strips for runtime.
6. Test silhouette/size, feet, walk/run timing, mirroring, contact and death in
   a real encounter. User accepted the result and edited the finished 2.1 map.

Use this path for the next mutations. Prefer free-tier options; check available
credits/features before generation. No subscription/upgrade is authorized.
Pixelorama remains optional for manual edits; its installation/version has not
been verified in this session.

## Next asset decisions

Mutated Owlet behavior is chosen: **walk → warning → committed charge → recovery**.
Prototype it with reused locomotion and readable held poses before spending
effort/credits on a full sprite set. No new art is claimed created. Choose what
remains recognizable, corruption features, visible/frame size, HP, wall/cliff
rules and final animation needs. [Behavior plan](../Enemies%20and%20hazards/MUTATED_OWLET_PLAN.md).
For the second-mutation Dude boss, choose a more
severe mutation, boss silhouette/arena and mechanics before listing animations.
Do not automatically reuse the first mutation's five hits or grounded behavior.

Keep a coherent corruption palette and readable cues. Preserve original assets.
Inspect pose consistency, transparency, palette, feet, bounds and timing in each
new export. Larger art needs deliberate collider, damage box, draw origin, Tiled
template, camera visibility and level-clearance review.

## Current contracts

- Existing player/Dude/Owlet/Mask Dude use 32×32 frames.
- Parasite Dude uses 48×48 frames; visible art about 35×40–42, terrain body 40×48,
  inset contact 28×40. Cropped frames align their lowest opaque pixel to row 46.
- Loader supports explicit frame sizes; one horizontal PNG per state.
- First mutation has walk/run and static idle; hit/death hold idle with tint/fade.
  No custom attack/hit/death animation was generated.
- New animation art does not itself create new behavior or attacks.

Later learn corrupted tilesets/larger environmental forms when needed; no such
tileset is claimed implemented. Art learning supports game development without
requiring a complete course first.

[Current handoff](../01%20Main%20Docs/SESSION%20HANDOFF.md), [Parasite Dude](../Enemies%20and%20hazards/PARASITE_DUDE.md),
[Session 3](../Sessions/SESSION_2026-12-29.md).
