# Tiled guide for our game

**Cherry pickup:** drag `assets/editor/visual_templates/cherry.tx` onto **spawn**.
See [the cherry guide](../Systems/CHERRY_POWERUP.md) for its inventory, throwing and test map.

**December 27 update — new default:** use **image templates** from
`assets/editor/visual_templates/` for new enemies, hazards and player starts.
Follow [the visual-object guide](../Enemies%20and%20hazards/VISUAL_OBJECTS.md), including its preview map
and image alignment rules. Existing levels 1.1–1.4 have not been migrated.
The Point-template instructions and anchor coordinates below describe the
legacy objects still present in those levels; use the new guide for new images.

Updated December 23, 2026. This is the main practical guide for editing this
LÖVE2D project in **Tiled 1.12.2**. Examples use the English menu labels.

**The everyday loop:** open the level's `.tmx` → edit → save and export its matching
`.lua` → switch to that level in the game → press **R** to reload it.

## Contents

1. [Open the correct project and level](#1-open-the-correct-project-and-level)
2. [Make the map easier to see](#2-make-the-map-easier-to-see)
3. [Understand the panels and layers](#3-understand-the-panels-and-layers)
4. [Make a level longer](#4-make-a-level-longer)
5. [Paint ground and create gaps](#5-paint-ground-and-create-gaps)
6. [Place or move the player start](#6-place-or-move-the-player-start)
7. [Add enemies](#7-add-enemies)
8. [Add or move spikes](#8-add-or-move-spikes)
9. [Add fire bars](#9-add-fire-bars)
10. [Add moving wooden platforms](#10-add-moving-wooden-platforms)
11. [Add falling crushers](#11-add-falling-crushers)
12. [Add crumbling platforms](#12-add-crumbling-platforms)
13. [Move, duplicate or delete an existing object](#13-move-duplicate-or-delete-an-existing-object)
14. [Save and export correctly](#14-save-and-export-correctly)
15. [Create another level](#15-create-another-level)
16. [Troubleshooting](#16-troubleshooting)
17. [Quick reference and practice exercise](#17-quick-reference-and-practice-exercise)

## 1. Open the correct project and level

The game folder is:

```text
C:\Users\Usuario\Desktop\AI and Programing\Proyects\LOVE2D\PROYECTO DE JUEGO SMB
```

1. Open Tiled.
2. Open [Platformer SMB.tiled-project](../../Platformer%20SMB.tiled-project) from the
   game folder. This exposes our shared templates, tilesets and maps in Project.
3. Open the **TMX** of the level you want to edit:

| Level | Editable map | Runtime export | Size in tiles |
| --- | --- | --- | --- |
| 1.1 | [level_1_1.tmx](../../assets/maps/level_1_1.tmx) | `assets/maps/level_1_1.lua` | 80×11 |
| 1.2 | [level_1_2.tmx](../../assets/maps/level_1_2.tmx) | `assets/maps/level_1_2.lua` | 160×11 |
| 1.3 | [level_1_3.tmx](../../assets/maps/level_1_3.tmx) | `assets/maps/level_1_3.lua` | 150×11 (user-edited at close) |
| 1.4 | [level_1_4.tmx](../../assets/maps/level_1_4.tmx) | `assets/maps/level_1_4.lua` | 128×11 castle test |

Edit the `.tmx`; let Tiled generate the `.lua`. Manually changing a Lua map is
temporary because exporting the TMX replaces it.

If a map was changed outside Tiled, close its old tab **without saving a stale
copy**, then reopen the current TMX. Our accepted 1.1 and 1.2 layouts are useful
baselines; 1.3 is the current new-hazard test level.

## 2. Make the map easier to see

| Action in Tiled | How |
| --- | --- |
| Zoom in/out | Hold **Ctrl** and scroll over the map |
| Zoom with keys | **Ctrl + Plus / Minus** |
| Pan across a long map | Hold the middle mouse button, or hold **Space** and drag |
| Show/hide the grid | **Ctrl + G** |

Try **200%–400% zoom** for editing. Zoom in the map area, since scrolling over
the tileset changes the palette view instead. A wide map can look tiny when
fitted entirely into the window; zoom in and pan to work on one section.

These actions change the editor view. They do not resize our 32×32 tiles, sprites,
hitboxes or level. The running game separately uses a 512×288 logical view enlarged
to a 1024×576 window. [Official shortcut reference](https://doc.mapeditor.org/en/stable/manual/keyboard-shortcuts/).

## 3. Understand the panels and layers

| Panel | What it is for |
| --- | --- |
| **Layers** | Choose which map layer receives edits |
| **Tilesets** | Choose a tile to paint, such as `cave` or `spikes` |
| **Project** | Find maps and reusable `.tx` object templates |
| **Properties** | Edit the selected object's X/Y, name and custom settings |
| **Objects** | Find/select objects already placed on the map |

The `cave` and `spikes` tabs are **tilesets**, not layers. Selecting the spikes
picture chooses the brush tile; you must also select **obstacles in Layers**.
If a panel is missing, look in **View → Views and Toolbars** for its name.

Our maps use these exact layer names and types:

| Layer | Type | What belongs here | Collision setup |
| --- | --- | --- | --- |
| `ground` | Tile layer | Solid floors, walls and terrain platforms | Layer custom property `collidable`, type **bool**, checked/true |
| `obstacles` | Tile layer | Painted spike tiles | Leave `collidable` absent/false |
| `spawn` | Object layer | Player start, Dude and Owlet points | No layer collision property needed |
| `hazards` | Object layer | Fire bars, moving platforms, crushers, crumbling platforms | No layer collision property needed |

Keep layer offsets at zero for normal editing. The obstacle modules manage their
own collision and damage; adding `collidable = true` to hazards is unnecessary.

Layer offsets shift **every object on that layer**, in addition to each Point's
X/Y. Move the selected Point when adjusting one obstacle. Our one-way decks now
tolerate a step up of up to **2 pixels**, so a tiny height mismatch with the floor
does not make Pink walk through them. For a larger mismatch, align the deck's top
with the floor or jump onto it.

**Two placement methods:** ground/spikes are painted cells; enemies and procedural
hazards are **named Point objects**. A Point can look like a small marker in Tiled.
The game draws the enemy or obstacle at that marker; its full animated artwork
does not have to appear in the editor.

## 4. Make a level longer

For our maps, **Width is the level length in tiles**, while each tile stays 32×32.

```text
World length in pixels = map Width × 32
```

| Width | World length | Approximate 512-pixel-wide views |
| ---: | ---: | ---: |
| 64 | 2048 px | 4 |
| 80 | 2560 px | 5 |
| 120 | 3840 px | 7.5 |
| 160 | 5120 px | 10 |

To extend an existing map to the right:

1. Open its TMX and note its current Width/Height.
2. Choose **Map → Resize Map…**.
3. Increase **Width**, for example from `80` to `120`.
4. Keep **Height = 11** and tile size **32×32** for this game's current setup.
5. Use the anchor/offset preview to keep existing content at the **left**, with
   the old top-left still at `(0,0)`. The new empty area should appear on the right.
6. Apply the resize, then extend the ground and add encounters in that new area.
7. Save/export, reload in the game, and check the join with the old section.

Increasing width adds empty cells; it does not build a floor. Shrinking can cut
off terrain or objects, so check the preview before applying it. The Resize Map
command is documented in the [Tiled forum answer](https://discourse.mapeditor.org/t/change-map-size/4132).

Our camera and finish condition follow map width automatically. Completion occurs
when the player's X reaches **world width − 64**, so leave safe ground near the
right edge; there is currently no separate finish-point object to move.

**Height needs a code review:** the game currently treats player Y ≥ `350` as
falling into a pit. Making a much taller/deeper map in Tiled alone will not move
that threshold. Extend horizontally while keeping the existing height unless
we also adjust the game code.

## 5. Paint ground and create gaps

1. Select **ground** in Layers.
2. Select a terrain tile in the **cave** tileset.
3. Use **Stamp Brush** to paint the floor or wall.
4. Keep its layer property `collidable = true`.

For a pit, erase the ground through **all ground rows below the opening**. Erasing
only the grass/top row can leave a lower solid tile that catches the player.

The common floor surface is at **Y = 288**. On an 11-row map, the floor often
occupies the bottom two rows, starting there. Build a safe start and landing
areas, then test jumping gaps using **Z to run** and **X to jump**.

To create an elevated solid platform, paint cave tiles on `ground`. For a platform
that moves or crumbles, use its Point template on `hazards` instead.

## 6. Place or move the player start

1. Select the **spawn** object layer.
2. Choose **Select Objects**, then select the existing `player_spawn` marker.
3. Drag it or enter its **X** and **Y** in Properties.
4. Keep exactly one player start in a normal level.

If it is missing, drag
[player_spawn.tx](../../assets/editor/templates/player_spawn.tx) from Project onto
`spawn`. Its name must remain exactly **`player_spawn`**.

Player and enemy points mark the **top-left of a 32×32 collision box**:

```text
Spawn Y = floor surface Y − 32
Floor at Y = 288 → player/enemy point at Y = 256
```

Place the entire box above solid ground, clear of walls, spikes and hazards.
The point's X is in pixels: X = 320 means ten 32-pixel tiles from the map's left.

## 7. Add enemies

1. Select **spawn** in Layers.
2. In Project, open `assets/editor/templates/`.
3. Drag one of these templates onto the map:

| Enemy | Template | Exact Point name | Behavior |
| --- | --- | --- | --- |
| Dude Monster | [dude_monster.tx](../../assets/editor/templates/dude_monster.tx) | `dude_monster_spawn` | Patrol/chase; avoids cliff edges |
| Owlet Monster | [owlet_monster.tx](../../assets/editor/templates/owlet_monster.tx) | `owlet_monster_spawn` | Patrol/chase; walks off edges and falls |

4. Set its X/Y; use **Y = 256** on a floor at Y = 288.
5. Save/export and test. Add more template instances for more enemies.

The template supplies the correct name and Point shape. Keep the full 32×32
spawn box supported and outside solid terrain. Both enemies are harmful on contact.
Owlet does not fly; it waits until first entering the camera's horizontal view
before becoming active, then can continue moving offscreen.

Patrol/chase speeds and cliff behavior currently live in Lua. Enemy X/Y belong
in Tiled; arbitrary custom properties will not change behavior unless code reads
them. See [ENEMIES.md](../Enemies%20and%20hazards/ENEMIES.md).

## 8. Add or move spikes

1. Select the **obstacles tile layer** in Layers.
2. Select **spikes** in Tilesets, then click the spike tile.
3. Choose Stamp Brush and paint a cell **directly above the floor**.
4. Save/export and reload the game.

On a floor at Y = 288, the spike's 32×32 cell starts at **Y = 256**. Its upper
half is transparent; its artwork occupies the bottom 16 pixels and meets the floor.
The game uses a forgiving 20×12 damage box, inset horizontally by six pixels.

To move one spike, the easiest method is to **erase the old cell and paint the new
cell** on `obstacles`. You can also move a tile selection with cut/paste. It is
not an object Point, so Select Objects will not move it.

The correct runtime image is
`assets/sprites/enemies/Obstacles/Spike/spikes-brown-32x32.png`.
Use upright spikes; do not substitute the enlarged concept image.

If the palette is missing from a custom map, add the existing
[spikes.tsx](../../assets/sprites/enemies/Obstacles/Spike/spikes.tsx) tileset, create an
`obstacles` tile layer if needed, and use the export settings in section 14.
Existing stages and the starter already include it. See [SPIKES.md](SPIKES.md).

## 9. Add fire bars

1. Select the **hazards object layer**.
2. Drag [fire_bar.tx](../../assets/editor/templates/fire_bar.tx) from Project.
3. Select the placed Point and edit its custom properties in Properties.

The Point marks the **center** of a solid, harmless 32×32 pivot. For a pivot
resting on a floor at Y = 288, use **Y = 272**. Leave the pivot clear of terrain.

| Property | Type | Default | Meaning / allowed values |
| --- | --- | ---: | --- |
| `length` | int | 6 | Number of fireballs, 1–12 |
| `speed` | float | 60 | Degrees/second, 0–360; zero stops rotation |
| `direction` | string | `clockwise` | Exactly `clockwise` or `counterclockwise` |
| `angle` | float | 0 | Starting degrees, −360 to 360 |

Angles: **0 right, 90 down, 180 left, 270 up**. Speed 60 makes one rotation in six
seconds. Length counts balls, not tiles. Fireballs can rotate through terrain;
leave enough space for a playable route. Only the fireballs cause damage.

Example: `length = 3`, `speed = 35`, `direction = counterclockwise` creates a shorter,
slower bar. Save/export before testing. See [FIREBARS.md](FIREBARS.md).

## 10. Add moving wooden platforms

1. Select **hazards**.
2. Drag [moving_platform.tx](../../assets/editor/templates/moving_platform.tx).
3. Position the Point at the **top-left of the 64×16 deck**.

| Property | Type | Default | Meaning / allowed values |
| --- | --- | ---: | --- |
| `speed` | float | 60 | Pixels/second, 0–600 |
| `distance` | float | 128 | Travel to the right from starting X, 0–4096 pixels |

The deck moves right, then returns left repeatedly. A Point at **X = 160** with
`distance = 128` moves its left edge between **160 and 288**. Its right edge can
reach **352** because the deck is 64 pixels wide.

Keep the route clear of walls, with room for the player above it. Solid obstacles
can make it reverse early. A zero speed or distance makes it stationary.
Pink Monster can ride, walk/jump off and jump through from below.
See [MOVING_PLATFORMS.md](MOVING_PLATFORMS.md).

## 11. Add falling crushers

1. Select **hazards**.
2. Drag [falling_crusher.tx](../../assets/editor/templates/falling_crusher.tx).
3. Position the Point at the **top-middle of the raised 64×64 block**.
   The block extends 32 pixels to each side and 64 pixels downward from it.
4. Leave its starting box clear of terrain and enough passage underneath.

The crusher detects Pink approaching underneath, warns by shaking/changing its
eyes, drops quickly, pauses and rises slowly. Touching it costs one life.

| Property | Type | Default | Meaning / allowed values |
| --- | --- | ---: | --- |
| `distance` | float | 160 | Maximum downward travel, 1–4096 px |
| `fall_speed` | float | 420 | Drop speed, 1–1200 px/s |
| `rise_speed` | float | 90 | Return speed, 1–600 px/s |
| `warning_delay` | float | 0.35 | Warning before dropping, 0.05–5 seconds |
| `hold_delay` | float | 0.8 | Pause before rising, 0.05–10 seconds |
| `trigger_range` | float | 32 | Extra horizontal detection on each side, 0–512 px |

Example: **X = 288, Y = 64, distance = 160**. The block spans X=256–320. Its raised bottom is at 128;
at full drop its top is 224 and bottom is 288. A solid floor can stop it sooner.
Increase `warning_delay` for more reaction time. Decrease `fall_speed` for a slower
drop. A crumbling or moving platform does not stop the crusher's fall.

Its 64×64 size is fixed in code; moving/resizing a Point does not change that size.
See [CRUSHERS_AND_CRUMBLING.md](../Enemies%20and%20hazards/CRUSHERS_AND_CRUMBLING.md).

## 12. Add crumbling platforms

1. Select **hazards**.
2. Drag [crumbling_platform.tx](../../assets/editor/templates/crumbling_platform.tx).
3. Place the Point at the **top-left of a 64×16 deck**.

| Property | Type | Default | Meaning / allowed values |
| --- | --- | ---: | --- |
| `crumble_delay` | float | 0.65 | Time after standing before collapse, 0.1–10 seconds |
| `respawn_delay` | float | 3 | Time after collapse before return, 0–60 seconds |

Pink can land from above or jump through from below. Standing starts cracks and
shaking; stepping away does not cancel the countdown. The deck disappears and
returns after its delay, waiting if an entity occupies the space. A return delay
of **0** means it stays gone until death/reload.

Place three Points at **X = 640, 704, 768; Y = 288** for a 192-pixel-wide bridge.
Erase the ground underneath if you want collapsing to expose a pit. Keep ground
under it if you want a safe practice area. Crumbling itself does not hurt; falling
into a pit does. Death/reload resets all decks and crushers.

For an easier bridge, try `crumble_delay = 0.9` and `respawn_delay = 3`, as in the
first bridge of 1.3. See [CRUSHERS_AND_CRUMBLING.md](../Enemies%20and%20hazards/CRUSHERS_AND_CRUMBLING.md).

### Castle brickwork and lava

Level **1.4** has map custom property `theme = castle`. Paint cave terrain on
`ground` as usual; the game renders it as grey castle bricks. For lava, drag
[lava.tx](../../assets/editor/templates/lava.tx) onto `hazards`. It is a **Rectangle**,
not a Point: set its X/Y and Width/Height to cover the pool. Its top edge is the
damage surface. Erase ground below a lava gap; the castle uses Y=320 for its pools.
Lava rendering/damage requires the castle theme. See [CASTLE_LEVELS.md](CASTLE_LEVELS.md).

## 13. Move, duplicate or delete an existing object

For **enemies, player start and procedural hazards**:

1. Select the object's layer: `spawn` or `hazards`.
2. Choose **Select Objects** from the toolbar.
3. Click the marker, or select it in the Objects panel if it is hard to find.
4. Drag it or enter exact **X/Y** in Properties. Do not rename it accidentally.
5. Change custom properties on the **placed object** to tune that encounter.
6. Save/export, then reload the level.

An existing Point can be moved without deleting/recreating it. Copy/paste it for
another instance; check the destination layer and change the copy's position.
Delete a selected object to remove it. For **spikes/ground**, use tile tools instead.
See [Tiled's object guide](https://doc.mapeditor.org/en/stable/manual/objects/).

Edit the placed instance rather than the template when changing one encounter.
Editing a template changes shared defaults for instances that have not overridden
them. Dragging a template from Project creates an instance; **Insert Template**
also supports repeated placement. [Official template guide](https://doc.mapeditor.org/en/stable/manual/using-templates/).

Keep exact Point names:

```text
player_spawn
dude_monster_spawn
owlet_monster_spawn
fire_bar
moving_platform
falling_crusher
crumbling_platform
```

## 14. Save and export correctly

### One-time setup

Under **Edit → Preferences → General**, enable:

| Setting | Why our project needs it |
| --- | --- |
| **Repeat last export on save** | Repeats an already configured export when the TMX is saved |
| **Embed tilesets** | Places tileset data inside the exported map for STI |
| **Detach templates** | Resolves `.tx` names/properties into the runtime map |

**Repeat last export on save is in Preferences, not the File menu.** The export
options affect output without forcing you to remove reusable external resources
from the editable TMX. [Official export preferences](https://doc.mapeditor.org/en/latest/manual/preferences/).

### Set the export destination for each map

1. Save the editable file with **Ctrl + S** as `assets/maps/level_1_3.tmx`, for example.
2. Choose **File → Export As…**.
3. Select the **Lua map format** and save to **`assets/maps/level_1_3.lua`**.
4. Confirm replacement of that level's previous export if asked.
5. Check that the `.lua` was updated in the correct maps folder.

Do this once for **each** map; repeat-export needs an existing destination. When
creating a new level with Save As, explicitly set its new export path too, so
you do not overwrite another level's Lua file.

### Each time you edit

1. Save the TMX with Ctrl + S.
2. Let automatic export update the matching Lua. If unsure, use Export As again.
3. Switch to the game and start the level you edited.
4. Press **R in the game** to reload it while preserving lives, inventory and retries.

R reloads the **current** stage. It does not switch from 1.1 to 1.3. At startup,
use arrows and Z/X/C to choose the stage. After completion, **S** returns to the
selector. Changes to code, registered levels or audio config need a full relaunch.

## 15. Create another level

1. Open [stage_template.tmx](../../assets/maps/stage_template.tmx).
2. Use **Save As** to make `assets/maps/level_2_1.tmx`, for example. Keep the starter. Level 1.4 already exists.
3. Keep a **finite, orthogonal map with 32×32 tiles** and, normally, height 11.
4. Resize width if needed. The starter includes terrain/spikes tilesets, all four
   layers, a floor and player start.
5. Place objects from the same shared templates; all existing behaviors are reusable.
6. Export explicitly to `assets/maps/level_2_1.lua` with our export settings.
7. Register it in the **STAGES table in [main.lua](../../main.lua)**. This is a code
   step; saving a TMX alone does not add it to the selector. Add a row such as:

```lua
{ name = "2.1", path = "assets/maps/level_2_1.lua" },
```

8. Relaunch. Registered stage order determines both selector order and Continue.
   The selector has twelve slots, four per row. Register 2.1–2.4 in order on the
   second row. Every `.4` stage label is red to mark the harder castle challenge.

A raw image in `assets/sprites` is not automatically a playable enemy or hazard.
It needs a suitable tileset/template and game behavior. Existing supported assets
can be reused freely; a new hazard type needs code before a Point can activate it.

## 16. Troubleshooting

| Problem | What to check |
| --- | --- |
| The whole level is too small to edit | Zoom in over the map; pan rather than fitting the whole long map on screen |
| I selected the spikes tab but cannot move a spike | That tab is a tileset. Select `obstacles` in Layers and use tile tools |
| My brush paints the wrong thing/layer | Check both the selected **layer** and the selected **tileset/tile** |
| I see only a point for an enemy or hazard | Expected for our templates. The game draws its full artwork |
| I cannot select an existing hazard | Use Select Objects, select `hazards`, check the layer is unlocked, or use Objects |
| A placed object is missing in the game | Check exact name, Point shape, layer, latest Lua export and current stage; keep it visible while testing |
| An Owlet is absent or falls away | Ensure its full spawn box is above supported ground. It activates at first camera encounter and can then walk off cliffs |
| The player/enemy appears inside a floor | Use top-left coordinates; on floor Y=288, the 32×32 character starts at Y=256 |
| My fire-bar pivot is positioned incorrectly | Its Point is the pivot center; a crusher uses top-middle, while decks/characters use top-left |
| My moving platform travels farther than expected | `distance` controls left-edge travel; add its 64-pixel width when checking total reach |
| A crumbling platform leaves an invisible floor | Erase solid `ground` underneath if you intended a pit; check both ground rows |
| Walking onto the first platform fails, but jumping onto it works | Relaunch after the entry-collision fix. Check its surface Y and the hazards layer's offsets; small mismatches up to 2 pixels are tolerated |
| A crusher will not trigger | Put Pink below the raised block's bottom and within its horizontal trigger range; keep the starting box clear |
| A crusher moved upward instead of dropping after repositioning | Relaunch after the December 23 movement fix. Slight ceiling overlaps no longer reverse a drop; upward movement is only its normal return after impact |
| Saved changes do not appear | Save **and export** the matching Lua, then press R while playing that level |
| Automatic export does nothing | Export As once to establish that map's Lua path, then enable repeat-export in Preferences |
| “STI does not support external Tilesets” | Enable **Embed tilesets**, then re-export; the runtime Lua must not depend on external `.tsx` files |
| Enemy/hazard template names/settings disappear on export | Enable **Detach templates**, then export again |
| An edit changes several objects unexpectedly | You may have edited their shared template or selected several instances |
| The level became longer but I fall into empty space | Resizing adds empty cells. Paint new ground or deliberately bridge the gap |
| I made the map deeper but still die near the old floor | The pit threshold is currently Y=350 in code; see section 4 |
| I created a level but it has no selector box | Export it, register it in STAGES, and fully relaunch |

For temporary editing, locking a layer helps avoid accidental changes. Do not
use layer visibility as a universal way to remove gameplay objects: runtime
visibility handling differs between object types. Delete the intended instance
and export when you want it removed from play.

## 17. Quick reference and practice exercise

### Which asset goes where?

| Asset | Select in Tiled | Layer | Position means |
| --- | --- | --- | --- |
| Terrain | `cave` tile | `ground` | Grid cell |
| Spikes | `spikes` tile | `obstacles` | 32×32 cell above floor |
| Player / Dude / Owlet | Corresponding `.tx` template | `spawn` | Top-left of 32×32 box |
| Fire bar | `fire_bar.tx` | `hazards` | Pivot center |
| Moving platform | `moving_platform.tx` | `hazards` | Top-left of 64×16 deck |
| Falling crusher | `falling_crusher.tx` | `hazards` | Top-middle of raised 64×64 block |
| Crumbling platform | `crumbling_platform.tx` | `hazards` | Top-left of 64×16 deck |
| Castle lava | `lava.tx` Rectangle | `hazards` | Top-left of the pool; Width/Height define its size |

### A small practice edit

1. Open `level_1_3.tmx` through the shared project.
2. Zoom in on the first crusher.
3. Select `hazards`, choose Select Objects, then select its Point near `(256,64)`.
4. Change **warning_delay** on this placed instance from `0.45` to `0.8` seconds.
5. Save/export `level_1_3.lua`.
6. Start **1.3** in the game and press R if it is already running.
7. Approach the crusher: it should give a longer warning before dropping.

That one edit exercises selecting the right layer, selecting an existing object,
editing a property, exporting and testing. Then try moving a Point by changing X,
or paint one spike on `obstacles` above a safe floor section.

### Before testing

- Correct TMX and current game stage?
- Correct layer, object name and anchor?
- Export settings enabled, and matching Lua updated?
- R pressed in the game, or game relaunched after a code change?

More detail: [asset library](TILED_ASSET_LIBRARY.md), [enemies](../Enemies%20and%20hazards/ENEMIES.md),
[spikes](SPIKES.md), [fire bars](FIREBARS.md),
[moving platforms](MOVING_PLATFORMS.md),
[crushers and crumbling platforms](../Enemies%20and%20hazards/CRUSHERS_AND_CRUMBLING.md).
