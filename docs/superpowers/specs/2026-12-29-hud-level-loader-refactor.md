# HUD and level-loader refactor specification

## User request

Separate the HUD and level loading from main.lua, preserving gameplay and
accepted conversations. First share a plan. Change one thing at a time, avoid
unnecessary modifications, and **stop for the user's playtest before the next
implementation change**. Planning does not authorize implementing both at once.

## Baseline

Commit 9a69e89042988f914a80cb2b8d5e94f38a3558aa and GitHub tag
checkpoint-narrator-accepted. Working tree clean at planning. Last full run:
1559/1559 checks across 33 suites; user accepted conversations and finished 2.1.

## Scope and invariants

- Step 1: corner HUD extraction. Left controls/camera; right stage/lives/
  continues/active-only rocks. Preserve wording, coordinates, 12px nearest
  fonts, rounding, visibility, draw order and graphics-state restoration.
- Step 2, only after user confirmation: map/world construction extraction.
  Preserve maps, Tiled preprocessing, hazards, player spawn/fallback, camera,
  loading order and object/world references.
- Keep run budget, inventory carry, retries, game-state transitions, respawn,
  enemy/pickup reset, input, music and narrator lifetime rules unchanged.
- Leave pause/inventory/death/completion overlays and stage selector in place.
- No scene manager, enemy AI refactor, new mechanics, dialogue edits, map edits,
  dependency/tooling upgrades or unrelated renaming/formatting cleanup.
- Existing tests must retain their behavioral checks. Small adapters may be
  needed only where extraction changes an implementation detail.
- Human confirmation is mandatory between the two code changes. If a gate
  reveals a regression, fix that same extraction and repeat its verification.
- Save accepted steps as separate local commits. No automatic further push.

References: [handoff](../../01%20Main%20Docs/SESSION%20HANDOFF.md),
[accepted checkpoint](../../Checkpoints/CHECKPOINT_NARRATOR_ACCEPTED.md),
[test commands](../../../src/selftest/TESTING.md).
