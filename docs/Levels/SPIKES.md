# Spikes: placing hazards in Tiled

## Current setup

- Runtime artwork: `assets/sprites/enemies/Obstacles/Spike/spikes-brown-32x32.png`.
- Reusable Tiled tileset template: `assets/sprites/enemies/Obstacles/Spike/spikes.tsx`. **Embed it in each map before exporting**; this STI version cannot load external tilesets.
- The original `ChatGPT Image Dec 22, 2026, 06_22_08 PM.png` is an enlarged source image. It is preserved; use the 32x32 file for levels.
- The artwork has a transparent top half. Damage covers a **20x12 rectangle** at the bottom of the tile (rows 20–31), inset **6 pixels on each side** to forgive edge grazes. The visible image and tile remain 32x32.
- At the December 22 close, the saved maps have 5 spikes in 1.1 and 3 in 1.2. Placements are level-design choices; consult the current TMX rather than historical sample coordinates.

## Place, move, or remove spikes

1. Open the desired stage's TMX in Tiled. Both 1.1 and 1.2 include the `spikes` tileset; see [the shared library](TILED_ASSET_LIBRARY.md).
2. Select the **obstacles** tile layer and the **spikes** tileset.
3. Paint the spike tile with the stamp brush. Place its 32x32 cell directly above a floor tile: the base of the spikes meets the floor at the bottom of that cell. Use upright spikes; vertical flips and rotations are disabled in the tileset.
4. Paint more cells to add hazards, or erase cells to remove them. No named spawn points or separate collision rectangles are needed.
5. Save and export to the matching Lua map. In **Edit > Preferences > General**, enable Repeat last export on save, Embed tilesets and Detach templates. The game reads the `.lua`, not the `.tmx`.
6. Press **R** in the running game to reload the map. This reloads the map while preserving remaining lives, retries and inventory.

Keep obstacles on their own tile layer, without the `collidable = true` property. The ground layer is solid terrain; spikes are a harmful overlap area rather than a solid block.

## Reuse in another level

Add the existing `spikes.tsx` tileset to your new Tiled map, then use **Embed Tileset** in the Tilesets panel before saving/exporting. Create an `obstacles` tile layer and paint spikes. The `hazard = spike` property is already on the tile. Recognition uses that property, so changing the tileset's GID or the layer's name does not require code changes. The current level already has the spikes tileset embedded.

If the game reports **STI does not support external Tilesets**, ensure every Lua export embeds the tilesets. Embed them in the TMX, as the current stages do, or enable Embed tilesets when exporting reusable external tilesets. A one-off Lua repair is lost if the next export still contains external references.

The map must be a finite orthogonal map with 32x32 tiles, matching the existing game. `STAGES` in `main.lua` currently registers 1.1–1.4; C continues to the next registered stage. Spike tiles can be added to any level using the same embedded tileset workflow.

## Behavior and implementation

STI draws the painted tiles. `Tilemap.getHazards` reads visible tile layers and creates damage boxes for tiles whose `hazard` property is `spike`, including layer offsets. The game checks player overlap after movement, just as it does for enemies.

Contact costs exactly one life. With lives remaining, the death overlay lasts two seconds, then the player and enemies return to their spawn positions. At zero lives with retries remaining, the game waits for R to retry with three lives or Q to end the run. Final loss/Q shows Game Over for three seconds, clears inventory and returns to stage selection. See [run rules](../Systems/LIVES_AND_RETRIES.md). These delays also apply to enemies and pits. Spikes remain at their map positions. Stage completion still wins a same-frame tie with a hazard.

## Validation

Run from the game folder:

```powershell
& 'C:\Program Files\LOVE\lovec.exe' . --test=spikes
```

At session close: **45/45 spike checks**, **558/558 overall in 18 suites**. Coverage includes final 20x12 bounds, safe edge grazes, transparency, placement, life loss, recovery and rendering. See [the full test guide](../../src/selftest/TESTING.md).
