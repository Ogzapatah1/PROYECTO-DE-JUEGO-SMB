# Session handoff — Session 2, December 27, 2026

**Latest cherry rule:** pickup with no active power immediately starts 30s.
Pickups during those 30s go into inventory without extending the timer. This
also applies after expiry, death or stage change; saved inventory stays intact.
Removed obsolete first-pickup flag. A still manually consumes stored cherries.
Latest affected checks: **225/225** in powerups (98) and retries (127).

**Latest change: lives and retries.** Inventory survives all deaths/retries.
Three lives initially + two shared retries of three lives = nine lives per run.
Zero lives with allowance remaining: wait for **press r for retry / q to quit**.
R spends one retry and restarts current stage with stock intact; Q ends the run.
Final exhaustion/Q: large white Game Over for 3s, then clear inventory/world and
return to stage select. New run has 3 lives, 2 retries, empty inventory.
Normal/completion R reloads/repeats preserving lives, inventory and retries;
Continue and S/selection also preserve that shared budget. Active power ends on
death/reload. Latest full validation: **1355/1355 in 30 suites**, including 127
retry checks and inspected UI renders. [Guide](../Systems/LIVES_AND_RETRIES.md). Relaunch
the game to use the new code. Next: user playtests the run flow and difficulty.

**Boss follow-up:** verified five-hit defeat using actual projectiles. Enlarged
the five health segments to 6×4px with 2px gaps. **81/81** boss checks pass,
including counting five distinct bars in the rendered image. Existing Tiled
instances need no replacement; close/relaunch for Lua changes (R is map reload).

**Latest boss tuning:** jump attempts every **2 seconds** during chase, **5 rock
hits** to defeat, five-segment health bar. Latest affected checks: **235/235 in
three suites**, including 80 boss checks. Placement and optional-defeat rule remain.

**Latest addition:** Mask Dude is the optional five-hit boss near the end of
castle 1.4, world (3712,256). Patrol/chase like Dude; safe hops approximately every
**2 seconds while chasing**, continuous permanent ground only; no gap crossing,
double/wall jump. Original 32×32 size, five-segment health bar, Hit reaction with
no knockback; fifth rock triggers final reaction/fade. Existing exit condition
unchanged: boss need not die. Camera activation keeps it at the encounter until
seen. Respawn/reload restore 5HP; pause freezes timers. New visual `mask_dude.tx`
on spawn. Reopen castle TMX in Tiled before editing. See [MASK_DUDE.md](../Enemies%20and%20hazards/MASK_DUDE.md).
Latest full run: **1209/1209 in 29 suites**, including **64 Mask Dude checks**.
Only one new boss object/tileset was added to 1.4; prior terrain/objects preserved;
1.1–1.3 unchanged. Next: user playtests boss difficulty and placement.

**Latest feature:** cherry rock power + inventory implemented. First pickup
auto-activates 30s; additional cherries are stored. **A activates a stored cherry
during normal gameplay as well as while paused** (user clarification). C throws
straight rocks, one per press; one hit defeats Dude/Owlet with death animation.
Tab shows inventory with cherry icon/count. `rocks: Ns` is beneath `lives:`.
Stored cherries now carry between levels (Continue and selection after completion),
so they can accumulate for the castle. Pickups activate when power is inactive;
otherwise they enter inventory. Active power resets between stages/death/reload, while
inventory survives until final Game Over/Q completes. Map pickups reset.
Fresh launches start empty.
New visual `cherry.tx` goes on spawn. Existing stages remain unchanged.
Try **Play Rock Practice.cmd** or `lovec . --powerup-demo`; the separate
`powerup_demo.tmx` is editable in Tiled. See [CHERRY_POWERUP.md](../Systems/CHERRY_POWERUP.md).
Previous full validation: **1126/1126 in 28 suites**, including 74 power-up checks.
After inventory carry-over: **250/250 in powerups, levels and stage_select**,
including 92 power-up checks covering accumulation through 1.1–1.4 and A use in
the castle. The current normal-map pickup assertion follows the user's Tiled
edits rather than assuming no cherries have been placed.
Three stale castle count assertions were changed to feature-presence checks
to accommodate the user's earlier map edits without changing the map.

**Next:** user playtests the practice map and tunes throwing/pickup feel, then
places cherries in their chosen levels. Migration of existing point objects is
still pending user review; do not automatically migrate them.

**Display update:** window scale is now 2.5×, **1280×720**, to fit both screens.
Logical view stays 512×288 and camera stays at world scale 1. Nearest filtering
preserves hard pixel edges, with alternating 2/3-pixel widths at fractional scale.
Relaunch to apply the new window size.

