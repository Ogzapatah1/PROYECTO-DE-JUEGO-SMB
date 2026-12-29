# World 2 and the corruption story

User-confirmed direction at **Session 3 close, December 29, 2026**. This
supersedes Session 2's onset at 2.2: **mutation begins in the finished 2.1**.

## Premise and player expectations

Something evil or corrupting is affecting the world and mutating its creatures.
The player initially knows nothing. **1.1–1.4** establish cute characters,
familiar platforming, mechanics and expectations. **2.1 starts breaking those
expectations** through larger, uglier, stronger versions of familiar enemies.
Preserve the accepted World 1 maps and mechanics.

This change is narrative, not just a difficulty curve. Keep the original
creature recognizable and movement, attacks and collision readable.

## Confirmed World 2 pacing

| Level | Direction | State |
| --- | --- | --- |
| **2.1** | First mutation reveal: Parasite Dude, two waves and narrator reactions | **Finished and accepted** |
| **2.2** | Mutated Owlet: **warning → committed charge → recovery** | Behavior direction chosen; not implemented |
| **2.3** | **Return things to normal**, leaving player and narrator uncertain | Planned; not implemented |
| **2.4** | Castle with a **second, more mutated Dude Monster as final boss** | Enemy direction chosen; not implemented |

Do not replace this with uninterrupted escalation. Normal 2.3 is a deliberate
part of the mystery. No hidden infection or surprise mutant at its exit has
been selected.

## Two design tracks: structured platforming and mutation

The user is developing two tracks together:

1. **Standard platformer progression:** introduce a mechanic, develop its
   challenge, give a harder test or twist, then provide closure.
2. **Mutation/story progression:** familiar creatures and expectations change,
   the narrator's certainty breaks and the world's danger gains significance.

These tracks coexist and can create tension at first. Mutation should initially
fit within readable teaching/test/closure structures, not merely interrupt them
with text. Over the longer game it becomes severe and dangerous enough to take
precedence, leading to **difficult exploration stages** and the eventual source
encounter. Specific exploration maps/systems are not chosen or implemented.
The planned normality of 2.3 still stands; takeover is not monotonic in every level.

The possible final observation/non-attacking resolution changes the purpose of
skills learned earlier. After transformation, the final creature should become
useful or life-supporting in its world; exactly how the player experiences that
aftermath remains open. Keep the resolution readable and earned through play.

## Chosen 2.2 enemy behavior

Mutated Owlet uses **walk → visible warning → short committed charge → recovery**.
It stops/tenses before rushing, does not turn mid-charge, then stops/catches
its breath. Players can dodge/jump and use recovery to attack or pass. This
distinguishes it from continuous pursuit without requiring complex new systems.
Prototype first; reuse locomotion and held poses where useful.

Exact speeds/timings, HP, art/size, wall/cliff rules and vulnerability are open.
Recovery-only damage is not selected. Reading exhaustion may support the longer
theme, but future encounters must teach the alternative to attacking before the
ending relies on observation. [Full Owlet plan](MUTATED_OWLET_PLAN.md).

## Narrator and longer arc

**The narrator is introduced in 1.1, before 2.1, and the conversations are now
user-approved.** The user edited the text and confirmed that tutorials through
1.4 build trust and the red/bold shaking warnings in 2.1 produce shared shock.
Preserve the approved wording/pacing and current maps/behavior.

| Stage | Narrator role in the accepted conversations |
| --- | --- |
| 1.1 | Conventional, reassuring tutorial guide; teach movement/run/jump as needed |
| 1.2 | Brief dependable guidance for hazards and timing |
| 1.3 | Recognize growing competence; encourage independence |
| 1.4 | Familiar encouragement through the castle |
| 2.1 | Established confidence breaks; narrator and player share initial shock |

Teach one action at a time shortly before it is useful, using short contextual
lines rather than a control dump. Build trust through reliable practical help
and small reactions; avoid premature ominous clues. Exact dialogue and trigger
placements are now authored and user-approved. Preserve accepted levels and
narration. See [narrator guide](NARRATOR.md).

The existing 2.1 opening, "Well, it seems that you are getting used to this
world...", becomes a continuation of that relationship. The role develops from
teacher to familiar companion, fellow witness and later someone with difficult
knowledge. Practical guidance can remain reliable while understanding of the
corruption is uncertain. As mutations appear, the narrator may
**hint at knowing more** than the player. Later they may confess **what they
think is happening**; this need not be complete or reliable knowledge.

