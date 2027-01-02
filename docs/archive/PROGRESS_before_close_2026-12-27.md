# Project progress

**Latest run flow:** inventory retained across deaths/retries/reloads. Two
three-life retries shared across stages (nine lives total). R/Q prompt at zero
lives; final loss/Q shows large white Game Over for 3s, clears inventory and
returns to stage selection. All in-run level changes/reloads keep the budget.
**1355/1355 in 30 suites**, including 127 retry checks. User playtesting next.
See [LIVES_AND_RETRIES.md](../Systems/LIVES_AND_RETRIES.md).

**Optional castle boss implemented:** Mask Dude near final staircase of 1.4,
5HP, safe chase hops every 2s, hit feedback/health bar/final fade and visual Tiled
template. Exit still works with boss alive. Existing castle layout preserved.
Latest full validation: **1209/1209 in 29 suites**. User playtesting next; see
[MASK_DUDE.md](../Enemies%20and%20hazards/MASK_DUDE.md).

**Inventory carry-over:** stored cherries persist through Continue and level
selection after completion, allowing accumulation for castle 1.4. Active power
still resets on stage changes; death/reload still clear stock. Latest focused
verification: 250/250 in three suites, including 92 power-up checks.

**Latest Session 2 feature:** animated cherry pickups, 30s rock power, extra-item
inventory shown on pause, A activation without needing pause, C straight throws,
and one-hit enemy defeat/death animation are implemented. Visual cherry template
and separate practice map/launcher ready; no edits to 1.1–1.4. **1126/1126 in 28
suites**. User playtesting is next. See [CHERRY_POWERUP.md](../Systems/CHERRY_POWERUP.md).

**Session 2, December 27:** visual enemy/hazard/player templates implemented for
new placements. Separate review map and guide ready; 503/503 focused checks pass
across 11 suites. Existing levels 1.1–1.4 and legacy templates unchanged.
**Awaiting user review before migration.** See [VISUAL_OBJECTS.md](../Enemies%20and%20hazards/VISUAL_OBJECTS.md).

Closed **December 23, 2026**. The user is happy with **castle 1.4**, alongside 1.1 and 1.2. Next: learn animation with **Pixelorama and PixelLab**, then create more complex enemies. Last recorded full validation: **978/978 across 26 suites**, before later user map edits; no fresh run for this documentation closeout.

## Completed

| Area | Implemented |
| --- | --- |
| Core | Lua/LÖVE setup, modular input, variable jump, gravity, player animation |
| World | STI maps, bump terrain collision, top-left entity coordinates, custom bounded camera |
| Display | Fixed 512×288 render canvas enlarged to 1280×720 (2.5×) with nearest filtering |
| Gameplay | Three lives, shared damage, 2-second respawn, 3-second game over, finish priority |
| Stages | 1.1 → 1.2 → 1.3 → 1.4 continuation, current-stage replay/reload, direct `--level` launch |
| Startup menu | Four columns × three rows, red `.4` castle labels, white regular labels, eight empty slots, arrows and Z/X/C |
| Completion menu | S returns to stage selection, highlights the completed stage and allows a fresh three-life start |
| Pause | Tab freezes gameplay/hazard timers and displays centered white PAUSED; second Tab resumes without restarting |
| Theme music | Stage Selection Theme on selector, Main Theme on regular levels, Castle Theme Loop in castle stages; streamed loops switch without overlap, reloads preserve playback |
| Dude Monster | Independent patrol/chase, reduced contact bounds, cliff avoidance |
| Owlet Monster | Own sprites, shared physics/chase, no cliff avoidance, one-time camera activation |
| Spikes | Shared embedded tileset, transparent 32×32 art, forgiving 20×12 damage box |
| Fire bars | Lua-drawn art, rotation and swept circle collision, per-instance Tiled properties |
| Moving decks | Lua-drawn two-block 64×16 platforms, left/right travel, carrying, one-way top, wall handling |
| Falling crusher | Procedural 64×64 stone block, proximity warning, fast fall, slow return and swept damage |
| Crumbling platform | Procedural 64×16 one-way deck, cracking, collision removal and safe delayed return |
| Castle stage | Procedural grey brickwork, rectangle lava, enclosed rooms/ledges/staircase and all prior obstacle types |
| Tiled reuse | Shared project, eight object templates, reusable tilesets, starter stage |
| Verification | 26 selftest suites, real Tiled export fixtures, display/menu checks and local reports |
| Documentation | Consolidated README, current handoff, feature guides, concepts, decision log |

