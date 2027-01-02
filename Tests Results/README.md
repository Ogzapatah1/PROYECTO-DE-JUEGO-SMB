# Test results and render previews

## Mounted 3.1 and route split

All 2,365 checks passed in 43 suites.
Report in companion_full_stdout.txt. companion passed 24/24.
narrative_slice passed 90/90, including mount eligibility and respawn.
level_3_1_opening.png shows the mounted start.
User accepted both 3.1 routes on January 2, 2027. See the current handoff for the accepted baseline.

## Castle story into 3.1

2,329/2,329 checks passed in 42 suites.
Report in narrative_slice_full_stdout.txt. narrative_slice passed 78/78.
Opening render in level_3_1_opening.png.
All three actual story outcomes load the solo route with their decisions intact.
User accepted both 3.1 routes on January 2, 2027. See the current handoff for the accepted baseline.

## Castle 2.4 escape test

Full run passed 2,250/2,250 in 41 suites.
Report in castle_escape_full_stdout.txt. Focused escape checks passed 58/58.
Previews in level_2_4_arena.png and level_2_4_escape.png.
User accepted both 3.1 routes on January 2, 2027. See the current handoff for the accepted baseline.

## Castle Encounter · December 31, 2026

All 2,170 checks passed across 40 suites at close. Exit 0, empty stderr.
The user approved the [blood trail](vn_passage.png) and [chamber](vn_listen.png).
Review [the selector](vn_selector.png), [help](vn_help.png), [decline](vn_decline.png),
[departure](vn_departure.png) and [outcome](vn_outcome.png) alongside the
[playtest guide](../docs/Systems/VISUAL_NOVEL.md). The images are generated
previews. The runtime sheets live in [assets/story/castle](../assets/story/castle/).

## Earlier platformer results

Accepted level2.3 interlude: **2046/2046 across 38 suites**, stderr empty.
Report: level_2_3_accepted_stdout.txt; preview: level_2_3_opening_preview.png.
Normal enemies only, two familiar sequences, one opening apology then silence.
User playtest accepted; restore tag checkpoint-level-2-3-accepted.
Previous accepted2.2 reports follow.

Accepted level2.2: **1983/1983 across37 suites**, exit0, stderr empty.
Report: level_2_2_accepted_stdout.txt. User accepted current authored layout,
Owlet tuning/animations, warning and recovery effects and all four narrator lines.
Checkpoint: checkpoint-level-2-2-accepted. Earlier reports are historical.

Latest closer-running threshold: **1962/1962 across36 suites**, stderr empty.
Report: mutated_owlet_closer_run_stdout.txt. More vulnerable walking before
pursuit begins at160px; retreat beyond208px restores walking.

Latest Owlet simplification: **1956/1956 across36 suites**, stderr empty.
Report: mutated_owlet_moving_warning_stdout.txt. No warning idle; !/flashing
while running precede direct charge. Only walking/recovery allow damage.

Latest Owlet tuning: **1953/1953 across36 suites**, stderr empty. Report:
mutated_owlet_long_warning_stdout.txt. Warning now lasts3s and starts closer;
mutated_owlet_level_warning_preview.png verifies the marker in the actual level.

Latest mutated-Owlet warning/protection tuning: **1946/1946 across36 suites**,
stderr empty. Report: mutated_owlet_protected_warning_stdout.txt. Warning
preview: mutated_owlet_warning_preview.png. Warning and charge reject damage;
warning pulses red-orange/amber with an overhead exclamation mark.

Latest mutated-Owlet tuning: **1919/1919 across 36 suites**, stderr empty.
Report: mutated_owlet_warning_flash_stdout.txt. Slower/shorter charge, white
warning flashes and seven-hit health indicator; pending user playtest.

**Mutated Owlet prototype: 1907/1907 across36 suites**, stderr empty.
Report: mutated_owlet_full_stdout.txt. Recovery preview:
mutated_owlet_recovery_preview.png. User accepted both 3.1 routes on January 2, 2027. See the current handoff for the accepted baseline. Prior reports follow.

**Accepted HUD/loader refactor: 1812/1812 across 35 suites**, stderr empty.
Reports: level_loader_full_stdout.txt and refactor_merge_preflight_stdout.txt.
Five HUD frames and six initial stage/practice renders match their pre-extraction
baselines. The user accepted both changes, including Tiled edits reloaded with R
and working conversations. Historical results follow.

**Latest accepted-conversation/HUD run: 1559/1559 across 33 suites**, stderr
empty. Report: narrator_accepted_full_stdout.txt. User confirmed trust through
World 1 and shared shock in 2.1 after their edits. Tutorial has 78 checks;
optional line removals explain the change from 1565. Snapshot tag:
checkpoint-narrator-accepted. Historical results follow.

**Earlier first-pass run: 1565/1565 across 33 suites**, including
84 tutorial checks. Report: world1_narration_full_stdout.txt; stderr empty.
Opening previews narrator_1_1_preview.png, narrator_1_3_preview.png and
narrator_1_4_preview.png were inspected; user acceptance came afterward.
At that pass engine/maps matched checkpoint-session3-before-refactor; no refactor.
That saved checkpoint passed 1481/1481 across 32 suites. Earlier results below
are separate historical runs.

At **Session 3 close, December 29, 2026**:

- Last full implementation run: **1473/1473 across 32 suites**, before the
  second-wave narrator addition. Report: narrator_full_stdout.txt.
- Latest affected run afterward: **229/229 in four suites**: narrator 48,
  Parasite Dude 69, Mask Dude 81, pause 31. Report: narrator_waves_stdout.txt.
- These are separate runs, not a combined full-suite total.
- The documentation-only close did not rerun game tests or commit/push.
- The user declared edited **2.1 finished**, accepting its reveal/animations.

Reports selftest_<suite>.txt are generated by the runner and may be replaced by
later focused runs. The captured stdout files above preserve run membership.
Report existence alone does not establish current results.

Inspected Session 3 previews include parasite_dude_preview.png,
narrator_intro_preview.png and narrator_warning_preview.png. The warning render
was subsequently inspected with the dark-brown, more transparent panel.
Previews capture their generation-time layout; current TMX/Lua maps are
authoritative. They are not runtime sprite assets.

Historical Session 2 results remain in their dated summaries and old reports.
[Test commands](../src/selftest/TESTING.md), [handoff](../docs/01%20Main%20Docs/SESSION%20HANDOFF.md),
[Session 3](../docs/Sessions/SESSION_2026-12-29.md), [story plan](../docs/Levels/WORLD_2_AND_STORY.md).
