# Escaped Boss Visual Novel Slice Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Prove a basic VN inside LÖVE2D by connecting a two-hit Mask Dude escape in2.4 to an interactive story and an actual optional vehicle in3.1.

**Architecture:** Build a small data-driven scene session and narrative mode, not a general dialogue framework. Main mediates platformer/VN transitions through a stable data context and one shared progression record. Add the smallest stage-specific escape and companion adapters; keep ordinary Mask Dude and accepted levels unchanged.

**Tech Stack:** Existing Lua/LÖVE2D, Display512x288, Input, Music, bump, anim8, STI/Tiled and current selftest dispatcher. Placeholder art and existing sprites first.

**Spec:** [Revised roadmap](../../Narrative%20Platformer%20Design/05_Development_Roadmap.md) records the user's new order and supersedes the previous engine-first plan. Documents [01](../../Narrative%20Platformer%20Design/01_Generation_1_Narrative_Platformer.md), [02](../../Narrative%20Platformer%20Design/02_Interactive_Visual_Novel_Engine.md) and [03](../../Narrative%20Platformer%20Design/03_Vertical_Slice_Integration.md) supply the story and canonical decision fields. Their optional framework/polish features are deferred until required by the story.

## Global Constraints

- "Implement and test one small stage at a time."
- "The platformer pauses or is deactivated while the narrative mode is active."
- "Content: plain Lua data tables, kept separate from the rendering and input logic."
- Preserve accepted1.1–2.3, current budgets/inventory/narrator, user-authored maps and pending docs reorganization.
- A visible user playtest gate follows every milestone. Commit accepted milestones separately. Do not push without instruction.
- Session-only decisions initially: retain across ordinary death/retry/R/Continue inside the run, clear on a genuinely new run. No disk save/checkpoint capability is claimed.
- No new boss art/AI, engine migration, psychological scores, general scripting, voice/music generation or paid assets needed to prove the loop.
- A preview/unlock flag alone does not count as the completed slice: the player must actually be able to ride in3.1 after rescue.

## Review Focus

1. Multiple rocks in one frame must trigger exactly two successful boss hits and one escape, never ordinary death (milestone2).
2. Held confirm/mode transition must not select twice, jump/shoot, reload or spend a retry (milestone1).
3. Failed/missing destinations must retain decisions without falsely committing a new stage (milestones1–2).
4. Mount/dismount, pits and death must not leave duplicate collision bodies or erase/duplicate companion eligibility (milestone3).
5. Refusal, listen/decline, help-but-never-mount and help-and-ride must all finish; existing1.4 Mask Dude stays unchanged (milestones2–5).

## Minimal modules and contracts

Create only when its milestone begins:
- src/narrative/progress.lua: canonical flags, validation and new-run initialization.
- src/narrative/session.lua: small validated scene/line/choice model, no graphics or maps. Keep initial graph validation here rather than a separate authoring framework.
- src/narrative/mode.lua: one illustration, speaker/text, choices and mode input/draw. Split a renderer/cache module only if its actual size warrants it.
- src/narrative/stories/castle_encounter.lua: first story in plain Lua data.
- src/encounters/castle_escape.lua:2.4-only fight/escape orchestration.
- src/entities/companion.lua:3.1-only prototype vehicle, optional and derived from rescue.
- tools/build_narrative_slice.ps1, assets/maps/level_2_4.tmx/.lua and level_3_1.tmx/.lua: initial simple authored maps. Builder refuses to overwrite existing TMX files.
- Play Castle Story Test.cmd: isolated narrative test launch; Play Narrative Slice.cmd: starts real2.4.
- src/selftest/test_narrative_session.lua, test_narrative_mode.lua, test_castle_escape.lua, test_companion.lua, test_narrative_slice.lua.
- docs/Systems/VISUAL_NOVEL.md and docs/Levels/NARRATIVE_SLICE.md.

