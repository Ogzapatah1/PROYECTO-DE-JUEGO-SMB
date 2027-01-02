# Castle stages and test level 1.4

The stage selector has **four columns and three rows**. World 1 occupies the
first row: **1.1, 1.2, 1.3, 1.4**. Castle-stage labels are **red**; regular-stage
labels stay white. Eight unused faces remain black. Arrows move through the grid;
Z/X/C starts a registered stage, and S returns here after completion.

A stage whose name ends in `.4` is marked as a castle automatically, including
future 2.4/3.4 stages. `isCastle = true` in STAGES can also mark a stage explicitly.
Add later worlds in order, four stages per world. The current menu has 12 slots.

## Level 1.4: consolidation challenge

[level_1_4.tmx](../../assets/maps/level_1_4.tmx) is the editable source;
[level_1_4.lua](../../assets/maps/level_1_4.lua) is its Tiled export. The level is
**128×11 tiles / 4096×352 pixels**, registered after 1.3.

The supplied castle reference inspired the dark enclosed room, grey brick floor
and ceiling, lava gaps, small ledges and final staircase. This is a test layout,
designed to combine the mechanics introduced by earlier stages:

| Section | Main challenge |
| --- | --- |
| Entrance | Avoid enemies and spikes inside the castle corridor |
| First lava gap | Jump onto a moving wooden deck and use it to reach solid ground |
| Middle rooms | Time fire bars, enemy movement and proximity-triggered crushers |
| Crumbling bridge | Keep moving or jump before the decks disappear |
| Final lava chamber | Jump between small crumbling ledges near a rotating fire bar |
| Exit approach | More hazards, then climb the brick staircase to the right edge |

The saved starter contains **2 Dudes, 2 Owlets, 4 spikes, 2 fire bars, 1 moving
platform, 2 crushers, 5 crumbling platforms and 3 lava pools**. Existing enemy
behavior, hazard settings and life recovery are reused. **Castle Theme Loop.mp3**
plays throughout 1.4 and future castle stages; regular levels keep Main Theme.
Continue carries lives from 1.3;
Repeat/reload restores three lives. Continue after 1.4 reports no more stages.

At session close the user confirmed being **happy with castle level 1.4**. Keep
the current user-edited layout as a satisfactory baseline. The next priority is
[animation learning for more complex enemies](../Art/ANIMATION_LEARNING_PLAN.md), rather
than required castle retuning. The counts above describe the original starter;
the current TMX includes subsequent user edits.

## Edit the castle in Tiled

Open the shared project and `level_1_4.tmx`. The same `ground`, `obstacles`,
`spawn` and `hazards` layers and object templates work here.

The map has a string custom property **`theme = castle`**. With it enabled,
[src/castle.lua](../../src/castle.lua) draws grey bricks over collidable terrain.
Tiled still shows the existing cave terrain tiles; their positions define the
actual collision geometry. The runtime brickwork needs no extra image file.

Lava uses **Rectangle objects** named exactly **`lava`** on `hazards`. Drag
[lava.tx](../../assets/editor/templates/lava.tx), then adjust X/Y/Width/Height.
It is a rectangle, unlike the Point templates used for other hazards. The
rectangle's top edge is the visible lava surface and damage boundary; contact
costs one life. Leave the ground erased underneath a lava gap. In the starter,
lava begins at Y=320. Lava rendering/damage is enabled by the castle map theme.

Place enemies on `spawn`, spikes on `obstacles`, and the other templates on
`hazards`. Crusher Points remain **top-middle**; deck Points are **top-left**;
fire bars use their pivot center. Edit settings on each placed instance.

Save/export with **Embed tilesets** and **Detach templates**. A saved Lua export
destination is included in the new TMX; enable **Repeat last export on save** in
Tiled Preferences. Press R while playing 1.4 to load map edits. Relaunch for code
or stage-registry changes. See [the complete Tiled guide](TILED_GUIDE.md).

## Validation and previews

The full run passed **978/978 across 26 suites**. `castle` passed **60/60**, covering
the real Tiled export, all asset types, lava contact/safe clearance, recovery,
rendered brick/lava pixels, completion, selector return and clearing the theme
when leaving the castle. The selector suite checks red castle lettering and
four-column navigation; level/music suites cover all four stages.

This is the last recorded implementation run, before subsequent user edits to
the 1.4 layout. No fresh game tests were run during the documentation closeout;
review live-map assumptions if later layout changes affect a test.

~~~powershell
& 'C:\Program Files\LOVE\lovec.exe' . --level=1.4
& 'C:\Program Files\LOVE\lovec.exe' . --test=castle,stage_select --preview
~~~

Optional screenshots are written to `Tests Results/castle_bridge_preview.png`,
`castle_stepping_stones_preview.png` and `stage_select_preview.png`.

Tests that need a fixed crusher/crumbling layout now use the Tiled-exported
`src/selftest/fixtures/new_hazards.lua`, so tuning the real 1.3 does not force it
to keep the original sample positions or timings. No existing level layout was
edited to build this castle.
