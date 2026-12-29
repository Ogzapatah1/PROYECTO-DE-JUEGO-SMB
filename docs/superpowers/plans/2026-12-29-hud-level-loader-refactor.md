# HUD and Level Loader Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox syntax for tracking. Work serially; the user's playtest gate overrides any automatic continuation.

**Goal:** Extract corner HUD drawing and level/world construction from main.lua without changing the accepted game.

**Architecture:** Make two small module extractions, separated by user acceptance. HUD consumes values and only draws. LevelLoader constructs a level bundle; main retains orchestration and existing local state so game rules, update order and integration tests remain stable.

**Tech Stack:** Lua/LÖVE2D, STI/Tiled, bump.lua, anim8, existing LÖVE selftests.

**Spec:** [User-request specification](../specs/2026-12-29-hud-level-loader-refactor.md).

## Global constraints

- Baseline: 9a69e89 / checkpoint-narrator-accepted, clean working tree.
- Preserve accepted conversations, maps, enemy/player behavior and exact HUD appearance.
- No broad refactor, scene manager, new mechanics or unrelated cleanup.
- **Do not start Task 2 until the user has tested and explicitly accepted Task 1.**
- No code edits while this plan is awaiting review.
- Local commits after acceptance; GitHub push only when requested.

## File boundaries

| File | Responsibility after this work |
| --- | --- |
| src/hud.lua (new) | Corner text, cached HUD fonts, graphics-state protection |
| src/level_loader.lua (new, Task 2 only) | Load map, construct world/hazards/player/camera |
| main.lua | Existing callbacks, run state, selection, reset/respawn, update order, overlays, narration/music orchestration |
| src/selftest/test_hud.lua (new) | HUD rendering regression and drawing-state isolation |
| src/selftest/test_level_loader.lua (new, Task 2 only) | Real map construction and correct instance/world wiring |
| src/selftest/TESTING.md, README.md, docs/SESSION.md | Record each completed extraction and actual checks/acceptance |

## Review focus

1. HUD must hide rocks at zero, show ceil(seconds) while active and use actual remaining continues.
2. HUD draw must restore graphics state so captions and existing overlays remain identical.
3. Loader must create a fresh world/objects, register hazards in that world and preserve castle lava handling.
4. R/Continue/retry must preserve the correct run budget/inventory and reset active power exactly as before.
5. Full load must recreate narration; ordinary respawn must keep its existing delivered-line history. Demo/direct/menu/music paths must continue working.

## Preparation — read-only baseline before the first extraction

- [x] Confirm HEAD/tag and clean tree; preserve any intervening user changes.
- [x] Run the existing complete 33-suite command in src/selftest/TESTING.md. Require zero failures; investigate baseline failure before changing production code.
- [x] Capture controlled logical-size baseline renders for normal HUD, powered HUD, reduced continues and a long stage name (Rock practice). Freeze movement/time during comparison.
- [x] Record checks/renders as baseline evidence, not implementation work.

## Task 1: Extract the corner HUD only

**Files:** create src/hud.lua and src/selftest/test_hud.lua; modify only main.lua's HUD require/call/font block and relevant verification docs.

**Interface:** Hud.draw(data) -> nil, where data is
{stageName=string, lives=number, continues=number, rockPowerTime=number,
cameraX=number, cameraY=number}. Values come from main's current state.
Hud does not own or mutate player, camera, counters, input or game state.

- [x] Add the focused rendering test. Before extraction, it should fail only because src.hud does not exist; capture baselines first through the unchanged game path.
- [x] Move the existing corner drawing statements/font cache into Hud.draw with the same values and order. Use one call in main at the old block position; narrator remains after HUD, overlays afterward.
- [x] Preserve left controls at (10,10), camera at (10,26); right-aligned stage/lives/continues/rocks at Y10/26/42/58, width Display.WIDTH-20 and X10. Fonts remain 12px, nearest filtering. Rocks remains conditional on time > 0 with math.ceil.
- [x] Test actual rendered pixels against the controlled baseline frames. Assert time=0 has no timer; time=0.1 displays rocks: 1s; time=30 displays rocks: 30s. Assert reduced continues is reflected and long stage label fits as before.
- [x] Verify Hud.draw leaves color/font/transform/canvas state as it found it. Confirm narrator, pause/inventory and death/completion renders still work.
- [x] Run --test=hud,display,powerups,retries,pause,narrator,world1_narration,stage_select, then the complete existing suite list plus hud. Require no failures; report actual counts without assuming they stay 1559.
- [x] Review diff: no loader, map, dialogue, AI or overlay extraction slipped in.
- [x] **STOP FOR USER PLAYTEST.** Ask the user to restart, check HUD with/without cherry power, use Tab, and play the narrator/mutant encounter in 2.1. Do not alter another subsystem while waiting.
- [x] If accepted, record acceptance and make a separate local commit for HUD extraction. If a regression is reported, fix only this task and repeat checks/playtest. Task 2 remains blocked until accepted.

