# Project progress — January 2, 2027

**Both 3.1 paths are user-tested and accepted.** The castle story, decision carry,
mount and route split are the working baseline. Fresh 2,365/2,365 in 43 suites.
Restore tag is checkpoint-level-3-1-accepted.

## Castle Encounter · milestone 1

- [x] Organize guides by category and add the [documentation index](../README.md).
- [x] Launch an illustrated story from STORY or V and resume the previous mode.
- [x] Support three outcomes, fresh preview decisions and dialogue reload with R.
- [x] Document dialogue, speaker, choice, background and portrait editing.
- [x] User approved the dark passage and chamber with the blood trail and chest wound.

The HUD and loader refactors passed user review. The accepted 2.2 Owlet and
2.3 calm interlude are saved at `checkpoint-level-2-2-accepted` and
`checkpoint-level-2-3-accepted`. Preserve the edited narrator and maps.
[Session record](../Sessions/SESSION_2026-12-31.md).

## Earlier work on 2.1

- [x] Explore three corrupt Dude concepts; user selected Parasite Dude.
- [x] Prepare exact 48×48 transparent front/right PixelLab references.
- [x] Import PNG/JSON with rotations and six east walk/run frames.
- [x] Preserve source export; crop/align lossless 48px runtime art.
- [x] Implement larger grounded mutant: five HP, health bar, hit feedback,
  cliff avoidance, camera activation, fade/removal and reset.
- [x] Create 2.1, then preserve the user's edited/accepted layout and two waves.
- [x] Fix 2.1's missing Tiled export target.
- [x] Add reusable per-level narrator with timed/position/visibility triggers.
- [x] Add opening text, two delayed bold-red warnings and subtle caption shake.
- [x] Tune panel to dark brown, 62% opacity.
- [x] Confirm mutation onset at 2.1 and the narrator/source long-term story.

## Existing foundations

Player movement/run/variable jump, bump collision, STI/Tiled, camera, 512×288
rendering at 1280×720, selector, pause/inventory, cherry/rocks, lives/retries,
Dude/Owlet and accepted Mask Dude remain implemented. Shared spikes, fire bars,
moving/crumbling decks, crushers and lava remain reusable. Visual templates
now include Parasite Dude.

## Level status

| Level | State |
| --- | --- |
| 1.1 | Previously accepted; preserve later user edits |
| 1.2 | Previously accepted; preserve expanded encounters |
| 1.3 | User layout; no new whole-level acceptance claimed |
| 1.4 | Accepted castle and Mask Dude baseline |
| **2.1** | **Finished and accepted**, first mutations, two waves and narrator |
| 2.2 | User-tested and accepted: mutated Owlet, warning effects, charge/recovery and denial dialogue |
| 2.3 | User-tested and accepted calm return to normal |
| 2.4 | Fight and three-health escape accepted. Pursuit narration, restored controls and fade into the castle story implemented, ready for playtest. |
| 3.1 | Two routes implemented. Rescue starts mounted with a 25% higher jump and access to the upper route. Solo play takes the harder lower route. User tested and accepted both paths. |

## Next session

- [x] User tested and accepted all STORY paths and switching back to gameplay.
- [x] User accepted the 2.4 fight, pursuit and automatic story. The story now loads 3.1 with decisions intact. The user accepted this transition and both 3.1 routes.
- [x] User tested the rescued creature vehicle and accepted both 3.1 routes.
- [ ] Revisit second-mutation Dude art and combat after testing the story loop.

[Roadmap](../Narrative%20Platformer%20Design/05_Development_Roadmap.md)

## Longer narrative and backlog

The standard platformer progression and mutation develop together. Mutation
gradually becomes severe/dangerous enough to take precedence, leading to hard
exploration stages and the possible observation/transformation ending. Normal
2.3 remains deliberate. The final transformed creature should become useful
or life-supporting; exact aftermath gameplay and exploration systems are open.

An evil/corrupting influence affects the world. The narrator hints at recognition,
later may share what they think is happening. The player eventually explores
worse-mutated regions initially to find/destroy the source, as the narrator
suggests. Later destruction proves insufficient/impossible; the direction is
to **understand and transform the source into something life-supporting**.
Possible final encounter: evade attacks, observe during exhaustion without
attacking, allow relaxation/dialogue and transformation. Exact cause, narrator
motivation, revelations and ending mechanics remain undecided/unimplemented;
this does not assign the ultimate ending to the 2.4 boss.

- [ ] Later prototype a readable alternative to attacking the ultimate source;
  preserve this long-term direction while keeping the castle playtest first.

Extra life/other power-ups remain unimplemented backlog with activation, cap,
art and retry rules open. Other backlog: sound effects, score/collectibles,
optional 1.3/UI tuning, SceneManager when needed and a deliberate commit review.

## Verification at close

December 31, 2026 · **2,170/2,170 across 40 suites**, exit 0, stderr empty.
[Testing guide](../../src/selftest/TESTING.md).

## Earlier narrator results

Latest accepted-conversation run: **1559/1559 across 33 suites**, stderr empty.
Source: Tests Results/narrator_accepted_full_stdout.txt. New snapshot/tag:
checkpoint-narrator-accepted. Earlier first-pass and closeout totals follow.

Post-checkpoint World 1 dialogue run: **1565/1565, 33 suites** (84 tutorial
checks), stderr empty. Source: Tests Results/world1_narration_full_stdout.txt.
Engine/map files match the saved checkpoint; current narration additions are
local/uncommitted. Historical closeout results follow:

Last full run: **1473/1473, 32 suites**, before final second-wave narration.
Latest affected run afterward: **229/229**, narrator 48 + Parasite Dude 69 +
Mask Dude 81 + pause 31. Separate runs, not a combined full total. No game tests
rerun or commit/push for this documentation-only close.

[Handoff](SESSION%20HANDOFF.md), [Session 3](../Sessions/SESSION_2026-12-29.md), [decisions](DECISIONS.md).
