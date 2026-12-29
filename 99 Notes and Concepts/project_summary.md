# Platformer project — vision and current summary

**Current accepted baseline: level 2.3**, the calm normal interlude after2.2.
Fresh full suite2046/2046 in38 suites; checkpoint-level-2-3-accepted. Preserve
existing maps, narrator text and enemy behavior. Next: plan the2.4 castle boss.
Older baseline and next-session descriptions below are historical.

**Current accepted baseline: level2.2**, including the user's map edits,
Split-Beak Owlet and denial dialogue. Both HUD/loader extractions are accepted.
Full suite1983/1983 in37 suites. Next work is planning normal2.3 and the
second-mutation Dude boss for2.4. Older next-session notes below are historical;
the [handoff](../docs/SESSION.md) is the current source of truth.

Post-close update: HUD and level construction were extracted into src/hud.lua
and src/level_loader.lua. Both changes are user-accepted, including Tiled reload
and narration. Full pre-merge verification passes 1812/1812 in 35 suites.

Updated at **Session 3 close, December 29, 2026**.
[README](../README.md), [handoff](../docs/SESSION.md),
[story plan](../docs/WORLD_2_AND_STORY.md).

## Purpose and story

A Lua/LÖVE2D platformer for learning game development and building a distinct
playable game. Cute **1.1–1.4** establish mechanics and expectations; **finished
2.1 starts the mutations**, breaking those expectations. An evil/corrupting
influence affects familiar creatures. The narrator may hint at recognition,
later disclose what they think is happening. Eventually the player explores
more mutated/ugly/dangerous regions, initially to find and destroy the source
as the narrator suggests. Later they discover that destruction cannot solve it.
The revised direction is to **understand and transform the source into something
life-supporting**, potentially expressing integration of unwanted/shadow aspects
of the self. Possible ending: evade attacks, observe during exhaustion without
attacking, allow relaxation/dialogue and transformation. Exact mechanics remain
unimplemented/open; this does not make the 2.4 castle boss the ultimate source.

Exact cause, narrator identity/motivation and revelation timing remain open.
The chosen pacing is mutated Owlet in **2.2**, **normal 2.3** to sustain
uncertainty, then a **second, more mutated Dude final boss in castle 2.4**.

## Accepted and implemented

Five stages: 1.1–1.4 and 2.1. The user accepted their edited **2.1**, the mutant
reveal and PixelLab walk/run animations. Preserve current maps/assets. Existing
accepted 1.4/Mask Dude and cherry/inventory/lives/retries remain baselines.

Parasite Dude uses 48px frames, larger colliders, grounded patrol/chase, five
hits and death fade/removal. Original PixelLab 64px PNG/JSON export is preserved;
six east frames each for walk/run were cropped/aligned losslessly.

Narrator has opening text and two visibility-delayed red/bold shaking warnings.
Brown panel at 62% opacity; programmable data in src/narration/levels.lua reloads
with R. Original spawn coordinates distinguish waves. Engine changes need
relaunch. Map saves must repeat embedded/detached Lua export.

Player movement/jump, shared hazards, stage selection, pause, generic inventory,
30s cherry rock power, C/A controls, three lives + two shared retries remain.
Inventory survives deaths/retries/reloads/stages; final Game Over clears it.
The game uses bump, anim8, STI, custom camera and 512×288 → 1280×720 rendering.

## Next session

**Narration across 1.1–1.4 and the shared shock in 2.1 are user-approved.** The
user edited text/selection/triggers and confirmed trust develops as intended.
Preserve current conversations. HUD now shows stage/lives/continues/active rocks
on the right; controls/camera remain left. No refactor performed; small tested
modularity improvements are next before richer enemy behavior.

Then plan **2.2–2.4**, start **mutated Owlet for 2.2** and **second-mutation Dude
boss for 2.4**. Owlet's core behavior is chosen: warning → committed charge →
recovery. Prototype/tune before full art; HP, size, wall/cliff rules and layouts
remain open. [Owlet plan](../docs/MUTATED_OWLET_PLAN.md).
Prefer PixelLab free-tier options and the workflow proven in 2.1. Larger art
requires deliberate collision/feet/anchor/clearance review. Extra life and
other power-ups remain backlog.

Standard introduce/develop/harder-test-or-twist/closure progression and mutation
develop together. Mutation gradually becomes severe enough to take precedence,
leading to difficult exploration stages and the possible observation ending.
The transformed final creature should support life/be useful in its world;
specific exploration systems, final mechanics and aftermath remain open.

Latest full run: **1559/1559 across 33 suites**, including 78 World 1 narration
checks. New snapshot/tag: checkpoint-narrator-accepted. Prior pre-refactor baseline
81bf4aa/tag checkpoint-session3-before-refactor remains available.
