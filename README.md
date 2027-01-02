# Platformer SMB — LÖVE2D learning project

A Lua/LÖVE2D platformer for learning game systems and building a playable game.

Browse the [documentation index](docs/README.md) for the category folders and
current session handoff.

**Mounted 3.1 and both routes are user-tested and accepted.** Rescue the creature in
the castle story to start riding it with a 25% higher jump. The early upper
route has more cherries and fewer enemies. Solo players take the lower route.
[Level details](docs/Levels/LEVEL_3_1.md). Full checks passed 2,365/2,365 in 43 suites.

**Earlier level 3.1 implementation.** Completing any castle story outcome loads
the new basic platforming stage and preserves that run's story choices.
Rescue keeps the companion eligibility flag used by the mounted 3.1 route.
[Level and choices](docs/Levels/LEVEL_3_1.md). Full checks passed 2,329/2,329 in 42 suites.

**Level 2.4 fight test** · Run **Play Level 2.4 Test.cmd** or select the red
2.4 card. Collect cherries and shoot Mask Dude twice. At three health points,
he retreats through the opening. Follow him to fade into the castle story. Press R to replay.
[Details](docs/Levels/LEVEL_2_4.md). Full checks passed 2,250/2,250 in 41 suites.

**Castle Encounter preview** · Choose **STORY** in the bottom-right corner of
Stage Select or press **V** during play. Pink can pass by, listen and decline,
or pull the thorn. **R** reloads the conversation while testing.
[Controls](docs/Systems/VISUAL_NOVEL.md) · [Edit the script and art](docs/Systems/EDITING_CASTLE_ENCOUNTER.md)

**Level 2.3 is user-tested and accepted:** a short normal interlude with two Owlet/Dude
sequences and one quiet opening narrator line. Run `Play Level 2.3 Test.cmd`
or select2.3 after restarting. [Details](docs/Levels/LEVEL_2_3.md). Full2046/2046 checks
in38 suites passed again at acceptance; accepted2.2 remains unchanged.
Restore tag: `checkpoint-level-2-3-accepted`.

**Level 2.2 is tested and user-accepted.** Run
`Play Level 2.2 Test.cmd` or select2.2. Seven HP with a segmented health bar,
walk/run with orange/red pulses and an exclamation mark during final approach,
short committed charge and three-second recovery with stars. Red trembling
narration reacts to its appearance, recovery and two later denial moments.
Run switches directly to charge without a warning idle. Only walking and recovery allow damage.
[behavior, art and tuning details](docs/Enemies%20and%20hazards/MUTATED_OWLET_PLAN.md).

**Session 3 closed, December 29, 2026: level 2.1 is finished.** The user
accepted the edited level, mutant reveal and PixelLab animations. Preserve
the current maps and assets, alongside accepted Mask Dude/cherry/run behavior.

**Mutation starts in 2.1.** Cute levels 1.1–1.4 teach mechanics and establish
expectations; larger, uglier, stronger familiar creatures start breaking them
in 2.1. Something evil/corrupting affects the world. The narrator may hint at
recognition and later share what they think is happening. Eventually the player
explores more mutated, ugly, dangerous regions, initially seeking to destroy
the source. Later the goal changes: **understand and transform it into something
life-supporting**. A possible ending uses evasion, observation during exhaustion
and dialogue rather than a killing blow; exact mechanics are still open.

**Narrator conversations are ready and user-approved:** teach controls in 1.1,
build trust through 1.4, then share the shock of mutation in 2.1. Preserve the
user's revised text/pacing. HUD cleanup is implemented; maps and behavior remain.
The calm 2.3 interlude sets up the castle escape. The first 2.4 experiment
will use Mask Dude to test how a decision can change travel in 3.1.
[Confirmed story plan](docs/Levels/WORLD_2_AND_STORY.md).

Parasite Dude in 2.1 walks/chases without jumping, takes five rocks and fades
away on defeat. Its 48px runtime walk/run frames come from the user's PixelLab
export. The narrator has an opening line and two delayed red/bold shaking
warnings for the two waves, on a translucent brown panel. Edit messages and
triggers in src/narration/levels.lua, then save and R. Engine edits need relaunch.
[Narrator guide](docs/Systems/NARRATOR.md), [enemy/art guide](docs/Enemies%20and%20hazards/PARASITE_DUDE.md).

