# Automated selftests

**Latest full run: 1355/1355 across 30 suites**, exit 0. New `retries` suite
has 127 checks, including the full nine-death run, shared retry allowance,
preserved inventory, R map reload, R/Q choice, held keys, white Game Over render
and delayed return to selector. `lovec . --test=retries --preview` captures both
screens. Old auto-refill assumptions in hazard/level tests now use explicit R.
See [run rules](../Systems/LIVES_AND_RETRIES.md).

**Latest full run:** **1209/1209 across 29 suites**, exit 0, including 64 Mask Dude
checks. `lovec . --test=mask_dude --preview` checks three-hit damage, jumps around
3s, cliffs/low ceilings/tiny platforms, actual castle placement, reset/pause and
exit completion with boss alive. See [boss guide](../Enemies%20and%20hazards/MASK_DUDE.md).

**Latest full run, Session 2, December 27:** **1126/1126 across 28 suites**, exit 0.
Includes the new 74-check `powerups` suite, visual objects and 2.5× display.
`lovec . --test=powerups --preview` exercises cherry collection, inventory,
normal-gameplay/paused A activation, C throws, terrain/enemy hits, expiration,
death/reset, real practice-map export and inventory rendering. Three stale
castle assertions now check feature presence instead of editable encounter counts.
See [CHERRY_POWERUP.md](../Systems/CHERRY_POWERUP.md). Older totals below describe
their original milestones.

Latest run, **December 23, 2026**: **978/978 checks passed across 26 suites**, exit code 0. Includes the 3-second exit delay, startup selector and returning to it after either level is completed (110 level-flow checks).

Closeout note: this is the last recorded complete implementation run. The user
saved further 1.4 map edits afterward; no fresh game tests were run for the
documentation-only closeout. Review live-map assumptions when designs change.
See [the dated closing summary](../Sessions/SESSION_2026-12-23.md).

Run commands from the game folder. Tests execute through LÖVE, including its graphics context.

## Commands

All suites:

~~~powershell
& 'C:\Program Files\LOVE\lovec.exe' . --test=input,animation,player,tilemap,bump,camera,full,enemy,owlet,enemy_activation,gameplay,contact,spikes,display,firebar,levels,asset_library,moving_platform,stage_select,music,crusher,crumbling_platform,level_1_3,platform_entry,castle,pause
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

## Suite inventory and latest counts

| Suite | Checks | Main coverage |
| --- | ---: | --- |
| input | 20 | Held/pressed/released actions and input snapshots |
| animation | 13 | States, frame timing, direction and drawing |
| player | 21 | Movement, gravity, landing, jump height |
| tilemap | 34 | Map structure, spawn lookup and bounds |
| bump | 32 | Terrain collision, walls and sliding |
| camera | 22 | Logical viewport, clamping and coordinate conversion |
| full | 21 | Core input/player/map/camera integration |
| enemy | 50 | Dude decisions, cliffs, walls and mapped spawns |
| owlet | 42 | Cliff-blind patrol/chase, contact, removal and respawn |
| enemy_activation | 10 | Owlets wait offscreen until first encounter, then stay active |
| gameplay | 27 | Damage/finish priorities and configurable life-state rules |
| contact | 43 | Real game contact, timing, replay and mixed enemy spawns |
| spikes | 45 | PNG transparency, 20×12 bounds, forgiving edges and life flow |
| display | 23 | 1024×576 output, 512×288 canvas, nearest 2× pixel blocks |
| firebar | 26 | Properties, rotation, circles/sweeps, pivot and drawing |
| levels | 110 | Four-stage continuation/replay, recovery, Tiled values, exit timing and return to selector |
| asset_library | 22 | Shared templates/tilesets exported by Tiled and loaded in another map |
| moving_platform | 43 | Travel, carrying, walking/jumping, one-way top, walls, overlap and reset |
| stage_select | 48 | Four-column navigation, red 1.4/future castle labels, empty slots, start keys and held X |
| music | 87 | Regular/castle/selector switching, future castle rules, three real MP3s, 45s loop duration and cleanup |
| crusher | 51 | Proximity, ceiling-overlap regression, downward/fixed-X motion, floor limits, swept damage, return and reset |
| crumbling_platform | 28 | One-way landing, triggering, collapse, lost support, safe return and reset |
| level_1_3 | 45 | Actual edited map loading plus stable exported hazard fixture, life flow, resets, movement and finish bounds |
| platform_entry | 24 | Walking/running from both ends at 30/60/120 Hz, flat test geometry and actual level with fractional layer offsets |
| castle | 60 | Real 1.4 export, all assets, lava damage/recovery, brick/lava rendering, completion and theme switching |
| pause | 31 | Tab toggle, world/timer freezing, centered white text, overlay removal, held-key handling and state guards |
| **Total** | **978** | **26 suites** |

Counts can change when mapped enemies or hazards change. Some integration tests use the current level design as their fixture; inspect layout assumptions before treating a failure as a runtime regression.

## Output and failures

`runner.lua` resolves `love.filesystem.getSource() .. "/Tests Results"` and writes `selftest_<suite>.txt` there. Reports contain PASS/FAIL lines and a SUMMARY. The dispatcher returns 0 if all requested suites pass and 1 if any fails or cannot load.

Initialization failures are recorded in `selftest_load.txt`. Historical reports can remain after later successful runs; check the requested suites and timestamps.

The gameplay unit test supplies sample timer values to reusable rules. Actual game defaults are **2-second respawn and 3-second game over**, checked by integration tests. Quit uses 3 seconds.

## Tiled export fixture

The editable fixture is [asset_library.tmx](../../src/selftest/fixtures/asset_library.tmx), with external tilesets and reusable Point templates. Regenerate the committed Lua-format fixture with Tiled using **Embed tilesets** and **Detach templates**. From the game folder, CLI arguments are:

~~~text
--embed-tilesets --detach-templates --export-map lua src/selftest/fixtures/asset_library.tmx src/selftest/fixtures/asset_library.lua
~~~

On Windows, wait for the Tiled process to finish before running LÖVE; an asynchronous GUI launch can leave the old export in place.

## Render previews

The `levels`, `moving_platform` and `stage_select` suites accept `--preview` and write PNG snapshots under `Tests Results/`. The `display` suite compares rendered pixels to verify crisp 2× blocks.

~~~powershell
& 'C:\Program Files\LOVE\lovec.exe' . --test=moving_platform --preview
~~~

Previews are generated artifacts, not sprite assets or proof that every route is playable. They may predate later Tiled edits.

## Adding tests

Add `test_<name>.lua` exposing `run(args)`, use `Runner.checks(name)`, and return `checks:summary()`. The dispatcher discovers a requested suite by name; add it explicitly to the complete command and update this inventory.

Use real bump worlds for collision changes, the real game loop for life/level behavior, and actual Tiled exports for template compatibility. Reproduce bugs before changing implementation, then verify the regression and affected suites. Restore temporary input/game state so suites can run together.

Automated checks do not measure full code coverage or replace complete manual playthroughs. Historical testing notes are preserved in [the documentation archive](README.md).
# Visual object placement (Session 2, December 27)

Run `lovec . --test=visual_objects` for 73 checks against the actual Tiled-exported
review map. Focused compatibility validation: 503/503 across visual_objects,
tilemap, asset_library, enemy, owlet, firebar, moving_platform, crusher,
crumbling_platform, platform_entry and levels. This is not a new full-suite run.
See [visual placement guide](../Enemies%20and%20hazards/VISUAL_OBJECTS.md). Existing levels were
not migrated; original template files are preserved.

