# Mutated Owlet — level 2.2 behavior plan

**User-approved direction; not implemented.** Use a simple, readable
**walk → warning → committed charge → recovery** cycle to distinguish this
mutation from Parasite Dude's steady pursuit. Exact tuning and art are open.

| State | Intended behavior | Player opportunity |
| --- | --- | --- |
| Walk | Familiar Owlet-like movement before engaging | Recognize the creature and approach |
| Warning | Stop and visibly tense before rushing | Notice the tell and prepare a dodge |
| Charge | Short, fast horizontal rush in a committed direction; no mid-charge turning/homing | Jump over it or move clear |
| Recovery | Stop, droop/catch breath, then resume the cycle | Attack or safely pass |

Lock and communicate the charge direction before the rush. Precisely when
target direction is sampled remains tuning work. About half a second of warning
is a **prototype starting point**, not a fixed requirement. Charge speed/range,
recovery time, engagement distance and cooldowns still need playtesting.

## Keep the first prototype small

Reuse current enemy movement, collision and state timers where practical.
Start without additional projectile, jump or pathfinding systems. Walk/run art
may cover locomotion; warning/recovery can initially use distinct held poses.
Prototype the behavior before investing in a complete PixelLab animation set.
Choose custom warning/recovery art after confirming readability in motion.

Art design/frame size, colliders, HP, hit/death behavior, wall response, cliff
rules and whether recovery changes vulnerability remain open. **Recovery is
an attack/pass opportunity, not an approved recovery-only damage rule.** Do not
automatically inherit Parasite Dude's five HP or ordinary Owlet's cliff behavior.
Confirm these choices before arena integration and preserve existing enemies.

## 2.2 level progression

Apply the user's standard level-design structure to this behavior:

1. **Introduce:** one Owlet on broad, forgiving ground with room to read the tell.
2. **Develop:** require more deliberate positioning/dodge timing.
3. **Harder test or twist:** combine the learned charge with one familiar obstacle;
   exact obstacle/layout is not selected. Avoid stacking unrelated new mechanics.
4. **Closure:** let the player demonstrate mastery and provide a quieter release.

Mutation supplies the unfamiliar behavior while the progression teaches it.
This is a planning outline, not an authored map. No 2.2 level/art/behavior code
has been created by this documentation update.

## Connection to the larger arc

Reading a warning and noticing exhaustion can become recurring player skills.
Here recovery may invite attack; the ultimate source encounter may instead
invite observation and contact. Later encounters must clearly teach that a
different response is possible. Do not expect the final non-attacking resolution
to follow automatically from repeatedly rewarding attacks during recovery.

The ultimate source is not automatically the 2.4 castle boss. Early tutorial
narration in 1.1 and trust through 1.4 are now implemented and user-approved,
alongside the shared shock in 2.1. Preserve them during modularity cleanup.
Then plan 2.2–2.4, retaining normal 2.3 and the second-mutation Dude boss in 2.4.

[Story/progression](WORLD_2_AND_STORY.md), [handoff](SESSION.md),
[art workflow](ANIMATION_LEARNING_PLAN.md).