Narrow changes to main.lua, Enemy.takeHit and, when mounting requires it, Player timer delegation. Leave src/ai/mask_dude.lua, LevelLoader construction, existing narrator and ordinary stage behavior unchanged.

**Progress:** Progress.new(levelId) returns currentLevel string plus canonical booleans decisions.castleBossEscaped/listenedToCreature/rescuedCastleBoss/castleEncounterResolved and unlockedFeatures.castleCompanion. Progress.apply(state,effect) accepts listen/rescue/resolve only and rejects invalid ordering without partial mutation. Rescue/unlock remain equivalent.

**Platformer→VN context:** {storyId="castle_encounter", encounterId="castle_2_4", sourceLevelId="2.4", bossKind="mask_dude", successfulHits=2, bossEscaped=true}. Stable facts, not live entity/world/image references. Narrative receives this context and the one shared progress table. It cannot read/write lives or physics.

**VN→controller result:** {encounterId="castle_2_4", nextLevelId="3.1", listened=boolean, rescued=boolean, resolved=true}. Derived from the shared flags and emitted once. Only the controller loads levels/commits currentLevel after success; the story renderer never does so.

## Milestone 1 — Small visible VN with the transition contract

**Files:** Create progress/session/mode modules, castle story data, first two suites and isolated launcher. Modify main only for a developer test entry and early active-mode update/draw/key branches.

**Interfaces:** Session.new(story,progress,context), session:command("confirm"|"up"|"down"), session:takeResult()→result|nil. Mode.new(session,options), mode:update(dt), mode:keypressed(key,isrepeat), mode:draw(), mode:takeResult(). Main owns active mode, progress and pending result. options.allowPlaceholders=true is explicit in the prototype.

- [ ] Write failing session tests for context delivery and all three outcomes: ignore; listen/decline; listen/help. Assert listen alone grants no vehicle, highlighting/drawing never commits, invalid effect/scene references fail clearly, and terminal confirms produce one result without changing currentLevel. New progress records share no nested tables.
- [ ] Write failing mode tests: one placeholder illustration, readable short text, two choices, X/Enter/Space confirm and Up/Down selection. Last-line confirm reveals choices; another fresh confirm commits. Repeated key events do not skip/select twice. Bound initial text to a few wrapped lines; report oversize authored content clearly instead of clipping it.
- [ ] Run --test=narrative_session,narrative_mode RED, implement the smallest working mode and the four-scene castle graph. A placeholder may be a labelled panel; image=false is allowed only in explicit prototype mode. Do not implement typewriter, elaborate scrolling, portraits or a story editor now.
- [ ] Add a labelled developer test: suspend an existing test level, supply a fixture escape context, play the story and display its result before returning to the same level. It must not claim that2.4 or3.1 exists or was completed. Real result still names3.1, but this isolated host intercepts it explicitly as a test harness.
- [ ] Test actual mode switching: player/enemy/platform/rock/power/narrator timers freeze; no HUD narrator or pause panel overlays the VN. Ignore platformer R/Tab/A/C while modal. On return seed existing Input.update as selector already does, so held X cannot jump; keep keyboard repeat guards and exactly-once handoff.
- [ ] Reuse Display and Music.stop for the first prototype; normal level/selector loading restores its existing music. Cache an actual image when supplied; preserve aspect and graphics state. Do not add new audio to this milestone.
- [ ] Run focused and all current regression suites; user plays the tiny scene and round trip. Fix only demonstrated problems before committing/continuing. Deliver an interactive feature now, not separate tasks of invisible infrastructure.

## Milestone 2 — Basic2.4, two-hit escape, VN and actual3.1

**Files:** Create castle_escape, initial maps/builder and test_castle_escape. Modify main registry/encounter routing, Enemy.takeHit for optional instance hooks, and progression/menu tests. No global Mask Dude AI/HP change.