Current run mechanics remain: cherry pickup grants 30s when inactive; while
active, pickups enter inventory. C throws, A activates stored cherries, Tab
pauses/shows inventory. Stock persists across deaths/retries/reloads/levels.
Three lives + two shared retries; zero lives offers R/Q. Final loss/Q shows
Game Over for 3s, clears stock and returns to selection.

Start with [the handoff](docs/01%20Main%20Docs/SESSION%20HANDOFF.md), [castle session](docs/Sessions/SESSION_2026-12-31.md),
[progress](docs/01%20Main%20Docs/PROGRESS.md) and [story plan](docs/Levels/WORLD_2_AND_STORY.md).

## Run the game

Install LÖVE2D and Tiled. From this game folder, use PowerShell:

~~~powershell
& 'C:\Program Files\LOVE\lovec.exe' .
~~~

Start directly in level 1.2 for testing:

~~~powershell
& 'C:\Program Files\LOVE\lovec.exe' . --level=1.2
~~~

If LÖVE is on PATH, `love .` or `lovec .` also works. Code and window-configuration changes require a **game relaunch**. After exporting a map edit, **R** reloads the current stage.

An ordinary launch shows the stage selector first. `--level=1.4` skips it; arrow keys navigate its twelve boxes, while Z/X/C confirm a level or STORY. Names ending in `.4` are red castle stages.

| Control | Action |
| --- | --- |
| V during gameplay | Suspend the level and open the castle preview |
| Space / Tab / Z / X / C / Right / Enter in STORY | Reveal text, then advance or confirm. Up/Down selects a response |
| R / Esc in STORY | Reload the story / return to the previous screen |
| Left / Right | Move |
| Z | Run |
| X | Jump; hold for a higher jump |
| C during gameplay | Throw one rock while cherry power is active |
| A during gameplay or pause | Use one stored cherry for 30s rock power |
| Tab (left side of keyboard) | Pause/resume gameplay; centered white PAUSED text |
| R during play/completion | Reload/repeat while preserving lives, inventory and retries |
| R at the retry prompt | Spend one retry and restart with three lives; keep inventory |
| Q at the retry prompt | End the run via Game Over, then return to stage selection |
| C | After completion: continue to the next stage |
| F | After completion: finish/quit |
| S | After completion: return to the stage selector |

The game renders internally at **512×288**, then enlarges the complete frame to a **1280×720** window (2.5×) with nearest-neighbor filtering. Pixel edges stay sharp, with alternating 2/3-pixel widths at this fractional scale. The camera remains at 1× world scale; enlarging the window does not change the visible area, movement or hitboxes.

The top-right HUD shows **stage**, **lives**, **continues remaining**, then
**rocks seconds only while the power is active**. Continues reflects the shared
retry budget (initially two). Stage was removed from the top-left diagnostics;
only controls and camera coordinates remain at the upper left. Position,
velocity, grounded and animation diagnostics were removed.
Corner HUD drawing lives in `src/hud.lua`; main supplies values. The user
accepted this extraction (local commit 21512ca). Map/world construction now
lives in `src/level_loader.lua`; the user accepted this extraction too,
including Tiled edits reloaded with R and working conversations.
Main still owns run state, inventory transfer, respawn, narration and music.
Restart after this HUD code change; R reloads maps/dialogue, not engine modules.

While playing, **Tab** freezes the player, enemies, camera, animations and hazard
timers. Press Tab again to continue from the same position. PAUSED disappears;
the level and lives are preserved. Other shortcuts are ignored while paused.
Pause applies during gameplay, not the selector, death or completion screens.
Music continues playing. Relaunch after installing this code change.

## What is implemented

