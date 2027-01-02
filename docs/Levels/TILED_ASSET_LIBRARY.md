# Shared assets in every stage

**New default, December 27:** choose image objects from
`assets/editor/visual_templates/` in the Project panel. See
[VISUAL_OBJECTS.md](../Enemies%20and%20hazards/VISUAL_OBJECTS.md) for placement, preview and export steps.
The old Point-template reference below applies to existing, unmigrated objects.
The old templates remain intact on disk, but are no longer a default Project
folder. No migration of levels 1.1–1.4 has been performed.

For the complete step-by-step reference, start with [TILED_GUIDE.md](TILED_GUIDE.md).

Open **`Platformer SMB.tiled-project`** in Tiled, then open the stage you want to edit. The Project panel contains your maps, sprites, tilesets, and reusable object templates. Levels 1.1, 1.2 and 1.3 include the editing layers and embedded spike tileset. The accepted 1.1/1.2 maps were preserved.

## Choose the asset and its layer

| Asset | How to select it | Layer |
| --- | --- | --- |
| Cave terrain | Select tiles from the `cave` tileset; paint with Stamp Brush | `ground` tile layer |
| Spikes | Select the tile from the `spikes` tileset; paint with Stamp Brush | `obstacles` tile layer |
| Dude Monster | Drag `assets/editor/templates/dude_monster.tx` from Project onto the map | `spawn` object layer |
| Owlet Monster | Drag `assets/editor/templates/owlet_monster.tx` from Project onto the map | `spawn` object layer |
| Fire bar | Drag `assets/editor/templates/fire_bar.tx` from Project onto the map | `hazards` object layer |
| Moving wooden platform | Drag `assets/editor/templates/moving_platform.tx`; edit `speed` and `distance` | `hazards` object layer |
| Falling crusher | Drag `assets/editor/templates/falling_crusher.tx`; edit drop/return/warning settings | `hazards` object layer |
| Crumbling stone platform | Drag `assets/editor/templates/crumbling_platform.tx`; edit crumble/return delays | `hazards` object layer |
| Castle lava | Drag `assets/editor/templates/lava.tx`; resize its Rectangle; requires castle map theme | `hazards` object layer |
| Player start | Move the existing `player_spawn` point, or use `player_spawn.tx` if there is none | `spawn` object layer |

Enemy, fire-bar and moving-platform templates are **named Point objects**, not painted tiles. They supply the exact names the game expects, so you do not have to type them. You can also use Tiled's Insert Template tool to place multiple instances. Tiled shows points for these entities; the game draws their sprites or procedural artwork.

Moving-platform templates are also Points, marking the top-left of a 64x16 wooden deck. They can be used in any stage and carry the player left/right. See `MOVING_PLATFORMS.md` for placement, travel bounds, and riding behavior.

Crusher and crumbling-platform templates are Points too: **top-middle** of the raised
64×64 crusher or **top-left** of the 64×16 deck. They are drawn procedurally by the game, so Tiled
shows their named points. See [the hazard guide](../Enemies%20and%20hazards/CRUSHERS_AND_CRUMBLING.md) for
sizes, timing/speed properties, collision rules and the level 1.3 test layout.

Select the correct object layer **before** dragging a template. Enemy points mark the top-left of the 32x32 box; use Y=256 for a floor at Y=288. Fire-bar points mark the pivot center; use Y=272 for a pivot resting on that same floor.

For a fire bar, change `length`, `speed`, `direction`, and `angle` on the placed instance. Changes to an instance affect that encounter. Editing the template itself changes its shared defaults and can affect other instances.

Only `ground` should have the layer property `collidable = true`. Spikes use their tile's hazard property, and enemy/fire-bar instances use the game logic already shared by both stages.

## Save and export

Under **Edit > Preferences > General**, enable:

- **Repeat last export on save**: Ctrl+S repeats the Lua export once its destination has been set.
- **Embed tilesets**: compatible with the STI map loader.
- **Detach templates**: resolves template names and properties into the Lua export, so the game does not need to read `.tx` files.

The editable `.tmx` keeps its reusable template links. Export each map as its matching `.lua`: `level_1_1.lua`, `level_1_2.lua` or `level_1_3.lua`. Press **R** while playing that stage to reload it.

Castle **1.4** uses `level_1_4.tmx` → `level_1_4.lua` and the same export settings.
Its map property `theme = castle` enables grey brickwork and Rectangle lava.
See [CASTLE_LEVELS.md](CASTLE_LEVELS.md) for details.

Because the maps were updated outside Tiled, close old open map tabs without saving stale copies, then reopen the current files before editing.

## Future stages

Open **`assets/maps/stage_template.tmx`**, then **Save As** a new stage name in `assets/maps`. It already has `cave` and `spikes`, a floor and player start, and all four layers (`ground`, `obstacles`, `spawn`, `hazards`). Choose enemy and fire-bar templates from the same Project panel.

Export the new stage as Lua. To make it playable as a new stage, add its name/path to `STAGES` in `main.lua`; asset behaviors do not need to be rewritten. To extend an existing stage, use Map > Resize Map, increase Width with the old content anchored left, then paint the added ground. Camera/finish bounds follow the exported map width.

For an existing custom map that was not created from the starter, add the reusable `spikes.tsx` tileset and the needed layers, then embed the tileset before exporting. `assets/editor/tilesets/cave.tsx` is the reusable terrain tileset if needed. The Project file exposes all sprite files for creating additional tilesets; only assets with implemented game behavior become gameplay entities automatically.

## Verification

`src/selftest/fixtures/asset_library.tmx` uses the shared external tilesets and templates. Its Lua export was generated by Tiled with `--embed-tilesets --detach-templates`. The `asset_library` suite loads the result, creates both enemies and a configured fire bar, and checks spike damage. It also verifies that level 1.2 exposes the spike palette and paint layer.

The fixture also includes a moving-platform template whose overrides are exercised by `moving_platform`. Closing project validation: **558/558 across 18 suites**. See [the complete inventory](../../src/selftest/TESTING.md).

Run:

```powershell
& 'C:\Program Files\LOVE\lovec.exe' . --test=asset_library
```