**HUD update:** remaining lives appear once as `lives: N` at the top right.
Position, velocity, grounded/animation/stage, controls and camera diagnostics
remain at the top left in a 12px font, doubled from the initial 6px version
after the user found it unreadable. Line spacing increased accordingly.
The life counter stays at 12px. Font state is restored before menus/overlays.
Display, level-flow and pause checks passed 164/164; pause render inspected.
Relaunch the game for this code change.

**Current task:** image-based Tiled placement is implemented for new enemies,
hazards and player starts. **Next: the user reviews the visual templates and
review map. Migration of levels 1.1–1.4 is NOT authorized yet.** All eight existing
level files and legacy templates were preserved unchanged. New resources live
in `assets/editor/visual_templates/`; the project exposes that folder first.
See [VISUAL_OBJECTS.md](../Enemies%20and%20hazards/VISUAL_OBJECTS.md) for review instructions, limitations,
and the separate `visual_objects_preview.tmx` map. The new-stage starter uses a
visual player start. Old point objects remain supported.

Validation: 503/503 in 11 focused suites, including 73 visual-object checks and
real Tiled export/render. User review remains pending. After this detour, the
animation/enemy learning direction below remains the broader plan.

## Previous session handoff — December 23, 2026

**Session closed December 23, 2026. The user is happy with castle level 1.4.**
Next priority: **more complex enemies**, starting with animation learning in
**Pixelorama and PixelLab**. Start with [ANIMATION_LEARNING_PLAN.md](../Art/ANIMATION_LEARNING_PLAN.md).
Last recorded full validation: **978/978 in 26 suites**, before later user map edits.

Start here next time, then read [README](../../README.md) and [the December 23 summary](../Sessions/SESSION_2026-12-23.md). Earlier details remain in [the December 22 summary](../Sessions/SESSION_2026-12-22.md). Feature guides document current mechanics; the user's new priority is the animation/enemy workflow.

## Current position

The first crumbling bridge's walk-on entry bug is fixed. A fractional hazards-layer
offset put its surface about 1.33px above the floor; one-way collision now permits
a 2px step-up and never blocks on a deck's side/corner. Map placements and crumble
timings were preserved. Relaunch for the code fix; test walking/running in either
direction. Platforms still collapse after their configured delay.

Three music tracks are wired in: **Stage Selection Theme.mp3** on the selector,
**Main Theme.mp3** in regular levels, and **Castle Theme Loop.mp3** in 1.4 and
future castle stages (`.4` or `isCastle = true`). Direct launches use the correct
track too. S restores selector music. Reload/respawn keeps the current track;
Continue switches tracks when the next stage category differs.
Paths and volume (0.5) live in `src/audio/config.lua`; missing audio is optional.
Listen-test volume and loop seams. See [AUDIO.md](../Systems/AUDIO.md).

We have a working four-stage LÖVE2D platformer. **The user is happy with 1.1, 1.2 and castle 1.4.** Keep these as satisfactory baselines. The user edited 1.3 and 1.4 during the session; do not replace those layouts with the original starter examples. A more complex enemy has not yet been selected or implemented.

| Stage | Saved size | Saved entities/hazards |
| --- | --- | --- |
| 1.1 | 80×11 tiles, 2560×352 px | 2 Dude, 2 Owlet, 5 spikes |
| 1.2 | 160×11 tiles, 5120×352 px | 13 fire bars, 2 moving platforms, 3 spikes |
| 1.3 | 150×11 tiles, 4800×352 px (user-edited) | Current TMX includes enemies, 3 crushers and 14 crumbling decks |
| 1.4 | 128×11 tiles, 4096×352 px | User-edited castle; accepted by the user; consult TMX for current encounters |

These are closeout snapshots, not required counts. The user edited encounters
and dimensions during the session. Earlier sample coordinates and original
starter counts are not fixed requirements.

## Final gameplay rules

- **Tab** toggles pause/resume during gameplay. White PAUSED text is centered on
  screen; the world and hazard timers freeze. Resume keeps position/lives and
  absorbs held jump input. Other shortcuts are ignored while paused; music continues.