- Pink Monster walks, runs and jumps using 32×32 animation frames, gravity, variable jump height and tile collision.
- Three lives; pits, enemies, spikes and fireballs each use the same single-life-loss transition.
- With lives remaining: **2-second** death screen, then respawn with inventory intact. At zero lives, retries remaining show **press r for retry / q to quit**. Two retries are shared across the run. Final exhaustion/Q shows **Game Over** in large white text for **3 seconds**, then clears inventory and returns to stage selection.
- Completion has **Continue / Repeat / Stage selector / Quit**. S highlights the completed stage in the selector. Continuing, repeating or choosing another stage preserves remaining lives/retries/inventory. A fresh run after Game Over starts with three lives and two retries. After 1.4, Continue opens 2.1; after 2.1 it shows the existing no-more-stages message.
- Quit and no-more-stages messages use a **3-second** ending delay before the game closes.
- Death/respawn restores mapped enemies, resets fire-bar angles and returns platforms to their starting positions. Stage completion wins a same-frame tie with damage.
- Shared Tiled assets and templates work across stages. Runtime behavior is not duplicated for each map.

| Feature | Current behavior |
| --- | --- |
| Dude Monster | Patrols at 30 px/s, chases at 45 px/s; avoids gaps |
| Owlet Monster | Same patrol/chase speeds, but walks off platform edges |
| Mask Dude | Optional 1.4 boss; five hits, safe chase hops every 2s, five-segment health bar |
| Parasite Dude | First mutation in finished 2.1; five hits, ground patrol/chase, 48px frames, hit tint and death fade |
| Owlet activation | Waits at its spawn until first entering the camera's horizontal view; then remains active offscreen |
| Enemy contact | Living enemies have a 20×24 damage box inside a 32×32 terrain box; Dude/Owlet take one rock, Mask Dude takes five |
| Spikes | 32×32 transparent PNG; art occupies the lower half; forgiving **20×12** damage box at offset **(6,20)** |
| Fire bars | Code-drawn 32×32 solid pivot and 16×16 fireballs; only fireballs hurt, with a 6-pixel circular damage radius and swept rotation checks |
| Moving platform | Code-drawn **64×16** two-block wooden deck; travels left/right and carries the player |
| Falling crusher | Code-drawn **64×64** stone block; proximity warning, fast drop, slow rise; touching costs one life |
| Crumbling platform | Code-drawn **64×16** cracked stone deck; standing starts collapse, then it reforms after a delay |
| Platform collision | One-way top; jump through from below, walk/jump off, respect walls, and avoid double carrying on overlapping decks |

Dude and Owlet share the enemy physics/animation class. Their behavior modules provide the different cliff rules. Owlet activation was added after reproducing enemies falling out of the map before the player reached them.

## Current stages

The following is a saved-map snapshot at session close; object counts are level-design choices, not engine limits.

| Stage | Tiles / world size | Saved content | Status |
| --- | --- | --- | --- |
| 1.1 | 80×11 / 2560×352 px | 2 Dude Monsters, 2 Owlets, 5 spikes | User considers the level good |
| 1.2 | 160×11 / 5120×352 px | 13 fire bars, 2 moving platforms, 3 spikes | User is happy with the level |
| 1.3 | 150×11 / 4800×352 px | User-edited enemies, crushers and crumbling platforms; consult current TMX | User's active design layout |
| 1.4 | 128×11 / 4096×352 px | Dude/Owlet, accepted Mask Dude boss, prior hazards and lava; consult current TMX | Castle and end boss accepted |
| 2.1 | 112×11 / 3584×352 px | User-edited layout, two mutant waves, ordinary enemies, cherries and hazards; consult current TMX | Finished and accepted |

All maps have a player start and the `ground`, `obstacles`, `spawn` and `hazards` layers. Level 1.3 was exported by Tiled with embedded tilesets and detached templates. The accepted 1.1/1.2 map files were left byte-for-byte unchanged. The initial 80-tile/four-fire-bar starter no longer describes the expanded 1.2.

## Edit any stage in Tiled

Start with [the complete Tiled guide](docs/Levels/TILED_GUIDE.md) for step-by-step editing,
level length, every asset, saving/exporting and troubleshooting.

Open [Platformer SMB.tiled-project](Platformer%20SMB.tiled-project). The Project panel exposes maps, sprite files, reusable tilesets and templates.

