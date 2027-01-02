# Mask Dude — optional castle boss

**Session 2 close — user acceptance:** The user confirmed being happy with Mask Dude, the end monster of 1.4. Its 2s hops, 5HP, five-segment bar and optional defeat rule are accepted baselines.

Implemented in Session 2. One Mask Dude is placed near the end of **1.4**, before
the final staircase: world top-left **(3712,256)**, visual Tiled object **(3712,288)**.
The castle's existing terrain, spikes, hazards and other objects were preserved.
Levels 1.1–1.3 were left unchanged.

## Behavior

- Same patrol/chase decisions and speeds as Dude Monster: 30px/s patrol,
  45px/s chase; chase begins within 128px and ends beyond 176px.
- Original **32×32 size** and the same forgiving 20×24 contact damage box.
- Waits at spawn until first entering the camera's horizontal view, then remains
  active. This keeps the intended boss encounter near its authored placement.
- During chase, attempts a hop about every **2 seconds**. A hop requires ground
  contact, continuous permanent support along its path, and enough clearance.
- Hop impulse is 230px/s upward, using the shared 700px/s² gravity: about 38px
  high and 30px forward on a clear platform. Direction stays fixed during the hop.
- No deliberate gap crossing, double jump or wall jump. A gap, low ceiling,
  wall or moving/crumbling landing surface rejects the hop. It waits at unsafe
  edges. Physics uses steps no longer than 1/120s for reliable edge sensing.
- Damage is still one lost player life on contact with the living boss.

## Five-hit health

The five red segments above Mask Dude show remaining health. Each rock removes
one segment and disappears. The first four hits trigger a short hit strip, with
no knockback and no invulnerability window that would discard another rock hit.
The fifth hit removes contact damage/collision immediately, plays the Hit strip
as the final reaction, then fades out and removes the boss.

There is no dedicated death sheet in the supplied Mask Dude assets. The existing
Idle (11 frames), Run (12), Jump (1), Fall (1) and Hit (7) sheets are used; Double
Jump and Wall Jump assets are retained but not enabled. Ordinary Dude/Owlet still
take one rock and retain their existing death animation.

**Defeating Mask Dude is optional. Reaching the end still completes stage 1.4.**
Pause freezes its jump, hit and death timers; respawn/reload restores full health
and its original position. Saved cherries carried from prior levels work normally.

## Tiled and playtesting

Relaunch after the code update, then choose 1.4. To launch directly:

```powershell
& 'C:\Program Files\LOVE\lovec.exe' . --level=1.4
```

Reopen the current `level_1_4.tmx` before further editing so an old tab does not
overwrite the new boss placement. In the shared Project panel, choose
**visual_templates/mask_dude.tx** and drag it onto **spawn** to add more instances.
Keep its exact name `mask_dude_spawn`, original size, Rotation=0 and
`editor_preview=true`. The image uses bottom-left alignment like other visual
templates. Save/export with embedded tilesets and detached templates, then R
reloads the stage. Jump interval and hop speed are shared in `src/ai/mask_dude.lua`.

![Castle boss with five health segments](../../Tests%20Results/mask_boss_preview.png)

## Verification

Follow-up verification: **81/81 boss checks**, including five actual rock impacts
and a pixel check counting **five distinct red health-bar segments**. Segments
were enlarged to 6×4 logical pixels with 2px gaps for easier counting. No Tiled
replacement is needed: HP and bar drawing are runtime Lua settings. Close and
relaunch the game after code changes; R reloads stage data, not cached Lua modules.

Latest tuning: **235/235** in `mask_dude`, `powerups` and `castle`, including
**80 boss checks**, confirms the new 2s / 5HP settings. Five-segment render inspected.
The full-run result below predates this tuning.

**1209/1209 checks across 29 suites**, exit 0, including **64/64 Mask Dude checks**.
Coverage includes the two-second chase timer, safe landing, tiny platforms,
cliff/gap avoidance, low ceilings, five actual projectile impacts, no knockback,
death/fade, camera activation, pause/reset, Tiled anchor conversion and completing
the castle with the boss alive. Render inspected. Source-map comparison verified
that only the new boss object and its tileset were added; prior objects/terrain
were preserved. Manual playtesting should assess encounter difficulty.

```powershell
& 'C:\Program Files\LOVE\lovec.exe' . --test=mask_dude --preview
```

`tools/place_mask_boss.py` adds the approved placement only if it is missing;
it leaves an existing boss placement intact. Export the TMX with Tiled afterward.
