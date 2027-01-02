# Parasite Dude and finished level 2.1

The user selected the parasite concept and supplied a PixelLab PNG/JSON ZIP.
Level **2.1 is finished and accepted** at Session 3 close. It began as a test
and now starts the game's mutation story, superseding the previous 2.2 onset.
Next: mutated Owlet in 2.2, normal 2.3, second-mutation Dude boss in castle 2.4.
See [the current story plan](../Levels/WORLD_2_AND_STORY.md).

## Play

Choose **2.1** (first card in the second selector row), or launch:

```powershell
& 'C:\Program Files\LOVE\lovec.exe' . --level=2.1
```

The user modified and accepted the 112×11 (3584px-wide) map and animations.
The current TMX/Lua files own all encounter positions, platforms and counts;
the original starter placement at (1792,240) is no longer authoritative.
Parasite Dude waits for camera entry,
walks at 30px/s while patrolling, chases at 45px/s, avoids cliffs and **never
jumps**. Familiar Dude/Owlet enemies, spikes, a fire bar, a moving platform,
a crusher and the user's platforms provide comparison encounters. Five cherries
are available, including several before the mutant. C throws while powered;
A activates a stored cherry. R reloads without refilling the run budget.

Parasite Dude takes **five rock hits** and shows five health segments. Hits
briefly tint the held pose without knockback. The fifth hit removes collision
and contact damage immediately, holds the final pose and fades out using Mask
Dude's 0.79s death timeline (last 0.3s fades). It is then removed from the stage.
Reload and death/respawn restore it with five HP. Defeating it is optional for
reaching the stage exit. Continue from 1.4 now opens 2.1; Continue after 2.1
reaches the current end of available stages.

## Imported artwork

Original PNG/JSON and unmodified 64px strips are preserved in
`art/imports/parasitic_dude_pixellab/`. Despite the earlier 56px UI, this export
uses **64×64 cells**, 384×192 overall: rotations, six east walking frames,
six east running frames. No FPS is present in the JSON.

Runtime art is in `assets/sprites/enemies/Parasite Dude/`: `Idle.png` (48×48),
`Walk.png` and `Run.png` (each 288×48, six frames). These are lossless crops,
not scaled images: remove eight columns of left padding and vertically align
each frame so the lowest opaque pixel is row 46. The east rotation supplies
the single idle pose. All visible artwork fits within the cropped frames.
Walk uses 0.12s/frame and run 0.08s/frame; these are initial game settings.
Left motion mirrors the right-facing artwork.

The visible creature is about 35×40–42px inside each 48px frame, substantially
larger than the original Dude's artwork. Terrain collision is **40×48**;
contact damage uses an inset **28×40** box. Drawing offsets the frame down 1px
so the aligned feet meet the floor. The transparent canvas is not the damage
box. No new attack, hit or death animation was generated: hit/death deliberately
hold the idle pose with tint/fade feedback until dedicated art is supplied.

## Editing and verification

Edit `assets/maps/level_2_1.tmx` in Tiled. Use the new visual template
`assets/editor/visual_templates/parasite_dude.tx` on the spawn layer. Export the
matching Lua map with embedded tilesets and detached templates. Existing World 1
maps are left untouched. `tools/build_level_2_1.ps1` rebuilds the initial test
layout; **do not run it over later manual edits**.

```powershell
& 'C:\Program Files\LOVE\lovec.exe' . --test=parasite_dude,mask_dude,levels,stage_select --preview
```

`parasite_dude` checks real rock collisions, five hits, no chase hops, cliff
avoidance, fade/removal, pause, reload/respawn, the actual exported map and menu
access. It can write `Tests Results/parasite_dude_preview.png`. Automated
verification does not replace the user's playtest and animation-speed review.

Initial implementation run: **1432/1432 across 31 suites**. Later narrator
full run: **1473/1473 across 32 suites**, before the second-wave addition.
Latest affected run afterward: **229/229 across four suites**, including 69
Parasite Dude checks. These are distinct runs; see [results](../../Tests%20Results/README.md).
The generated encounter render was inspected. No fresh game tests at closeout.