**Interfaces:** Escape.new(boss,context) attaches an optional onDamageApplied callback to this single enemy; escape:update(dt) returns the stable VN context once when the escape ends. Enemy.takeHit first rejects damageLocked, applies one normal hit, then calls onDamageApplied(self) if present. Callback mutates encounter state only; transitions happen outside rock iteration/draw.

- [ ] Write RED tests: first rock leaves Mask Dude at4HP and normal AI; second leaves3HP, locks damage and requests escape. Additional rocks in the same frame do not damage or trigger death/fade. No escape event for ordinary1.4 Mask Dude. Nonfatal hit feedback/normal behavior remains otherwise unchanged.
- [ ] Build a short safe castle with existing tiles, cherries and exactly one Mask Dude near the exit. Add a visible back-wall recess on continuous floor. Use existing chase/hop behavior until the second hit. Exact positions and escape animation duration are prototype tuning, not a new boss design.
- [ ] Bind escape only in2.4 to its designated Mask Dude. After hit2, set damageLocked immediately, remove its harmful collision, clear active rocks, suspend ordinary gameplay and script a short retreat/fade into the recess. Do not call defeat or let ordinary stage-finish/pit/contact logic win over the escape event. R during the short escape does not replay/spend anything.
- [ ] Register real3.1 with a safe simple entry, one or two solo-completable traversal demonstrations and common goal. At this milestone it is still solo on every branch; companion eligibility is recorded for milestone3. Ensure2.4 cannot be bypassed via ordinary exit while its encounter is unresolved.
- [ ] Connect the actual escape context to the accepted basic VN. Main validates its result and loads real3.1 through existing loadGame/LevelLoader seams with carried run budget/inventory. Commit progress.currentLevel only after success. A failed load keeps decisions and offers retry without reapplying story effects; no silent fallback or duplicate transition.
- [ ] Test all three story branches reaching actual3.1, pause/input isolation, invalid destination, rapid second hits, death before escape resetting its hit counter, ordinary retries, and existing1.4 behavior. If replaying2.4 after resolution, reuse its saved decision/skip a duplicate story; changing decisions requires a new run.
- [ ] Run --test=castle_escape,narrative_session,narrative_mode plus the full regression command. User plays real castle→escape→story→3.1 before adding vehicle physics. Commit the accepted integration.

## Milestone 3 — Actual vehicle consequence

**Files:** Create companion/test_companion; modify3.1 spawn/input/contact/camera/reset routing in main. Add Player:updatePowerupTimers(dt) only if needed to reuse the existing rockPowerTime/throwCooldown decrements while mounted; Player.update calls it exactly once as well.

**Interfaces:** Companion.new(x,y,world,hero), companion:canMount(hero), companion:mount(hero)→boolean, companion:dismount(hero)→boolean, companion:update(dt), companion:draw(), companion:reset(hero). Mount status is runtime state; spawn eligibility derives only from decisions.rescuedCastleBoss. E toggles mount/dismount near the companion in3.1; no binding changes elsewhere.

- [ ] Write RED tests: rescue spawns exactly one companion; ignore/listen-decline spawn none. Optional mounting redirects movement/jump without two active hero/vehicle physics updates. Walking past the companion remains possible. Duplicate loads/deaths never duplicate entities or mounts.
- [ ] Use existing Mask Dude appearance as a clearly temporary vehicle. Add one stronger jump as the proposed benefit; tune alongside the actual solo route. Keep follow AI out: the unmounted vehicle waits at an authored safe marker and returns there on reset. No final companion sprites are required yet.
- [ ] Use one authoritative collision body enclosing rider and vehicle while mounted. Suspend the ordinary hero body, synchronize rider/camera position, and restore it only at a checked clear standing location. If dismount is blocked, stay mounted and show a brief prompt rather than clipping/trapping the hero.
- [ ] Preserve existing budgets/inventory; tick active power/throw cooldown once per gameplay frame whether mounted or on foot, freeze during narrative/pause. For the prototype, require dismount to throw and cancel any unfinished throw on mounting; no silent frozen power timer. Use the mounted body for harmful contact/pits, not an unrelated duplicate hero box.
- [ ] After death/R in3.1 retain rescue/knowledge, reset mounted=false and restore the eligible companion at its safe marker. New run clears all story flags. Do not add disk persistence; document that closing the game loses this run's story progress.
- [ ] Make a small real traversal sequence demonstrate the jump benefit while every required gap remains attainable solo. Complete the same goal with no rescue, rescue-but-on-foot and rescue-and-riding. Test walls/ceilings, safe dismount, pits, checkpoints/run resets and held E/X.
- [ ] Run --test=companion,castle_escape,narrative_session,narrative_mode and relevant player/input/collision/powerup/retry suites plus full regressions. User evaluates actual riding before new VN features or final art. Commit this accepted consequence, not merely the unlock flag.

