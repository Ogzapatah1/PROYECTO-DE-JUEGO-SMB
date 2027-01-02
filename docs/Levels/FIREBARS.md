# Level 1.2 and procedural fire bars

## Tune encounters in Tiled

Use **Tiled for per-obstacle settings**. Lua contains shared defaults, drawing, movement and collision rules. This lets each bar have a different configuration without editing code or affecting the others.

Open `assets/maps/level_1_2.tmx`. On the **hazards** object layer, select a Point named **`fire_bar`**. In its Properties panel, edit the existing custom properties:

To add a bar in either stage, you can drag `assets/editor/templates/fire_bar.tx` from the shared Tiled project's Project panel onto the `hazards` layer. It supplies all defaults. Enable **Detach templates** on Lua export; see `TILED_ASSET_LIBRARY.md`.

| Property | Tiled type | Meaning | Default |
| --- | --- | --- | --- |
| `length` | int | Number of fireballs, from 1 to 12 | 6 |
| `speed` | float | Degrees per second, from 0 to 360; 0 stops rotation | 60 |
| `direction` | string | Exactly `clockwise` or `counterclockwise` | `clockwise` |
| `angle` | float | Optional starting angle in degrees, from -360 to 360 | 0 |

An angle of 0 points right, 90 down, 180 left and 270 up. A speed of 60 means one full turn every six seconds. Length counts fireballs, not tiles or pixels.

To add another bar, duplicate an existing `fire_bar` Point, move it, then edit its properties. Or use Insert Point, set its Name to `fire_bar`, and add properties manually; missing properties use the Lua defaults. The point marks the **center of the pivot**, unlike enemy spawn points, which mark the top-left of their boxes.

The pivot is a solid 32x32 block. For a block resting on a floor at `y = 288`, place its center at `y = 272`. Keep the pivot clear of other solid tiles and leave enough room for its arm to sweep. Fireballs rotate through terrain rather than colliding with it.

Save the `.tmx` and export its matching Lua file, then press **R** while playing that stage. Under **Edit > Preferences > General**, enable **Repeat last export on save**, **Embed tilesets**, and **Detach templates**.

Tiled shows the editable pivot points; the procedural block, fireballs and rotation are drawn by the game. No sprite image or tileset is needed for a fire bar.

## Play level 1.2

Complete level 1.1 and press **C**. This loads 1.2 and carries your remaining lives forward. The HUD and completion screen show the actual level number.

For direct testing, run from the game folder:

```powershell
& 'C:\Program Files\LOVE\lovec.exe' . --level=1.2
```

**R** reloads/repeats the current level with three lives. Game over also restores three lives on the current level. **F** still quits after completion. At the end of 1.2, **C** shows the existing "no more stages" message.

## Current map and original starter

At session close, level 1.2 is **160x11 tiles**, with **13 fire bars, 2 moving platforms and 3 spikes**. The current TMX contains the user's live placements/settings.

The original implementation was an 80x11-tile starter with the four examples below. This is a historical configuration example, not the current layout:

| Pivot center | Length | Speed | Direction | Starting angle |
| --- | --- | --- | --- | --- |
| (464, 272) | 3 | 35 | clockwise | 0 |
| (976, 272) | 4 | 45 | counterclockwise | 180 |
| (1488, 240) | 5 | 50 | clockwise | 270 |
| (2000, 272) | 6 | 60 | counterclockwise | 90 |

Playtest and adjust these encounters in Tiled. Level 1.1's geometry and object placements have not been changed.

## Drawing and damage

`src/obstacles/firebar.lua` draws a 32x32 brown pivot and 16x16 fireballs using crisp colored rectangles. The first ball center is 24 pixels from the pivot, followed by 16-pixel spacing. The outer reach is `16 * length + 16` pixels including artwork. The 2x display enlarges this art without changing world units.

Only fireballs cause damage. Each has a forgiving circular damage radius of 6 pixels, compared with an 8-pixel visual radius. The pivot is solid but harmless. Collision checks cover the swept rotation between frames as well as its endpoints.

Contact uses the existing shared life system: one life lost, a 2-second death delay, or a 3-second game-over delay at zero lives. The bar angle resets on respawn/replay so each attempt starts consistently. Stage completion keeps priority over hazard contact in the same frame.

## Tests

```powershell
& 'C:\Program Files\LOVE\lovec.exe' . --test=firebar,levels
```

`firebar` checks procedural drawing, property validation, speed/direction, frame-rate independence, circular and swept collision, solid pivot geometry and reset. `levels` checks Tiled values, continuing from 1.1 to 1.2, life loss/respawn/game over, replay of the current stage, rendering, final completion choices and direct launch.

Closing validation: **26 fire-bar checks and 64 level-flow checks**, with **558/558 overall in 18 suites**. Counts depend partly on mapped instances. `Tests Results/level_1_2_preview.png` is a render snapshot and may predate user edits. Manual encounter playtesting remains. See [the test guide](../../src/selftest/TESTING.md).
