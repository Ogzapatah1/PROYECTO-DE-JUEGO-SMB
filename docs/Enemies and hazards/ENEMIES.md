# Enemies in Tiled

**Mask Dude added:** optional 1.4 boss with 5HP and safe chase hops every 2s.
Use `visual_templates/mask_dude.tx` on spawn. See [MASK_DUDE.md](MASK_DUDE.md).
The one-hit defeat rule below applies to Dude/Owlet; Mask Dude takes five rocks.

**Session 2 update:** place NEW enemies using image templates in
`assets/editor/visual_templates/`; the Point instructions below describe existing
legacy placements. One cherry-powered rock now defeats either enemy and plays
its existing death animation. Defeated enemies stop causing damage immediately.
See [CHERRY_POWERUP.md](../Systems/CHERRY_POWERUP.md) and [VISUAL_OBJECTS.md](VISUAL_OBJECTS.md).

**Session 3 close:** 2.1 and its first mutation, Parasite Dude, are finished.
Parasite Dude takes five rocks, walks/chases without jumps and fades on death;
use `visual_templates/parasite_dude.tx`. See [PARASITE_DUDE.md](PARASITE_DUDE.md).
Next: mutated Owlet for 2.2, normal 2.3 and second-mutation Dude boss for 2.4.
Future behavior/art remains to be designed; see [the art plan](../Art/ANIMATION_LEARNING_PLAN.md).

The Point-placement instructions below describe legacy objects; new instances use visual templates. Current enemy types are Dude, Owlet and Mask Dude.

Both enemy types are placed as **Point objects** on the `spawn` object layer.

For selection without typing point names, open `Platformer SMB.tiled-project` and drag `dude_monster.tx` or `owlet_monster.tx` from `assets/editor/templates` in the Project panel onto the `spawn` layer of either stage. Enable **Detach templates** when exporting Lua. See `TILED_ASSET_LIBRARY.md` for the shared palette and future stages.

| Enemy | Exact point name | Behavior |
| --- | --- | --- |
| Dude Monster | `dude_monster_spawn` | Patrols and chases, avoiding platform edges |
| Owlet Monster | `owlet_monster_spawn` | Same patrol and chase, but walks off platform edges |

## Place an Owlet

1. Open `assets/maps/level_1_1.tmx` in Tiled. Reopen the map if it was already open when the code/map update was made.
2. Select **spawn** in the Layers panel. This is an object layer, unlike the painted `obstacles` tile layer used for spikes.
3. Use **Insert Point** and place a point named exactly **`owlet_monster_spawn`**. Alternatively, duplicate an existing enemy point and change its Name in the Properties panel.
4. The point marks the **top-left of a 32x32 enemy box**. For a platform surface at `y = 288`, set the point's Y to `256`. Start clear of terrain, with the full width over the platform; Owlet can walk off it afterward.
5. Save the `.tmx` and export it to `assets/maps/level_1_1.lua`. Enable **Edit > Preferences > General > Repeat last export on save** to repeat that export with Ctrl+S. Also enable **Embed tilesets** under Export Options for this STI loader.
6. Relaunch the game after installing the new code. For subsequent map edits, press **R** in the game to reload the map.

The initial example was at `(896, 256)`. The user's edited map now has two Owlet points at `(754.667, 90)` and `(1746.67, 278)`. Move, duplicate, rename, or remove points to design encounters.

## Shared rules

- Both start patrolling left at 30 px/s; chase at 45 px/s within 128 px, returning to patrol beyond 176 px.
- Both use idle/walk/run sprite strips, gravity, solid terrain collision, and a 20x24 player-contact box inside their 32x32 terrain box.
- Both turn around at walls during patrol. Owlet ignores missing ground; it can fall or land on a lower platform. It does not fly or jump.
- Owlets wait at their spawn points until their horizontal bounds first enter the camera view. This prevents them from falling away before the player reaches the encounter. Once activated, they keep moving even offscreen. Death/respawn, map reload, and repeat-level reset this activation. Dude Monster retains its existing immediate activity.
- Player contact costs one life, with the shared 2-second respawn or 3-second game-over delay. Reaching the finish retains priority over enemy contact in the same frame.
- Enemies that fall below the map are removed from the active list and collision world. Their fall does not cost the player a life. Player respawn, map reload, or repeat-level restores both types at their Tiled points.

## Code and tests

`src/ai/owlet_monster.lua` reuses Dude's patrol/chase decisions while allowing movement over gaps. `src/entities/enemy.lua` selects the type's sprites and behavior, and keeps the shared movement/collision logic. `Tilemap.getEnemySpawns` reads both point names in object order. Existing calls to `Enemy.new(x, y, world)` still create a Dude Monster.

Run the enemy-related suites from the game folder:

```powershell
& 'C:\Program Files\LOVE\lovec.exe' . --test=enemy,owlet,enemy_activation,contact
```

The `owlet` suite checks walking off left/right edges in patrol/chase, gravity, wall response, typed Tiled points, contact death, respawn, fallen-enemy removal, reload, and rendering alongside Dude Monster.

The `enemy_activation` suite reproduces waiting at the start for ten seconds, checks that both offscreen Owlets still exist at their spawn points, and verifies movement starts when the player approaches and continues after the camera moves away. Before the fix, both Owlets fell out of the map within about 6–7 seconds.

At session close, 1.1 has **2 Dude Monsters and 2 Owlets**; 1.2 can use the same templates. Counts/positions are map choices. Closing validation: **558/558 across 18 suites**; see [the full test guide](../../src/selftest/TESTING.md).