- On level completion, **S** returns immediately to the stage selector with the completed level highlighted. Choosing a stage starts it fresh with three lives. Continue/Repeat/Quit remain available.
- Gameplay controls: **Z runs**, **X jumps** (hold X for a higher jump), arrows move. The selector still accepts Z/X/C to start.
- Internal view: **512×288**, displayed at **1024×576** with crisp 2× scaling; camera world zoom 1×.
- Three starting lives. Pits, enemies, spikes, fireballs, crushers and lava use the shared one-life-loss flow.
- **2 seconds** to respawn; **3 seconds** after game over, restoring three lives on the same stage.
- **C** continues 1.1 → 1.2 → 1.3 → 1.4 with remaining lives. **R** reloads/repeats the current stage with three lives; **F** exits from the completion screen. After 1.4, C shows no more stages.
- F/ending and final no-more-stages messages remain on screen for 3 seconds before quitting; this is separate from the 2/3-second recovery timers.
- Dude avoids cliffs. Owlet walks off them, but waits until first entering the horizontal camera view so it does not disappear before the encounter.
- Spike damage is **20×12**, offset **(6,20)** inside the 32×32 image; the visual art remains in its bottom half.
- Fire bars are Lua-drawn: 32×32 solid pivot, 16×16 balls, circular damage radius 6, with rotation-sweep checks.
- Wooden moving platforms are Lua-drawn **64×16**, move right from their initial X and back left, carry Pink, allow walking/jumping and one-way landing, and respect walls.
- Respawn resets mapped enemies, fire-bar angles and platform positions. Completion has priority over same-frame damage.
- Crushers warn when Pink approaches underneath, drop, pause and rise. All contact costs one life; their damage includes fast swept falls. Crumbling decks crack after standing, disappear, then return after a delay when their space is clear. Respawn/reload resets both.

## Tiled entry point

Open [Platformer SMB.tiled-project](../../Platformer%20SMB.tiled-project) in the game root, then the appropriate TMX. All four stages have `ground`, `obstacles`, `spawn`, `hazards`. Start with [TILED_GUIDE.md](../Levels/TILED_GUIDE.md) for step-by-step help.

- Paint `cave` on `ground` and `spikes` on `obstacles`.
- Drag Dude/Owlet Point templates onto `spawn`.
- Drag `fire_bar.tx` or `moving_platform.tx` onto `hazards`.
- Drag `falling_crusher.tx` or `crumbling_platform.tx` onto `hazards`; crusher Points mark top-middle, while deck Points mark top-left. The user will reposition existing crusher Points manually. Edit the placed instance's timings/speeds in Tiled. See [the guide](../Enemies%20and%20hazards/CRUSHERS_AND_CRUMBLING.md).
- Enemy/player points are top-left anchors; fire-bar points are pivot centers; moving-platform points are top-left deck anchors.
- Change fire-bar length/speed/direction/angle or platform speed/distance **on the placed Tiled instance**. Lua supplies shared defaults.
- In **Edit → Preferences → General**: Repeat last export on save, Embed tilesets, Detach templates.
- Save the TMX and export its matching Lua; R reloads the current stage. Relaunch for code changes.
- New stages start from `assets/maps/stage_template.tmx`, then Save As/export and register in `STAGES`.
- Map resizing extends camera/finish bounds automatically, but the added ground must be painted manually.

See [asset library](../Levels/TILED_ASSET_LIBRARY.md), [fire bars](../Levels/FIREBARS.md) and [platforms](../Levels/MOVING_PLATFORMS.md).

## Validation at close

Last complete implementation run: **978/978 PASS in 26 suites, exit 0**, including
pause, castle music routing, selector and hazard checks. Subsequent user edits
to 1.4 were saved after those reports; this result is not a fresh validation of
the final edited map. No game tests were rerun for the documentation-only closeout.
Some live-map test assumptions may need review when encounter design changes.

~~~powershell
& 'C:\Program Files\LOVE\lovec.exe' . --test=input,animation,player,tilemap,bump,camera,full,enemy,owlet,enemy_activation,gameplay,contact,spikes,display,firebar,levels,asset_library,moving_platform,stage_select,music,crusher,crumbling_platform,level_1_3,platform_entry,castle,pause
~~~

Run from the game folder. Direct stage launch: `lovec . --level=1.2`. Reports: `Tests Results/`. `--test=full` runs one suite only. Automated render previews exist for 1.2 and the moving platform; those are snapshots, not current map documentation.

## Next session

1. Inspect the user's Pixelorama/PixelLab setup and start a small animation exercise from [the learning plan](../Art/ANIMATION_LEARNING_PLAN.md).
2. Learn frame/layer editing, timing, alignment and looping; explore PixelLab assistance with manual review of consistency.
3. Export a transparent horizontal strip compatible with the current animation loader.
4. Choose one more complex enemy with the user, then define its behavior, readable cues, required states and Tiled test encounter.

Castle 1.4 is accepted; further tuning is optional rather than the next required
task. No particular new enemy, new animation or tool installation is claimed.
Other backlog: 1.3 tuning as needed, sound effects, HUD/score/collectibles and
SceneManager. Swinging ball and lava jet remain unselected concepts.

## Worktree and documentation

The work is local/uncommitted. Many new source, template, map and guide files are untracked; review them before a future commit. The worktree also contains removed unused zombie-pack files: preserve the user's asset choices and do not automatically restore unrelated files.

Current docs were consolidated at close; old accumulated handoffs were preserved in [the documentation archive](README.md). Historical test totals in the decision log describe their original milestones, not today's status.