## Level-design status

- **1.1:** 80×11 tiles. The user said the level seems good. Keep it as a satisfactory baseline unless new playtest evidence calls for edits.
- **1.2:** user-expanded to 160×11. Current saved snapshot: 13 fire bars, 2 moving platforms, 3 spikes. The user is happy with this level; keep it as a satisfactory baseline alongside 1.1.
- **1.3:** user-edited to 150×11; current TMX includes enemies, 3 crushers and 14 crumbling decks. Consult current TMX for settings.
- **1.4:** 128×11 castle combining enemies, prior obstacles and lava; **the user is happy with this level**. Keep it as a satisfactory baseline.
- All stages expose all implemented asset types through the shared Tiled library.
- TMX and runtime Lua are separate files; user map edits occurred after the last full test run. Use current exports for playtesting, not historical layout assumptions.

## Next work

- [ ] First learn/practice animation in **Pixelorama** and explore **PixelLab** assistance; follow [the learning plan](../Art/ANIMATION_LEARNING_PLAN.md).
- [ ] Export a small, consistent transparent animation strip and verify its timing/alignment.
- [ ] Choose and implement one **more complex enemy**, with matching animation states, behavior and a reusable Tiled template.

## Completed recent goals and background backlog

- [x] Implement the falling crusher and expose it through the shared Tiled library.
- [x] Implement the crumbling platform and expose it through the shared Tiled library.
- [x] Create/export/register level 1.3, making it available in the startup selector.
- [x] Automatically test both obstacles in 1.3, including damage, reset/respawn and continuation/replay.
- [ ] Manually playtest 1.3 and tune the new encounters in Tiled.
- [x] User reviewed castle 1.4 and confirmed being happy with it.
- [ ] Listen-test the three configured music tracks for volume and loop seams.
- [ ] Add sound effects.
- [ ] Add any player animation states required by newly chosen mechanics.
- [ ] Add collectibles/score and replace the debug HUD with gameplay UI.
- [ ] Extract scene management when title/menu/transitions require it.
- [x] Cherry-powered rocks defeat both current enemies in one hit, with death animation; living contact remains harmful.
- [ ] Review the local worktree and prepare a deliberate commit/sync when requested.

The user confirmed proximity-triggered crushers and returning crumbling decks; both are implemented in 1.3. Pendulum spike ball and lava jet remain unselected concepts.

## Milestones

| Period | Result |
| --- | --- |
| May 2026 | Setup, technology/art choices, modular architecture and documentation |
| September 2026 | Player MVP, STI+bump, custom camera, coordinate fixes, live map reload and tests |
| September 29, 2026 | Dude patrol/chase, contact/lives, safe Tiled spawns; historical 277/277 checks |
| December 22, 2026 | Spikes and forgiving bounds; quicker recovery; repeat stage; Owlet and activation fix |
| December 22, 2026 | 2× display, level 1.2 and per-instance procedural fire bars |
| December 22, 2026 | Shared Tiled library/starter map and procedural moving wooden platforms |
| December 22, 2026 close | User satisfied with 1.1; expanded 1.2 is the focus; 558/558 checks in 18 suites |
| December 22, 2026 follow-up | 3-second quit delay and startup selector; latest full validation 603/603 in 19 suites |
| December 22, 2026 final handoff | User happy with 1.2; next session: falling crusher, crumbling platform, then test both in 1.3 |
| December 23, 2026 | Both hazards implemented with confirmed behavior, shared Tiled templates and simple 1.3; 824/824 checks across 23 suites |
| December 23, 2026 close | Castle 1.4 accepted; four-column selector, castle music, Tiled guide and Tab pause complete; last full run 978/978 across 26 suites |
| Next session, user-selected | Pixelorama/PixelLab animation learning, followed by more complex enemies |

The [previous progress log](PROGRESS_before_close_2026-12-22.md) retains the detailed earlier history. [SESSION.md](../01%20Main%20Docs/SESSION%20HANDOFF.md) is the next-session entry point; [DECISIONS.md](../01%20Main%20Docs/DECISIONS.md) records rationale.
