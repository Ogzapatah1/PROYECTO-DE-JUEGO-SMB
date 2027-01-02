# Project progress — Session 2 closed

> **Current direction — Session 2 close:** next develop **2.1–2.4** and more
> power-ups (including extra life). **From 2.2 onward**, harder enemies and
> less "cute", more "ugly" art make enemies/stages increasingly corrupted
> and harder as part of the story, after an SMB-clone-like opening. Future
> bigger monsters/stages require more pixel-art learning. [Agreed plan](../Levels/WORLD_2_AND_STORY.md).

Closed December 27, 2026. **The user accepts Mask Dude at the end of 1.4 and the
whole cherry, inventory, lives and continues/retries behavior.** Next: develop
**2.1–2.4** and more power-ups, including extra life.

Starting **2.2 onward**, harder enemies and less "cute", more "ugly" art begin
the game's increasing corruption. Enemies and stages become more corrupted and
harder as part of the story, after an opening that resembles an SMB clone.
The user will need more pixel-art skills for future bigger monsters/stages.
See [WORLD_2_AND_STORY.md](../Levels/WORLD_2_AND_STORY.md).

## Implemented and accepted foundations

| Area | Current implementation |
| --- | --- |
| Player/world | Move/run/variable jump, animations, gravity, STI maps, bump collision, bounded camera |
| Display/HUD | 512×288 logical view, 1280×720 (2.5×); lives top right, readable 12px debug information |
| Menus | Four-column/three-row stage selector; 1.1–1.4 playable; Continue/Repeat/S selector/Quit completion flow |
| Pause | Tab freezes gameplay/timers and displays inventory; A can activate stored cherry during pause or normal play |
| Enemies | Dude avoids gaps; Owlet walks off them and waits for camera entry; both take one rock |
| Mask Dude | Accepted optional 1.4 boss, 5 hits, safe chase jumps every 2s, five health segments, Hit/fade; exit does not require defeat |
| Hazards | Spikes, swept rotating fire bars, moving decks, proximity crushers, returning crumbling decks, castle lava |
| Cherry | Inactive pickup starts 30s immediately; active-time pickups go into inventory without timer extension |
| Projectile/inventory | C straight rocks, A stored activation, generic inventory preserved across deaths/retries/reloads/levels |
| Run rules | Three lives plus two shared retries, explicit R/Q at zero, 3s white Game Over then clear stock and selector |
| Tiled | New visual templates including cherry/Mask Dude; legacy points still supported; TMX source → embedded/detached Lua export |
| Audio | Selector/main/castle music routing; sound effects remain backlog |

## Level-design status

- **1.1:** 80×11. Previously accepted as good; preserve the user's later edits.
- **1.2:** 160×11. Previously accepted; preserve the user's expanded encounters.
- **1.3:** 150×11. User-edited crusher/crumbling layout; no new whole-level
  acceptance is inferred from this close.
- **1.4:** 128×11. Castle previously accepted; its end monster Mask Dude is now
  explicitly accepted. Keep current terrain, encounters and boss as baselines.
- **2.1–2.4:** next development objective; not yet registered or implemented.
  Exact encounter counts are editable map design, not engine requirements.

## Next session

- [ ] Start designing and developing **2.1, 2.2, 2.3 and 2.4**.
- [ ] Introduce harder enemies and the less-cute/uglier corruption direction
  **from 2.2 onward**, with readable cues and deliberate difficulty progression.
- [ ] Define and start **extra-life** and other selected power-ups; decide item
  art, activation, life caps and interaction with retry rules first.
- [ ] Grow pixel-art/animation/tileset skills for **bigger monsters and stages**;
  use the asset needs of the new world to guide focused learning.
- [ ] Test new content and progression without regressing accepted systems.

## Background backlog

Optional 1.3 tuning, sound effects, score/collectibles, further gameplay UI,
SceneManager when useful, and a deliberate worktree review/commit when requested.
Pendulum ball and lava jet remain unselected concepts. No automatic migration of
the existing point placements was approved or performed.

## Validation at close

Last full run: **1355/1355 across 30 suites**, before the final cherry pickup
refinement. Latest affected run after it: **225/225**, powerups 98 + retries 127.
User acceptance is separate from automated coverage. No fresh game tests were
run for this documentation-only close; no commit/push is claimed.

[Session handoff](../01%20Main%20Docs/SESSION%20HANDOFF.md), [Session 2 summary](../Sessions/SESSION_2026-12-27.md),
[decision history](../01%20Main%20Docs/DECISIONS.md), [prior accumulated progress](PROGRESS_before_close_2026-12-27.md).
