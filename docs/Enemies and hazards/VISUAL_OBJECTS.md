# Visual enemies and hazards in Tiled

**Boss template:** `mask_dude.tx` is available on **spawn** for the optional
five-hit castle boss. One is already placed near the end of 1.4. See
[MASK_DUDE.md](MASK_DUDE.md).

**New item:** `cherry.tx` is also available in `visual_templates`. Place it on
**spawn** for the rock power-up. See [CHERRY_POWERUP.md](../Systems/CHERRY_POWERUP.md).

Session 2, December 27, 2026: image objects are the default for NEW placements.
The user will review this workflow before deciding whether to migrate existing
levels. All eight TMX/Lua files for 1.1–1.4 remain unchanged, as do the old templates.

## Review it first

1. Open/reopen [Platformer SMB.tiled-project](../../Platformer%20SMB.tiled-project) in Tiled.
2. Open [visual_objects_preview.tmx](../../assets/maps/visual_objects_preview.tmx).
3. In Project, expand **visual_templates**, the first project folder.
4. Select **spawn** to drag in `dude_monster.tx`, `owlet_monster.tx`, or `player_spawn.tx`.
5. Select **hazards** for `moving_platform.tx`, `crumbling_platform.tx`,
   `falling_crusher.tx`, `fire_bar.tx`, or `lava.tx`.
6. Move/select the pictures with **Select Objects**, and edit behavior settings
   in Properties as before. Keep one player start per normal level.

Use the review map to experiment before changing an accepted stage. It is not
registered in the stage selector. The labelled old point in the middle shows
that both placement formats can coexist in one map.

![Tiled rendering of the review map](../../Tests%20Results/visual_objects_editor_preview.png)

These are still objects on object layers. Do not paint preview tiles on ground
or obstacles; spikes and cave terrain continue to use ordinary tile painting.
The template supplies the exact name, image, defaults and `editor_preview=true`.
Keep that name and property intact. Raw PNG files alone do not create behavior.

## Placement and properties

Our visual tilesets use **bottom-left alignment**. Position the image where you
want to see the entity; the loader converts that position to its gameplay anchor.

| Picture | Native size | What to align |
| --- | --- | --- |
| Player / Dude / Owlet | 32×32 | Bottom of image frame on the floor |
| Moving / crumbling deck | 64×16 | Top surface where the player should stand |
| Crusher | 64×64 | Raised block where its downward travel starts |
| Fire bar | 128×32 | Pivot is 16px from image left and top |
| Lava | 64×32 initially | Top surface at the dangerous boundary; resize to fill a gap |

For a floor at Y=288, a visual player/enemy object's **Y is 288**. The runtime
spawn is Y=256. Legacy point markers still use Y=256. Do not copy point Y values
directly onto image objects. X/Y displayed by Tiled refer to the bottom-left of
the image frame, including transparent pixels.

Keep images at their native size and Rotation=0, except lava which supports
resizing. Use `distance`/`speed` for moving platforms, warning/drop/return settings
for crushers, crumble/respawn delays for crumbling decks, and `length`/`angle`/
`speed`/`direction` for fire bars. The loader explains invalid transforms rather
than allowing artwork and fixed-size physics to disagree.

The fire-bar picture is a **static six-ball, right-facing preview**. Editing its
length or angle changes gameplay, not the preview picture. Travel paths,
activation ranges and crumble states are not animated in Tiled. Lava still
requires the map property `theme=castle` for runtime drawing/damage.

## Saving and compatibility

Save the TMX and export its matching Lua with **Embed tilesets** and **Detach
templates** enabled. Those export options resolve external resources without
changing the editable source. [Tiled export preferences](https://doc.mapeditor.org/en/stable/manual/preferences/#export-options).
Press R to reload an already registered stage; relaunch once for the loader code
change. The new-stage starter now uses the visual player template.

The old `assets/editor/templates/` files stay intact because existing levels
reference them. Updating those files in place could change old maps before the
user reviews the new workflow. New defaults live in `assets/editor/visual_templates/`.
Migration remains pending the user's review.

The loader converts preview objects before STI builds its batches, so editor
images do not remain as stationary copies behind moving entities, and do not
create extra terrain collision. Existing point and rectangle readers still work.

## Verification and maintenance

The review TMX was exported using actual Tiled 1.12.2. **503/503 checks passed in
11 suites**, including **73/73 visual-object checks** for anchors, mixed formats,
resized lava, template exports, entity creation and removal of preview batches.
These checks do not replace the user's review of placement ergonomics.

```powershell
& 'C:\Program Files\LOVE\lovec.exe' . --test=visual_objects,tilemap,asset_library,enemy,owlet,firebar,moving_platform,crusher,crumbling_platform,platform_entry,levels
```

Previews come from existing sprite frames and the actual procedural hazard draw
methods. Regenerate PNGs after changing their game art:

```powershell
& 'C:\Program Files\LOVE\lovec.exe' . --export-editor-previews
```

`tools/build_visual_templates.py` rebuilds the visual XML resources/review map
using Python's standard library. It never rewrites levels 1.1–1.4. Re-export
the review map after rebuilding it:

```powershell
& 'C:\Program Files\Tiled\tiled.exe' --new-instance --embed-tilesets --detach-templates --export-map lua assets/maps/visual_objects_preview.tmx assets/maps/visual_objects_preview.lua
```