| Asset | Select / place | Layer | Anchor |
| --- | --- | --- | --- |
| Terrain | `cave` tileset, Stamp Brush | `ground` tile layer | Tile grid |
| Spikes | `spikes` tileset, Stamp Brush | `obstacles` tile layer | 32×32 tile |
| Dude | Drag `assets/editor/visual_templates/dude_monster.tx` | `spawn` object layer | Bottom-left of image frame |
| Owlet | Drag `assets/editor/visual_templates/owlet_monster.tx` | `spawn` object layer | Bottom-left of image frame |
| Cherry | Drag `assets/editor/visual_templates/cherry.tx` | `spawn` object layer | Bottom-left of image frame |
| Fire bar | Drag `assets/editor/visual_templates/fire_bar.tx` | `hazards` object layer | Bottom-left of preview; pivot is 16px from its top-left |
| Wooden platform | Drag `assets/editor/visual_templates/moving_platform.tx` | `hazards` object layer | Bottom-left of 64×16 image |
| Player start | Drag `assets/editor/visual_templates/player_spawn.tx` if missing; otherwise move the existing start | `spawn` object layer | Visual: bottom-left; legacy Point: top-left |

Templates supply names expected by the game and image previews for new placements.
The game creates animated entities/procedural hazards at those positions and removes
the editor pictures before rendering. Old Point templates remain supported in existing
levels. Keep terrain solid with `collidable = true`; other layers use their runtime
rules. See [visual placement](docs/Enemies%20and%20hazards/VISUAL_OBJECTS.md) for image/legacy anchor differences.

Select a placed instance to adjust its settings:

| Object | Property | Units / allowed values | Lua default |
| --- | --- | --- | --- |
| Fire bar | `length` | Number of fireballs, integer 1–12 | 6 |
| Fire bar | `speed` | Degrees/second, 0–360 | 60 |
| Fire bar | `direction` | `clockwise` / `counterclockwise` | `clockwise` |
| Fire bar | `angle` | Starting degrees, -360–360; 0 right, 90 down | 0 |
| Moving platform | `speed` | Pixels/second, 0–600 | 60 |
| Moving platform | `distance` | Rightward travel from its starting X, 0–4096 px | 128 |

Use **Tiled for per-instance encounter tuning**; use Lua for shared defaults and new behavior. A platform at X=160 with distance=128 moves between X=160 and X=288, then repeats. Its 64-pixel width is separate from that distance.

### Save and export

- **TMX** is the editable source. **Lua** is the map the game reads.
- Under **Edit → Preferences → General**, enable **Repeat last export on save**, **Embed tilesets**, and **Detach templates**.
- Export each map to its matching `assets/maps/level_1_1.lua` or `level_1_2.lua`. Once configured, Ctrl+S can repeat that export.
- Press **R while playing that stage**. Saving only the TMX does not update the game.
- If a map was changed outside Tiled, reopen it before editing so an old open tab does not overwrite the newer file.

This STI version rejects external tilesets in the **runtime Lua export**. Editable source maps/templates may use reusable external resources when the export embeds tilesets and detaches templates.

### Make a stage longer or create another one

Use **Map → Resize Map**, increase Width, and anchor existing content to the left. Extend the ground and encounters into the added area. Camera bounds and the finish condition use the loaded map width.

For a new stage, open [stage_template.tmx](assets/maps/stage_template.tmx), then **Save As** a new file in `assets/maps`. It includes the shared tilesets and four editing layers. Export the matching Lua file and add the new name/path to `STAGES` in [main.lua](main.lua). Behaviors already work across registered stages.

## Theme music

The selector loops **Stage Selection Theme.mp3**; regular levels use **Main Theme.mp3**;
castle 1.4 and future `.4`/explicitly marked castle stages use **Castle Theme Loop.mp3**.
All three files are in `assets/sounds/music/`. Returning with **S** restores selector
music. Reload/respawn keeps the current track; Continue switches if the stage type
changes. Change paths, volume (default 0.5) or enabled state
in [src/audio/config.lua](src/audio/config.lua). Missing/unreadable audio leaves
the game playable. Relaunch after code/config changes. See [the audio guide](docs/Systems/AUDIO.md).

## Code and assets

~~~text
Platformer SMB.tiled-project       Shared Tiled browser/project
conf.lua                          Window configuration
main.lua                          Level loading, game states, update/draw wiring
assets/
  maps/                           1.1–1.4 (.tmx + .lua), stage_template.tmx
  editor/templates/               player, Dude, Owlet, fire bar, moving platform
  editor/tilesets/cave.tsx         Reusable terrain tileset
  sprites/                        Player/enemy art and the spike PNG/tileset
  sounds/music/                   Selector, Main Theme and Castle Theme Loop MP3s
  sounds/sfx/                     Reserved for future sound effects
