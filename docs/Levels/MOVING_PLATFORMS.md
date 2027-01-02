# Two-block wooden moving platforms

The platform is drawn entirely in Lua: **64x16 pixels**, with two wooden blocks, a bright top rim, wood grain and square nails. No sprite image is required.

## Place it in any level using Tiled

1. Open `Platformer SMB.tiled-project` and the stage's `.tmx` file.
2. Select the **hazards** object layer.
3. Drag **`assets/editor/templates/moving_platform.tx`** from the Project panel onto the map.
4. The Point marks the **top-left of the deck**, not its center. Its top surface is the point's Y coordinate.
5. Select the placed Point and edit its custom properties:

| Property | Tiled type | Meaning | Default |
| --- | --- | --- | --- |
| `speed` | float | Movement speed in pixels per second, 0–600 | 60 |
| `distance` | float | Horizontal distance from the starting point to the right endpoint, 0–4096 pixels | 128 |

The platform starts at the Point, travels right by `distance`, then returns left and repeats. For example, a Point at X=160 with distance=128 moves between X=160 and X=288. The 64-pixel deck extends to X=352 at its rightmost position. At speed=60, a complete back-and-forth trip takes about 4.27 seconds. Setting speed or distance to zero makes a stationary platform.

Leave the deck and travel path clear of solid terrain. If it reaches a solid wall or a fire-bar pivot, it reverses instead of passing through. Keep the route inside the level and leave room for the player's body above it.

6. Save and export to the matching `.lua`. Under **Edit > Preferences > General**, enable **Repeat last export on save**, **Embed tilesets**, and **Detach templates**.
7. Relaunch the game after installing the code. Later map/property edits can be loaded with **R** while playing that stage.

An example was added near the start of **level 1.2**, at **(160, 224)** with speed=60 and distance=128. Existing map geometry and objects were preserved. Close old map tabs without saving stale copies and reopen the map before editing it.

At session close, the user has **2 moving platforms** in the expanded 1.2. The example above describes the initial sample; the current Tiled instances supply live placement/settings.

## Riding and collision

- Pink Monster lands on the deck from above and is carried in both directions.
- Walking or running adds his own movement to the platform's movement.
- Jumping leaves the platform immediately; it does not drag an airborne player.
- The deck is one-way: you can jump through it from below, and its sides do not push the player.
- Carried movement respects solid walls. If the player is blocked, the deck may slide out from underneath; it does not teleport him into the wall. Overlapping platforms can carry him only once per frame.
- The platform itself is harmless. Pits, spikes, enemies and fireballs keep their existing damage behavior.
- Movement pauses during death/completion screens. Respawn, game over and reload/replay reset the platform to its starting position.

## Implementation

`src/obstacles/moving_platform.lua` owns procedural drawing, horizontal movement and rider displacement. `Player.filter` supplies one-way landing behavior. `Tilemap.getMovingPlatformSpawns` reads visible `moving_platform` Points and their properties; `main.lua` updates the decks before the player's own movement and draws them in world space.

No per-stage behavior code is needed. Use the same template on the `hazards` layer of 1.1, 1.2, or a future map created from `stage_template.tmx`.

## Tests

```powershell
& 'C:\Program Files\LOVE\lovec.exe' . --test=moving_platform
```

Tests cover endpoints and reversals, frame-rate independence, two-way carrying, walking, jumping, one-way landing, wall collision, overlapping platforms, procedural drawing, Tiled export overrides, live game integration, and respawn/reload reset.

Closing validation: **43/43 platform checks**, **558/558 across 18 suites**. `Tests Results/moving_platform_preview.png` is a generated render snapshot, not a sprite asset. Manual encounter tuning remains. See [the test guide](../../src/selftest/TESTING.md).