## Milestone 4 — Iterate story and only necessary VN features

**Files:** Refine castle_encounter data and supplied assets/story/castle art; modify narrative/mode only for demonstrated needs; update docs/Systems/VISUAL_NOVEL.md.

- [ ] Play the full loop and record specific writing/clarity/pacing problems. Keep the creature's attempt to communicate believable, the narrator uncertain and the player's choices voluntary. Placeholder no-rescue outcome is leaving without assistance, not a forced second fight or assumed death.
- [ ] For each missing feature, write its failing test first, implement and test it separately, then ask the user to play it. Examples only if needed: extra illustrated scenes, better wrapping/pagination, portrait/speaker presentation, a transition fade or text reveal. Do not build every feature because it appears in a future design brief.
- [ ] Validate new scene/image/effect references, contrast and actual-window readability. Keep content separate so a second small story uses new data rather than story-specific renderer code. Cache/release image resources and preserve graphics state.
- [ ] Finalize art/dialogue with the user after the placeholder story works. Healing may leave the creature unusual; the lodged object need not explain all corruption. The2.4 boss is not automatically the ultimate source or final ending.
- [ ] User accepts story presentation and three outcome paths before adding unrelated features. Commit accepted improvements in small units.

## Milestone 5 — Evaluate and stabilize the complete experiment

**Files:** Create test_narrative_slice and docs/Levels/NARRATIVE_SLICE.md; update handoff, narrative authoring guide, index and TESTING full command.

- [ ] Automate context/choice/result/transition assertions and repeated-run isolation. Keep unit tests for pure story logic alongside actual in-game integration tests and manual playthroughs.
- [ ] Manually complete ignore, listen/decline, listen/help-on-foot and listen/help-mounted from2.4 to the shared3.1 finish. Verify no branch dead-ends, duplicates a companion, wrongly resets decisions or misroutes input/audio.
- [ ] Test death/retry/R, new run, pause, repeated confirm, escape/choice spam and failed next-level load. Confirm existing1.1–2.3 content, narrator, HUD, Mask Dude and current inventory/lives/continues still behave as accepted.
- [ ] Ask the user/tester whether the story was understandable, the transition natural and riding meaningfully different. Check that declining help is still a satisfying game rather than punishment. Add no psychological metrics or general scripting framework to solve a writing problem.
- [ ] Run all current38 suites plus new suites, inspect graphical states, document actual counts and distinguish automatic results from human acceptance. Perform a fresh whole-change review under requesting-code-review before saving the accepted slice. Push only when requested.

## Scope and plan self-review

This revised plan puts the round-trip contract in milestone1, the real stage handoff in2 and a playable vehicle in3, ahead of engine polish. Milestones4–5 refine the story and prove all branches. Instance-specific escape and progress/result boundaries preserve reuse without rewriting shared engines. Disk saves, final mutated art and long-term adaptive systems remain separate decisions, not invented existing capabilities. User playtest gates apply throughout. Planning itself changes documentation only.