src/
  input.lua, animation.lua         Input snapshots and animation states
  camera.lua, display.lua          Logical camera and final 2.5× frame scaling
  tilemap.lua                      STI loading and Tiled object/tile readers
  gameplay.lua                     Damage, finish priority and life-state rules
  entities/player.lua              Player movement and one-way platform landing
  entities/enemy.lua               Shared Dude/Owlet/Mask physics, health and animation
  entities/cherry.lua, rock.lua     Pickup animation and swept straight projectiles
  inventory.lua                    Item counts preserved across the run
  ai/dude_monster.lua              Gap-aware patrol/chase
  ai/owlet_monster.lua             Cliff-blind patrol/chase
  ai/mask_dude.lua                  Safe boss hop planning, 2s chase interval
  obstacles/firebar.lua            Procedural drawing, rotation and circle damage
  obstacles/moving_platform.lua    Procedural deck, travel and carrying
  obstacles/falling_crusher.lua    Warning, drop, pause, return and swept damage
  obstacles/crumbling_platform.lua One-way cracking deck, collapse and return
  stage_select.lua                 Startup grid, navigation and pixel-art UI
  castle.lua                       Castle brickwork and rectangle lava hazards
  audio/config.lua, music.lua       Theme path/volume and streamed looping playback
  narrative/                       Illustrated story mode, choices and scripts
  selftest/                        43 test suites and Tiled export fixtures
docs/                             Guides, concepts, decisions, progress and handoff
Tests Results/                    Generated reports and render previews
~~~

The runtime spike image is `assets/sprites/enemies/Obstacles/Spike/spikes-brown-32x32.png`. Enlarged source/concept images are not interchangeable with that prepared tile. AI-generated platform/fire-bar images were design references; their implemented game art is Lua drawing code.

Libraries: **bump.lua** for collision, **anim8** for sprite animation, and **STI** for Tiled maps. The camera is custom; the older HUMP library remains in the repository but is not the active camera. `main.lua` still owns game flow; a separate SceneManager has not been implemented.

## Verification

December 31, 2026 · **2,139/2,139 checks passed in 40 suites**.
[Castle playtest notes](docs/Sessions/SESSION_2026-12-31.md).

## Earlier platformer runs

Accepted2.2 checkpoint: **1983/1983 across37 suites**, exit0, stderr empty.
Report: `Tests Results/level_2_2_accepted_stdout.txt`. User playtest accepted;
restore tag `checkpoint-level-2-2-accepted`. Earlier run summaries follow.

Latest mutated-Owlet run: **1907/1907 across36 suites**, stderr empty.
Report: `Tests Results/mutated_owlet_full_stdout.txt`. Prior results follow.

Latest loader-extraction run: **1812/1812 across 35 suites**, including 230
loader checks. Six accepted stage/practice frames match pixel-for-pixel. Report:
`Tests Results/level_loader_full_stdout.txt`. User accepted both extractions.
Fresh pre-merge run also passed 1812/1812 in 35 suites:
`Tests Results/refactor_merge_preflight_stdout.txt`.

Prior HUD-extraction run: **1582/1582 across 34 suites**, including 23 HUD
regression checks. Five accepted frames match pixel-for-pixel. Report:
`Tests Results/hud_refactor_full_stdout.txt`. User subsequently accepted the HUD.

Earlier full run with user-approved conversations and HUD: **1559/1559 across
33 suites**, including 78 World 1 narrator checks, stderr empty. Report:
`Tests Results/narrator_accepted_full_stdout.txt`. Checkpoint tag:
`checkpoint-narrator-accepted`; the earlier pre-refactor tag remains available.

Earlier full run after initial World 1 dialogue: **1565/1565 across 33 suites**, including
84 World 1 narration checks. Report: `Tests Results/world1_narration_full_stdout.txt`.
That first pass preceded the user's final edits and acceptance. No refactor performed.