The narrator initially proposes exploring **more mutated, uglier and dangerous
regions** to **find and destroy the source of evil**. This is the characters'
initial understanding, not the story's final answer. Later they discover that
the source cannot simply be destroyed and must consider alternatives.

**Updated thematic direction:** the player learns to understand and transform
the mutation source into something life-supporting rather than eliminate it.
The journey can evoke confronting/integrating the "shadow": unwanted traits,
desires or behaviors that become harmful when denied or poorly managed.
This is an artistic metaphor, not a clinical claim or a requirement to explain
the theme literally. The adventure should remain satisfying on its own.

Story should motivate gameplay goals and ultimately change how the player
approaches the source. The narrator's original certainty can give way to
recognizing an incomplete understanding; exact dialogue remains open.

The source, origin, narrator identity, reason for withholding information,
confession wording/timing and final confrontation are undecided. Do not assume
guilt or a specific villain. Environmental corruption mechanics, restoration,
clues and new attacks discussed as possibilities are not yet approved features.

## Possible ending: understanding and transformation

The user proposed a final encounter where the player **avoids the source's
attacks**, notices its exhaustion and **observes without attacking** during
that opening. The source can then relax, speak a little and, through being
noticed/understood in this state, transform its destructive mutation power
into something that supports life.

This is the **preferred ending direction and a possible encounter structure**,
not a finalized boss script. Exact phases, timings, player inputs, dialogue,
transformation art and conditions remain undecided and unimplemented. This
later game's final confrontation is **not automatically the 2.4 castle boss**;
that boss's current planning scope remains unchanged.

Design considerations for later prototyping:

- Make restraint/observation legible through feedback and earlier opportunities
  to learn, rather than require unexplained inactivity after teaching combat.
- Let surviving attacks and noticing a change use the player's existing skills.
  Observation need not mean passively accepting damage.
- Allow the source to respond and participate; exhaustion opens a possibility
  for contact rather than proving that force itself solves the problem.
- Redirect or integrate the power instead of equating unwanted parts of the
  self, frightening appearance or difference with something to erase.
- Specific ideas such as attacks restarting a defensive cycle, growths becoming
  supportive structures or a narrator apology are **options**, not fixed rules.

Earlier implemented combat/death mechanics and accepted 2.1 remain intact.
No pacifist requirement for every enemy or universal rule that observation
resolves danger is established by this particular ending.

## Implemented first mutation and narration

Parasite Dude has cyan skin, one large eye and purple/pink parasite growths.
PixelLab supplied six-frame right-facing walk/run animations. Original export:
64×64 cells; runtime: losslessly cropped, aligned 48×48 frames. Visible art is
about 35×40–42px; terrain body 40×48; contact box 28×40. It patrols/chases without
jumping, takes five rocks, shows five health segments and fades/removes on death.
These rules do not automatically apply to future Owlet or boss mutations.

Current 2.1 narrator lines:

1. "Well, it seems that you are getting used to this world..."
2. First wave: "Wait... that wasn't supposed to be here!"
3. Second wave: "There is something seriously wrong here..."

Warnings follow a 0.8s visibility delay, bold red text and brief text-only shake.
The panel is dark brown at 62% opacity. Messages/triggers are editable in
src/narration/levels.lua. Spawn-X filters distinguish the two waves; R reloads
data. See [narrator guide](NARRATOR.md).

## Next session: early narrator, then 2.2–2.4 and the two mutations

1. Preserve the accepted **1.1–1.4** trust arc and **2.1** shock. Before adding
   richer enemy behavior, make small tested modularity improvements as planned.
2. Preserve finished 2.1; outline mutated Owlet → normal interlude → castle boss.
3. Prototype **mutated Owlet for 2.2** with the chosen warning/committed-charge/
   recovery cycle. Decide tuning, wall/cliff rules, HP, silhouette/size and art
   needs; introduce/develop/test/close the behavior through the level.
4. Develop **second-mutation Dude for the 2.4 final boss**. Exact size, HP,
   attacks, animations, arena and defeat/exit rules remain open.
5. Reuse reference → PixelLab → PNG/JSON → frame alignment → focused game test.
   Prefer free-tier features; check credits/availability before generating.
   No paid subscription or upgrade is authorized.
6. Review visible size, colliders, foot baseline, Tiled anchor, camera visibility
   and clearance explicitly for each new enemy.

Only **1.1–1.4 and 2.1** are registered. Extra life/other power-ups remain
backlog, with art, activation, cap and retry interactions undecided.

[Handoff](SESSION.md), [Session 3](SESSION_2026-12-29.md),
[art plan](ANIMATION_LEARNING_PLAN.md), [progress](PROGRESS.md).
