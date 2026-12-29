# Automated selftests

The project now has **35 suites**, including HUD and level-loader extraction
tests. Latest full run: **1812/1812**, stderr empty, in
`Tests Results/level_loader_full_stdout.txt`. Six stage/practice renders match
the pre-loader baseline. User accepted both extractions, including Tiled edits
reloaded with R and conversations. Fresh pre-merge run also passed 1812/1812
in 35 suites (Tests Results/refactor_merge_preflight_stdout.txt).
Earlier verification below is historical.

Prior to extraction there were 33 suites, including `parasite_dude`, `narrator` and
`world1_narration`. Latest full run with accepted conversations/HUD: **1559/1559**,
including 78 World 1 checks; stderr empty. Report:
`Tests Results/narrator_accepted_full_stdout.txt`. Optional dialogue removals
explain the change from the first 1565 run; earlier results are historical.
See [Parasite Dude](../../docs/PARASITE_DUDE.md) and
[narrator](../../docs/NARRATOR.md) for focused commands and preview options.

At Session 2 close: last full run **1355/1355 in 30 suites**, before the final
cherry pickup refinement. Latest affected checks after it: **225/225** in
powerups (98) and retries (127). No new full/game run was performed for this
documentation closeout. The user accepts the 1.4 boss and cherry/lives/continues
behavior separately from this test evidence. [Closing summary](../../docs/SESSION_2026-12-27.md).

Run commands from the game folder. Tests execute through LÖVE, including its graphics context.

## Commands

All suites:

~~~powershell
& 'C:\Program Files\LOVE\lovec.exe' . --test=level_loader,hud,world1_narration,narrator,parasite_dude,retries,mask_dude,powerups,input,animation,player,tilemap,bump,camera,full,enemy,owlet,enemy_activation,gameplay,contact,spikes,display,firebar,levels,asset_library,moving_platform,stage_select,music,crusher,crumbling_platform,level_1_3,platform_entry,castle,pause,visual_objects
~~~

Selected suites:

~~~powershell
& 'C:\Program Files\LOVE\lovec.exe' . --test=levels,stage_select
& 'C:\Program Files\LOVE\lovec.exe' . --test=firebar,levels,asset_library
~~~

`--test=full`, `--test` and `--selftest` run **only the core integration suite named full**, not the complete list.

Direct gameplay launch (bypasses the selector):

~~~powershell
& 'C:\Program Files\LOVE\lovec.exe' . --level=1.2
~~~

## Suite inventory

All 35 suites are listed in the complete command above. Report counts vary with
map edits and feature changes; do not add separately dated reports into a claimed
fresh full run. At close the latest affected counts are powerups **98** and retries
**127**. Mask Dude has **81** checks including five-hit damage and rendered bars.

| Suite | Test module |
| --- | --- |
| level_loader | [test_level_loader.lua](test_level_loader.lua) |
| hud | [test_hud.lua](test_hud.lua) |
| world1_narration | [test_world1_narration.lua](test_world1_narration.lua) |
| narrator | [test_narrator.lua](test_narrator.lua) |
| parasite_dude | [test_parasite_dude.lua](test_parasite_dude.lua) |
| retries | [test_retries.lua](test_retries.lua) |
| mask_dude | [test_mask_dude.lua](test_mask_dude.lua) |
| powerups | [test_powerups.lua](test_powerups.lua) |
| input | [test_input.lua](test_input.lua) |
| animation | [test_animation.lua](test_animation.lua) |
| player | [test_player.lua](test_player.lua) |
| tilemap | [test_tilemap.lua](test_tilemap.lua) |
| bump | [test_bump.lua](test_bump.lua) |
| camera | [test_camera.lua](test_camera.lua) |
| full | [test_full.lua](test_full.lua) |
| enemy | [test_enemy.lua](test_enemy.lua) |
| owlet | [test_owlet.lua](test_owlet.lua) |
| enemy_activation | [test_enemy_activation.lua](test_enemy_activation.lua) |
| gameplay | [test_gameplay.lua](test_gameplay.lua) |
| contact | [test_contact.lua](test_contact.lua) |
| spikes | [test_spikes.lua](test_spikes.lua) |
| display | [test_display.lua](test_display.lua) |
| firebar | [test_firebar.lua](test_firebar.lua) |
| levels | [test_levels.lua](test_levels.lua) |
| asset_library | [test_asset_library.lua](test_asset_library.lua) |
| moving_platform | [test_moving_platform.lua](test_moving_platform.lua) |
| stage_select | [test_stage_select.lua](test_stage_select.lua) |
| music | [test_music.lua](test_music.lua) |
| crusher | [test_crusher.lua](test_crusher.lua) |
| crumbling_platform | [test_crumbling_platform.lua](test_crumbling_platform.lua) |
| level_1_3 | [test_level_1_3.lua](test_level_1_3.lua) |
| platform_entry | [test_platform_entry.lua](test_platform_entry.lua) |
| castle | [test_castle.lua](test_castle.lua) |
| pause | [test_pause.lua](test_pause.lua) |
| visual_objects | [test_visual_objects.lua](test_visual_objects.lua) |