Earlier Session 3 full implementation run: **1473/1473 in 32 suites**, including
narrator, Parasite Dude and existing boss/cherry/run behavior. Narrator previews
were inspected. The user accepted the edited 2.1 map and mutant animations;
2.1 is now finished. Full report: `Tests Results/narrator_full_stdout.txt`.
That full run preceded second-wave narration; the latest affected run afterward
passed **229/229 in four suites** (narrator 48, Parasite Dude 69, Mask Dude 81,
pause 31), recorded in `Tests Results/narrator_waves_stdout.txt`. No fresh game
tests for this documentation-only close; the totals are distinct runs.
User acceptance is recorded separately from automated checks.

The [testing guide](src/selftest/TESTING.md) has the complete 43-suite command.

Reports are in `Tests Results/`. `--test=full` runs only the core integration
suite, not every suite. Automated checks/renders do not establish full coverage
or replace manual playtesting. See [testing](src/selftest/TESTING.md) and
[results](Tests%20Results/README.md).

## Continue next session

1. User accepted all three STORY paths. Review the new typing effect and keys. Check
   returning to the selector and resuming a level. The user approved both
   opening illustrations.
2. Preserve the accepted castle story transition, run decisions and both 3.1 routes.
3. Choose the next development goal with the user.

Preserve stages through 2.3 and the accepted HUD, loader and dialogue.
Extra life/other power-ups remain backlog with rules/art undecided, alongside
sound effects, score, optional UI/1.3 tuning and SceneManager when useful.
[Development roadmap](docs/Narrative%20Platformer%20Design/05_Development_Roadmap.md).

Develop both introduce/challenge/test-or-twist/closure level design and the
mutation story. Mutation gradually takes precedence as danger increases,
leading to difficult exploration and the possible observation/transformation
ending; normal 2.3 remains deliberate. Future systems are still plans.

## Documentation

| Document | Purpose |
| --- | --- |
| [Session handoff](docs/01%20Main%20Docs/SESSION%20HANDOFF.md) | Current state and next session's entry point |
| [Narrator guide](docs/Systems/NARRATOR.md) | Editable dialogue, delays, triggers and encounter waves |
| [Session 3 summary](docs/Sessions/SESSION_2026-12-29.md) | Finished 2.1, PixelLab/narrator work and story direction |
| [World 2 and story](docs/Levels/WORLD_2_AND_STORY.md) | Mutation from 2.1, normal 2.3, mutated Owlet and second Dude boss |
| [December 23 summary](docs/Sessions/SESSION_2026-12-23.md) | Completed work, accepted 1.4, validation limits and session close |
| [Animation learning plan](docs/Art/ANIMATION_LEARNING_PLAN.md) | Supporting pixel-art/animation learning for larger corrupted monsters/stages |
| [Stage selector](docs/Systems/STAGE_SELECT.md) | Startup navigation, available levels and direct launch |
| [Castle stages](docs/Levels/CASTLE_LEVELS.md) | Four-column selector, red fourth stages, level 1.4, brickwork and lava |
| [December 22 summary](docs/Sessions/SESSION_2026-12-22.md) | Completed work, fixes and validation |
| [Progress](docs/01%20Main%20Docs/PROGRESS.md) | Completed milestones and remaining roadmap |
| [Decisions](docs/01%20Main%20Docs/DECISIONS.md) | Architectural/gameplay/story decision history |
| [Tiled asset library](docs/Levels/TILED_ASSET_LIBRARY.md) | Shared assets, layers, templates and new stages |
| [Complete Tiled guide](docs/Levels/TILED_GUIDE.md) | All editing instructions, level length, object settings, saving/exporting and troubleshooting |
| [Enemies](docs/Enemies%20and%20hazards/ENEMIES.md) | Dude/Owlet placement and activation |
| [Spikes](docs/Levels/SPIKES.md) | Artwork versus damage bounds |
| [Fire bars](docs/Levels/FIREBARS.md) | Procedural obstacle and per-instance settings |
| [Moving platforms](docs/Levels/MOVING_PLATFORMS.md) | Travel, one-way landing and carrying |
| [Concepts](docs/01%20Main%20Docs/CONCEPTS.md) | Learning notes using this game's examples |
| [Lua/LÖVE reference](docs/01%20Main%20Docs/LUA_LOVE_REFERENCE.md) | Syntax, APIs and project patterns |
| [Workflow](docs/01%20Main%20Docs/WORKFLOW.md) | Session and documentation routine |

Work from this session is local and uncommitted; no GitHub synchronization is claimed by this closeout.
