# Falling crushers and crumbling platforms

Both obstacles are drawn and animated in Lua. They need no sprite PNGs and can
be used in any stage through the shared Tiled project. The user confirmed a
proximity-triggered crusher and platforms that crumble and return automatically.

## Falling crusher

Drag `assets/editor/templates/falling_crusher.tx` onto the **hazards object layer**.
The Point marks the **top-middle of a 64×64 stone block at its raised position**.
The block extends 32 pixels left, 32 pixels right and 64 pixels below the Point.
Existing map Points were left unchanged at the user's request; reposition them
manually in Tiled. For the same previous block position, move its Point 32 pixels
right while keeping Y unchanged.
Leave the block's starting box clear of solid terrain.

Movement follows a fixed vertical rail: attacks go down, then the return goes up
to the authored height. Slight overlaps with a mounting ceiling are tolerated.
The December 23 fix prevents collision depenetration from pushing a descending
crusher upward or sideways. Floor collision and swept damage remain active.

It waits until Pink Monster is below and horizontally close, flashes its eyes
and shakes during a warning, drops quickly, pauses at the bottom and rises slowly.
It re-arms when it returns to its starting height. Leaving its trigger zone after
the warning starts does not cancel that drop.

Touching the block in any state costs one life through the usual 2-second death /
3-second game-over flow. Its damage box has a 4-pixel inset. The falling path is
checked too, so a fast drop cannot pass through the player between frames.
It damages rather than pushes the player; it cannot be ridden.

| Tiled property | Default | Range / meaning |
| --- | ---: | --- |
| `distance` | 160 | 1–4096 px downward travel; solid terrain can stop it earlier |
| `fall_speed` | 420 | 1–1200 px/s |
| `rise_speed` | 90 | 1–600 px/s |
| `warning_delay` | 0.35 | 0.05–5 seconds before dropping |
| `hold_delay` | 0.8 | 0.05–10 seconds before rising |
| `trigger_range` | 32 | 0–512 px to either side of the block's horizontal footprint |

The crusher stops on solid terrain or a fire-bar pivot. Enemies, other crushers,
moving decks and crumbling decks do not stop its travel. Its trigger requires
the player's top to be below the raised block's bottom. Place it high enough to
leave a clear passage underneath before activation.

Implementation: [falling_crusher.lua](../../src/obstacles/falling_crusher.lua).

## Crumbling platform

Drag `assets/editor/templates/crumbling_platform.tx` onto **hazards**. The Point
marks the **top-left of a 64×16 cracked stone deck**. Its surface is one-way:
land from above, jump through from below, and walk/jump off freely.

Entry from solid ground uses a top-only collision response, including corners.
A **2-pixel step-up tolerance** accommodates tiny Tiled point/layer offsets.
This fixes the first bridge's 1.33-pixel height mismatch without changing the
user's map or collapse timings. Larger height differences require a jump or
aligning the platform with the floor.

Standing on it starts visible cracks and shaking. Once started, the timer keeps
running even if the player leaves. The deck then sheds debris and loses its
collision body. It returns after the configured delay, waiting if a player or
enemy occupies the space. Crumbling itself causes no contact damage; falling into
a pit after losing support uses the normal one-life-loss flow.

| Tiled property | Default | Range / meaning |
| --- | ---: | --- |
| `crumble_delay` | 0.65 | 0.1–10 seconds of warning before collapse |
| `respawn_delay` | 3 | 0–60 seconds after collapse; 0 means until death/reload |

Death, game over, map reload and repeating a level restore every crusher and
crumbling deck to their original state. These objects do not need `collidable`
on the hazards layer; their code manages collision bodies.

Implementation: [crumbling_platform.lua](../../src/obstacles/crumbling_platform.lua).

## Level 1.3

The editable source is [level_1_3.tmx](../../assets/maps/level_1_3.tmx); the game loads
[level_1_3.lua](../../assets/maps/level_1_3.lua), exported with Tiled's **Embed tilesets**
and **Detach templates** options. Open the shared project before editing.

The original starter was **64×11 tiles / 2048×352 px**, with a safe start, a crusher on solid
ground, a crumbling bridge, a combined encounter and a safe finish. There are
**2 crushers and 6 crumbling decks**. The first bridge's crumble delay is 0.9s;
the combined bridge uses 0.75s. Both return after 3s.

At the December 23 close, the user-edited 1.3 is **150×11 / 4800×352 px**, with
additional enemies, 3 crushers and 14 crumbling decks. Earlier starter counts
above are historical examples. The user moved/tuned the crushers.
The current TMX is the authority for placements. The movement fix preserves
those edited positions; current route timing needs manual playtesting.

Select **1.3** from the third selector box, Continue from 1.2, or launch:

~~~powershell
& 'C:\Program Files\LOVE\lovec.exe' . --level=1.3
~~~

Controls remain arrows to move, **Z to run**, **X to jump**. Completion offers
Continue/Repeat/Stage selector/Quit; Continue after 1.3 reports no more stages.
Main Theme plays in 1.3 like the other levels. Levels 1.1 and 1.2 were left unchanged.

## Verification

Full validation: **978/978 checks across 26 suites**. Relevant suites:

- `crusher`: 51 checks, including the exact ceiling-overlapping placements that previously moved upward, fixed X, floor stopping and return to the authored height.
- `crumbling_platform`: 28 checks, including standing, one-way landing, collapse, return and occupied space.
- `level_1_3`: 45 checks, including current-map loading, Tiled template export, damage, recovery,
  resetting both hazards, actual run input and completion at the edited map edge.
  Mechanics use `src/selftest/fixtures/new_hazards.lua`, exported by Tiled from
  its matching TMX. The live user level no longer has to retain the original
  sample gaps, object counts, tuning or jump route.
- `platform_entry`: 24 checks for walking/running onto the bridge from either
  direction at 30/60/120 Hz, in isolated geometry and the actual edited level.

Use `lovec . --test=crusher,crumbling_platform,level_1_3 --preview` to run them and
save `Tests Results/level_1_3_preview.png`. The overview's section labels are test
annotations, not extra gameplay HUD. Manual playtesting is still needed for
timing and visual preferences.
