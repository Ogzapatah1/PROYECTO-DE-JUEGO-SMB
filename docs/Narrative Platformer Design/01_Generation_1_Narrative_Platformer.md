# Generation 1 — Narrative Platformer
**Design brief for the existing LÖVE2D project | December 2026 | Draft for implementation planning**

## 1. Purpose and creative direction

Build a small, enjoyable retro-inspired 2D platformer that integrates illustrated, interactive storytelling and makes at least one narrative decision materially change subsequent platforming gameplay. This is the first complete expression of a much larger creative vision: a world affected by mutation, a protagonist who can choose how to relate to that world, and transformation as both an opportunity and a cost.

The project is not intended to recreate an existing game. Classic platformers and games such as Celeste, Fable and Undertale are conceptual references for movement, emotional storytelling, consequences and alternatives to confrontation, not templates for their assets, characters or levels.

**Core promise:** Your choices do not just change the story; they can change how you play the next level.

**Generation 1 design priorities:** enjoyable platforming, emotionally convincing illustrated storytelling, a small number of explicit decisions, specific mechanical consequences, and a finished demo.

## 2. Why this generation comes first

The longer-term concept includes persistent psychological dimensions, physical mutations, adaptive creatures, and a world that responds to accumulated player behavior. Those are compelling future systems, but they multiply art, coding and testing demands. Generation 1 deliberately uses a mostly linear structure with a local branch and reconnection.

This allows the developer to practice level design, movement, combat, boss design, sprite animation, narrative composition, illustration, dialogue, music, state management and playtesting without attempting an entire systemic narrative game at once.

The conventional platformer route must be genuinely fun on its own. The narrative route is an invitation to engage differently, not a requirement to accept a philosophical message.

## 3. Representative story: the mutated castle boss (Level 2.4)

### 3.1 Platforming introduction
The protagonist traverses a castle, encounters enemies and reaches a mutated boss. Its aggressive behavior seems to confirm that it is a dangerous adversary. The player fights it using the existing platforming and combat mechanics.

Near defeat, the creature escapes into a deeper part of the castle. This is an authored encounter event, not an ordinary boss death. The sequence transitions to the graphic novel mode when the protagonist pursues it.

Optional foreshadowing: the creature briefly guards its chest, retreats unexpectedly, or makes sounds that seem almost communicative. Do not reveal the entire explanation before the discovery.

### 3.2 Graphic novel sequence: listen or ignore

The protagonist finds the creature wounded and attempting to communicate. Present an explicit choice:

- **Listen:** lower the weapon and hear it out.
- **Ignore:** continue the confrontation without attempting to understand it.

If the protagonist listens, they discover that the creature is asking for help. A foreign object is lodged near its chest and contributes to its suffering. Present a second choice: remove the object or decline to help.

Helping causes a reduction in the creature's harmful mutation. It becomes an ally and offers to carry the protagonist in the following stage.

The originally discussed artistic consequence is that contact with the object could also mutate the protagonist. Preserve this narrative possibility. For this first demo, it can be a single illustrated visual detail or a recorded event, without requiring a full mutation system, new hitboxes, or a complete alternative sprite sheet.

If the player ignores the creature or declines to help, they continue without its assistance. Whether the confrontation ends with the creature's death, escape or another resolution is an authoring decision to finalize before production; none is needed to prove the mechanical branch. Do not silently introduce a forced second boss fight.

### 3.3 Level 3.1: two ways to traverse a shared stage

| Decision at 2.4 | Immediate consequence | Level 3.1 |
|---|---|---|
| Ignore | No revelation or rescue | Standard solo platforming |
| Listen, decline | Discovery without rescue | Standard solo platforming; narrative knowledge preserved |
| Listen, help | Creature rescued; ally unlocked | Companion is available to ride; player may still travel on foot |

The solo route is the baseline: satisfying movement, jumps, obstacles and combat. The companion route introduces a real mechanical difference such as larger jumps, more forgiving traversal, or an accessible alternate route. Select one signature companion benefit first. Avoid implementing every possible ability.

The companion route should feel rewarding, easier in relevant sections, and still interesting. A suggested trade-off is that a large companion cannot fit through certain passages, requiring the protagonist to dismount. This is optional for the first demo; the solo route must remain traversable in any case.

Both paths eventually reconnect at an authored shared resolution. Preserve the choice in the game state for later dialogue or future content.

## 4. Design boundaries

### In scope
- Existing LÖVE2D platforming foundation, improved as needed.
- One representative boss encounter.
- Illustrated scenes, speaker/dialogue text, advance and selectable choices.
- Explicit branch flags and state transitions.
- A companion derived from the rescued boss's design, available only after rescue.
- A shared next-stage map, with authored variation.
- Complete playable start-to-finish demo and restart behavior.
- Basic saved progression if the existing project supports it, or explicit demo session persistence.

### Out of scope for Generation 1
- Persistent four-dimensional psychological scoring or behavior inference.
- Procedural creature reactions, village reputation simulation, multiple body types.
- Arbitrarily combinable physical mutations or a skill tree.
- Fully separate level campaigns, many endings, narrative editor, elaborate dialogue scripting language.
- Large volumes of art, optional systems, or engine rewrites that are not necessary for the slice.

A future feature belongs in the implementation only when it serves a concrete gameplay requirement and the current slice is working.

## 5. Design and production principles
1. Build the conventional platforming experience first; ensure it is enjoyable without story branching.
2. Develop the visual novel as a reusable but modest state inside LÖVE2D, not a second standalone game.
3. Author story content separately from UI code using simple Lua tables (JSON is an option if already supported).
4. Use explicit decisions and derived unlocks, not speculative global personality scores.
5. Reuse environments and character designs; reduce animation work with carefully selected illustrated scenes.
6. Prioritize clarity, emotional authenticity, responsive controls, and suitable pacing over feature count.
7. Use original or appropriately licensed artwork and audio. Static illustrated panels are suitable for the narrative; animated sprites remain necessary for platforming.
8. Make every required path completable. A narrative decision should never corrupt the game state or strand the player.

## 6. Suggested initial content budget
A target, not a rigid requirement: 1 playable protagonist, 2 environments, 2–3 ordinary enemy types, 1 boss reused as a companion design, 6–10 illustrations, 1 major consequential decision, 1 short shared ending, and a curated original soundtrack. Placeholder art is acceptable during integration; final slice quality is the priority before expanding scope.

## 7. Success criteria
- The solo platforming route is responsive, readable, and enjoyable.
- The player understands why the creature was suffering without unnecessary exposition.
- The narrative choices are understandable and voluntary.
- The rescue genuinely changes the next stage: the player can mount and use the creature's distinctive movement.
- Both solo and companion routes can reach the same conclusion.
- The change from platformer to graphic novel and back is clean and coherent.
- Restarting or reloading follows the intended persistence rules.
- Testers can explain the emotional and mechanical consequence without developer coaching.

## 8. Instructions for the receiving Codex project
Treat this document as a design brief, not a directive to overwrite existing architecture. Inspect the repository, existing states, collision/movement systems, assets, input, save/checkpoint behavior and level format first. Reuse working components and propose minimal changes. Identify assumptions and unresolved artistic decisions before implementation. Do not implement the future systemic vision until the vertical slice is accepted.

Companion documents:
- 02_Interactive_Visual_Novel_Engine.md: implementation order and shared state contract.
- 03_Vertical_Slice_Integration.md: end-to-end sequence and tests.
- 04_Themes_and_Future_Adaptive_Gameplay.md: artistic themes and deferred systems.
