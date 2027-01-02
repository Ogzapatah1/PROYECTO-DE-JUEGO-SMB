# Visual novel development roadmap

Revised after user feedback: prove the smallest playable story/gameplay loop
first, then expand the visual novel only where the escaped-creature story needs
it. This supersedes the earlier engine-first/separate-integration sequence.
**December 31, 2026** · [Milestone 1 is playable](../Systems/VISUAL_NOVEL.md).
The user approved the passage and chamber art. Review the choices and return
to play before milestone 2. The 2.4 fight and escape are now playable as a short test. The castle story now loads a basic solo 3.1 with the player decisions preserved. The transition and mounted route are now user-tested and accepted.

## First complete experiment

Basic2.4 castle → existing Mask Dude fight → two successful rock hits → boss
escapes through an opening → visual novel receives encounter data → player
listens/ignores and helps/declines → basic3.1 loads → rescued creature is an
optional vehicle if helped, otherwise ordinary solo play.

This complete loop is the minimum evaluation target. A separate story preview
is useful for debugging, but does not count as completing the experiment.
The basic VN remains reusable through data-driven scenes and a narrow mode
interface; it need not become a general-purpose framework before this works.

## Revised milestones

| Milestone | Playable result and gate |
| --- | --- |
| 1 — Playable STORY preview | STORY or V simulates the escape. Four illustrated backgrounds and three outcomes lead back to the caller. User tested and accepted the story. |
| 2 — Real castle-to-story-to-level loop | Implemented. The accepted 2.4 escape opens the story. All three outcomes now load a basic solo 3.1 and preserve decisions. User tested and accepted 3.1 and its story transition. |
| 3 — Play the consequence | Implemented first ride test. Rescue starts Pink mounted with a 25% higher jump and access to the richer upper route. Solo players take the lower route. User tested both routes and accepted them on January 2, 2027. |
| 4 — Tell this story well | Iterate writing, illustrated scenes and essential presentation after playing the whole loop. Add features only for demonstrated story/readability needs. |
| 5 — Stabilize the experiment | Test every branch, retries, input, resets, transitions and shared completion; user accepts before more content/framework work. |

Implement one milestone at a time and let the user play it before continuing.
Keep code/tests small. The first engine task should be visible and interactive,
not several tasks of invisible infrastructure. The first full loop should use
placeholder art and existing combat, not wait for a finished mutated boss.

## Basic castle encounter proposal

Reuse Mask Dude's existing five-HP implementation and hopping/chasing behavior.
Only the2.4 encounter instance gets an escape policy. Count two successful rock
hits (health5→4→3), then immediately reject further hits and enter escape. Do not
change global Mask Dude health, AI or the accepted1.4 boss.

Proposed opening: a visible dark recess in the back wall on continuous ground,
not a lethal floor gap. Player combat input and ordinary simulation pause once
escape begins; the boss uses a short scripted move/fade into that recess. Then
queue the narrative transition once. The encounter must take precedence over
ordinary stage-clear/contact logic during escape. The exact opening position,
retreat timing and visual cue remain prototype tuning.

Provide cherries before the fight and a safe arena; no mandatory new hazards.
The real second-mutation boss art/design can replace this placeholder later.
Do not claim Mask Dude is the finished castle creature.

## Interfaces to protect from the first prototype

- Platformer → VN: story ID plus encounterId, sourceLevelId="2.4", bossKind=
  "mask_dude", successfulHits=2, bossEscaped=true. Context is stable data, not
  live player/enemy/world/image references. Reserve optional facts, not a giant
  mandatory schema for future games.
- Shared progression: existing canonical decisions from document02. The
  controller owns one record; the VN writes validated choices into that record.
  Context and the resulting decisions have distinct roles.
- VN → controller: exactly one transition request targeting3.1. Preserve whether
  the player listened, rescued the boss and resolved the encounter. Companion
  availability derives from rescue; listening alone is insufficient.
- Controller → platformer: load actual3.1 successfully before committing its
  progression level, then spawn at most one companion if eligible. Lives,
  continues and stored inventory follow existing carry rules.
- Modes: only one updates/receives input at a time; a held confirm must not
  jump, shoot or choose twice after transition. Keep the HUD narrator separate.

## Smallest story and consequence

Placeholder illustrated scene: wounded creature tries to communicate. Choose
listen or leave. If listened, reveal an object lodged near the chest and choose
remove/help or decline. End with rescue or no-rescue and enter3.1. No-rescue
currently means leaving without assistance; final death/escape writing stays open.

Only one mount benefit initially, provisionally a longer jump. Reuse Mask Dude
appearance as a clearly temporary vehicle and existing player movement/collision
where practical. Use a simple wait/return-to-marker policy rather than follower
pathfinding. Every required gap is solo-completable; riding remains optional.
Do not replace a physical mount with a popup claiming that it was unlocked.

## Minimal scope and deferred work

Necessary now: image + readable text, intentional advance, two choices at a time,
branching, explicit decision flags, mode transition, real next-level consequence.
Use plain Lua content; reuse Display/Input/Music and existing level construction.
Keep initial lines short, validate references/effects and avoid duplicate effects.

Defer elaborate pagination/scrolling unless the authored scene needs it,
typewriter, portraits, fades/panel animation, voice acting, general scripting,
controller/mouse additions beyond existing controls, personality scores and
physical-mutation combinations. Do not rebuild the platformer or migrate engines.

Persistence for this experiment is in-memory within a run. Death/R/Continue in
that run preserve decisions; a genuinely new run clears them. No disk story-save
facility exists yet, and mid-scene R is not a platform reload command. Define
any later checkpoint/replay policy before implementing durable persistence.

## Evaluation and production value

Ask whether the scene is understandable, the creature believable, switching
feels natural and riding genuinely changes play. Both refusal and help routes
must be enjoyable. This is a more useful experiment than polishing a dialogue
engine independently of gameplay. A choice with a visible mechanical consequence
is a clearer pitch, but commercial success remains unproven.

Keep the larger corruption/source story open. Healing can relieve harm without
erasing the creature's unusual identity. Do not force a moral score or make the
solo route an inferior punishment. Final illustrations follow story testing.

[Revised implementation plan](../superpowers/plans/2026-12-29-visual-novel-engine.md).
The source briefs01–04 remain the broader design reference; this roadmap records
our revised implementation order and the Mask Dude placeholder experiment.