## Output and failures

`runner.lua` resolves `love.filesystem.getSource() .. "/Tests Results"` and writes `selftest_<suite>.txt` there. Reports contain PASS/FAIL lines and a SUMMARY. The dispatcher returns 0 if all requested suites pass and 1 if any fails or cannot load.

Initialization failures are recorded in `selftest_load.txt`. Historical reports can remain after later successful runs; check the requested suites and timestamps.

The gameplay unit test supplies sample timer values to reusable rules. Actual game defaults are **2-second respawn and 3-second game over**, checked by integration tests. Quit uses 3 seconds.

## Tiled export fixture

The editable fixture is [asset_library.tmx](fixtures/asset_library.tmx), with external tilesets and reusable Point templates. Regenerate the committed Lua-format fixture with Tiled using **Embed tilesets** and **Detach templates**. From the game folder, CLI arguments are:

~~~text
--embed-tilesets --detach-templates --export-map lua src/selftest/fixtures/asset_library.tmx src/selftest/fixtures/asset_library.lua
~~~

On Windows, wait for the Tiled process to finish before running LÖVE; an asynchronous GUI launch can leave the old export in place.

## Render previews

Selected suites including levels, moving_platform, stage_select, mask_dude, powerups and retries accept `--preview` and write PNG snapshots under `Tests Results/`. The display suite checks 1280×720 output and nearest-neighbor samples at 2.5×, with a 512×288 internal canvas.

~~~powershell
& 'C:\Program Files\LOVE\lovec.exe' . --test=moving_platform --preview
~~~

Previews are generated artifacts, not sprite assets or proof that every route is playable. They may predate later Tiled edits.

## Adding tests

Add `test_<name>.lua` exposing `run(args)`, use `Runner.checks(name)`, and return `checks:summary()`. The dispatcher discovers a requested suite by name; add it explicitly to the complete command and update this inventory.

Use real bump worlds for collision changes, the real game loop for life/level behavior, and actual Tiled exports for template compatibility. Reproduce bugs before changing implementation, then verify the regression and affected suites. Restore temporary input/game state so suites can run together.

Automated checks do not measure full code coverage or replace complete manual playthroughs. Historical testing notes are preserved in [the documentation archive](../../docs/archive/README.md).
## Visual object placement (Session 2, December 27)

Run `lovec . --test=visual_objects` for 73 checks against the actual Tiled-exported
review map. Focused compatibility validation: 503/503 across visual_objects,
tilemap, asset_library, enemy, owlet, firebar, moving_platform, crusher,
crumbling_platform, platform_entry and levels. This is not a new full-suite run.
See [visual placement guide](../../docs/VISUAL_OBJECTS.md). Existing point placements were not migrated; original template files are preserved.
The later approved castle addition placed one new visual Mask Dude without replacing existing objects.
