# Session handoff — Session 3 in progress, December 29, 2026

## Session 3 current work

The user modified and **accepted level 2.1 and the mutant animations**. Preserve
that saved layout. A narrator now greets the player at level start and reacts
in bold red 0.8s after the first mutant enters view, with a brief text-only
shake. Dialogue and triggers are editable in `src/narration/levels.lua` and
reload with R. See [the narrator guide](../Systems/NARRATOR.md). Narrator playtest feedback
is pending; the earlier 2.1/animation acceptance remains established.

PixelLab parasite artwork has been imported. The user explicitly requested a
**2.1 test stage** with familiar encounters and the mutant halfway through.
That test is now implemented: select 2.1 or launch `--level=2.1`.
Parasite Dude walks/chases without jumps, takes five rocks, shows five HP
segments and fades away after defeat. Existing World 1 maps were preserved.
See [the test-stage guide](../Enemies%20and%20hazards/PARASITE_DUDE.md) for asset sizes, behavior, editing
and verification. The initial 2.1/animation playtest was accepted; narrator
feedback is pending.
The test does not change the story plan's corruption onset at 2.2.
Latest full implementation verification passed **1473/1473 checks across 32
suites**, including narrator and user-edited encounter compatibility. Opening
and red-warning renders were inspected. No commit/push was performed.

The following sections retain the Session 2 baseline and planned larger roadmap;
the earlier statement that no 2.x stage exists is superseded by this test.

> **Current direction — Session 2 close:** next develop **2.1–2.4** and more
> power-ups (including extra life). **From 2.2 onward**, harder enemies and
> less "cute", more "ugly" art make enemies/stages increasingly corrupted
> and harder as part of the story, after an SMB-clone-like opening. Future
> bigger monsters/stages require more pixel-art learning. [Agreed plan](../Levels/WORLD_2_AND_STORY.md).

## User acceptance and next objective

The user confirmed being **happy with the end monster in level 1.4 (Mask Dude)**
and **the whole behavior of the cherry power-up, inventory, lives and
continues/retries**. These are accepted baselines; further tuning is optional.

**Next session: start developing levels 2.1–2.4 and additional power-ups,
including extra life.** Starting **2.2 onward**, introduce harder enemies and
less "cute", more "ugly" art: enemies and stages become increasingly corrupted
and harder. This is part of the story: the game opens like an SMB-inspired clone,
then changes. The user will eventually need to learn more pixel art for the
bigger monsters and stages. Read [WORLD_2_AND_STORY.md](../Levels/WORLD_2_AND_STORY.md).

## Current playable baseline

- Four registered stages: **1.1, 1.2, 1.3, 1.4**. Saved TMX dimensions are
  80×11, 160×11, 150×11 and 128×11 respectively. Preserve the user's map edits.
  World 2 and the extra-life item are planned, not implemented.
- **Mask Dude:** near the final staircase of 1.4 at world (3712,256); original
  32×32 size, Dude patrol/chase, safe hops about every **2s while chasing**,
  continuous permanent ground and clearance required. No gap/double/wall jumps.
  **5 rock hits**, five enlarged health segments, hit reaction without knockback,
  final reaction/fade. Waits for camera entry. Respawn/reload restore full health.
  **The boss need not die to finish**: reaching the exit still wins.
- **Cherry:** picking one up with no active power immediately grants **30s** of
  rock throwing. Pickups while the timer runs go into inventory and do not extend
  it. After expiry/death/stage change, the next pickup can activate again.
  C throws one straight 16×16 rock per press, 0.35s cooldown; walls/enemies stop it.
  Dude/Owlet take one hit. A consumes a stored cherry to set the timer to 30s,
  during gameplay or pause. Tab displays the inventory and freezes the world/timer.
- **Lives and continues:** 3 lives initially + **two retries of 3 lives**, shared
  across the whole run (9 base lives). Inventory survives deaths, retries, reloads
  and level changes. Active power/projectiles end on death/reload/stage change.
  With lives left, respawn after 2s. At zero with retries, wait for **press r for
  retry / q to quit**. R spends one retry; Q ends the run. Final loss/Q displays
  large white **Game Over** for 3s, then clears inventory/world and returns to
  stage selection. Starting a new run restores 3 lives/2 retries and empty stock.
- **R while playing or after completion:** reload/repeat with lives, inventory
  and retries preserved. Continue and S/level selection keep the shared budget.
- **Display/HUD:** 512×288 internal view, **1280×720 at 2.5×**, nearest filtering.
  `lives: N` top right, active `rocks: Ns` below; debug information top left at
  12px. Relaunch for code changes; R reloads maps, not cached Lua modules.
- New placements use images from `assets/editor/visual_templates/` on the
  appropriate object layer. Cherry and Mask Dude go on **spawn**. Existing point
  markers still work; wholesale migration was not performed. TMX is the source,
  matching Lua is the runtime export; embed tilesets and detach templates.

## Next-session starting steps

1. Read this handoff and [the World 2/story plan](../Levels/WORLD_2_AND_STORY.md).
2. Outline 2.1–2.4, then start creating the stages and their progression.
3. Choose harder enemies/art for the **2.2** corruption onset; preserve readable
   cues and discuss larger-monster art/collision needs when relevant.
4. Define and begin an extra-life power-up; decide its art, activation, cap and
   interaction with retries before implementation. Other item types remain open.

Pixel-art/animation learning remains a supporting goal for bigger monsters and
corrupted environments, not an instruction to postpone all level work.

## Verification and closeout limits

- Last complete implementation run: **1355/1355 across 30 suites**, before the
  final cherry activation refinement.
- Latest affected run after that refinement: **225/225** in **powerups (98)**
  and **retries (127)**. Do not combine reports into a claimed new full-suite run.
- The user's acceptance above is separate from automated test evidence.
- This closeout changes documentation only. No fresh game tests or new gameplay
  implementation were performed for closing the session.
- Work remains local/uncommitted; no commit/push/synchronization is claimed.

See [Session 2 summary](../Sessions/SESSION_2026-12-27.md), [progress](../01%20Main%20Docs/PROGRESS.md),
[decisions](../01%20Main%20Docs/DECISIONS.md), [Mask Dude](../Enemies%20and%20hazards/MASK_DUDE.md), [cherry](../Systems/CHERRY_POWERUP.md),
[lives/retries](../Systems/LIVES_AND_RETRIES.md), [Tiled](../Levels/TILED_GUIDE.md) and
[test guide](../../src/selftest/TESTING.md). Accumulated pre-close notes are retained
in [the archive](README.md).