## Task 2: Extract level/world construction only

**Prerequisite:** explicit user acceptance of Task 1. Reconfirm current files because the user may have edited maps/dialogue during the playtest.

**Files:** create src/level_loader.lua and src/selftest/test_level_loader.lua; modify main.lua's construction block and imports made unused by this extraction; update verification docs.

**Interface:** LevelLoader.load(stage, options) -> level.
stage is the existing definition {name=string,path=string,isCastle=optional boolean};
options is {cellSize=number,cameraScale=number}, passed the current constants 32 and 1.
level is {map,world,hazards,castle,firebars,movingPlatforms,crushers,
crumblingPlatforms,player,camera}. Collections are fresh arrays; castle may be nil.
Loader uses the existing classes and map readers, not replacement algorithms.

- [ ] Add construction tests for real exported maps, fresh world/instance identities, spawn/fallback and initial camera. Before implementation, fail only because src.level_loader does not exist.
- [ ] Move map load, hazard/castle collection, bump world registration, procedural object construction, player spawn/new player and camera creation into LevelLoader.load, preserving construction order and current fallback (map width*tilewidth/2, tileheight*4).
- [ ] In main's existing loadGame wrapper, assign returned objects to the same locals. Keep inventory transfer onto the new player in main. Do not convert all callbacks/tests to a new scene/global object.
- [ ] Keep Display.load, input initialization, stage/run-budget decisions, lives/paused/game-state reset, enemy/pickup spawning, Narrator.forLevel and music routing in main in their current order. Existing spawnEnemies/resetPickups/respawnPlayer stay in place; do not silently rebuild the whole level on ordinary respawn.
- [ ] Remove only imports now owned exclusively by the loader: Player, Camera, procedural hazard constructors, Castle and bump if no other main usage remains. Leave unrelated imports/formatting alone.
- [ ] Test real map dimensions/spawn against Tilemap readers, camera bounds/initial position, world:hasItem(player), and correct hazard/world references. A second load must create different world/player/list objects. Use castle 1.4 to check lava/hazards, and 2.1 for current user-authored content; avoid fixed encounter counts/positions.
- [ ] Exercise selector start, direct --level=2.1, --powerup-demo, R reload, ordinary death/respawn, R retry/Q Game Over, Continue/S and castle/normal music. Existing retries/powerups/narrator tests must retain budget/inventory/reset/history assertions.
- [ ] Run --test=level_loader,levels,asset_library,visual_objects,castle,music,retries,powerups,narrator,world1_narration,parasite_dude, then the complete existing suite list plus hud and level_loader. Require zero failures.
- [ ] Review diff and compare HUD/narrator renders to accepted Task 1. Map/animation/dialogue/AI files must remain unchanged by this refactor.
- [ ] **STOP FOR USER PLAYTEST.** Ask the user to start a stage, export/save a map and R reload, collect/store cherries, die/respawn, Continue from 1.4 to 2.1 and check both narrator waves. Verify lives/continues/inventory feel unchanged; do not begin enemy refactoring.
- [ ] After acceptance, record it and make a separate local commit for loader extraction. No automatic third extraction or GitHub push.

## Finish criteria

Both modules are in use, current regressions pass, both human playtests are
accepted, and main's orchestration is easier to follow. Overlays, respawn flow,
enemy design and dialogue are unchanged. Leave further architecture work as a
separate proposal. The saved GitHub baseline remains available throughout.
