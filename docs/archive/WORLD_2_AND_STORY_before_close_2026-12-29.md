# World 2 and the game's corruption story

> **Current direction — Session 2 close:** next develop **2.1–2.4** and more
> power-ups (including extra life). **From 2.2 onward**, harder enemies and
> less "cute", more "ugly" art make enemies/stages increasingly corrupted
> and harder as part of the story, after an SMB-clone-like opening. Future
> bigger monsters/stages require more pixel-art learning. [Agreed plan](../Levels/WORLD_2_AND_STORY.md).

User-confirmed direction at the **Session 2 close, December 27, 2026**.
This is the next development plan, not a claim that World 2 is already built.

## Accepted baseline

The user is happy with **Mask Dude, the end monster in 1.4**, and the whole
behavior of **the cherry power-up, inventory, lives and continues/retries**.
Preserve these as accepted baselines when adding the next world. Earlier user
acceptance of stages 1.1, 1.2 and castle 1.4 remains recorded; no new acceptance
of the whole 1.3 layout is inferred.

## The story changes starting at 2.2

The game starts looking like an **SMB-inspired clone**: familiar platforming,
relatively cute characters and approachable early stages. That appearance is
the beginning of the story, not the permanent identity of the entire game.

**Starting at level 2.2 and continuing onward**, harder enemy types begin to
appear, and the art becomes **less "cute" and more "ugly"**. Enemies and stages
become increasingly **corrupted and harder** as the game progresses. This visual
and mechanical change is part of the game's narrative, not just an incidental
increase in difficulty. The specified starting point is **2.2**, not 2.1.

The exact enemies, palettes, corruption effects, layouts and story details have
not been selected. Keep attacks, hazards and collision readable as the art grows
more disturbing. Do not retroactively corrupt the accepted first-world stages.

## Next session: levels 2.1–2.4 and more power-ups

1. Begin planning and developing **2.1, 2.2, 2.3 and 2.4**. Define each stage's
   role and encounters, then create TMX/Lua pairs and register the stages.
2. Decide how 2.1 leads into the change; ensure **2.2 starts the harder/corrupted
   direction**, then develop that direction through later stages.
3. Choose the first new harder enemy type(s) for 2.2 onward. Specify behavior,
   readable cues, health and required art before coding each type. A specific
   2.4 boss has not been chosen. The existing `.4` convention supports castles.
4. Start additional power-ups, including an **extra-life** item. Its sprite,
   pickup/activation rule, life cap and interaction with the shared retry budget
   remain design questions for the next session. Other power-ups are not yet chosen.
5. Reuse visual Tiled templates, the generic inventory and the existing player,
   projectile and enemy systems. Test new mechanics in focused encounters, then
   verify progression and inventory carry into/out of the new stages.

Only 1.1–1.4 are currently registered. **No 2.x level or extra-life power-up is
claimed implemented by this closeout.** Next session should begin World 2 work,
rather than return to mandatory retuning of the accepted boss/cherry/run flow.

## Pixel-art learning for larger monsters and stages

The user expects to **learn more pixel art** to create the future **bigger
monsters and stages** required by the corruption direction. This is an explicit
learning need and part of the roadmap. Pixelorama and PixelLab remain tools to
explore; installation, version and available features should be checked when used.

Practice silhouettes, palette and shading, frame timing, stable feet/pivots,
tileset consistency and readable attacks. Larger frame sizes also require a
deliberate collider, camera, Tiled alignment and stage-clearance review: resizing
art alone does not resize the current 32×32 entity physics. A larger monster
should be developed and tested intentionally, not assumed supported automatically.

Learning can support the asset needs as they arise; it is not a requirement to
stop World 2 development until a full art course is completed. See
[the art/animation plan](../Art/ANIMATION_LEARNING_PLAN.md).

## Session references

[Current handoff](../01%20Main%20Docs/SESSION%20HANDOFF.md), [Session 2 summary](../Sessions/SESSION_2026-12-27.md),
[progress](../01%20Main%20Docs/PROGRESS.md), [boss](../Enemies%20and%20hazards/MASK_DUDE.md), [cherry](../Systems/CHERRY_POWERUP.md),
[lives/retries](../Systems/LIVES_AND_RETRIES.md).
