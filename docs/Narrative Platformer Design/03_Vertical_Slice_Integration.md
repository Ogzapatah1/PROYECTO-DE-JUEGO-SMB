# Vertical Slice — Castle Encounter to Shared Resolution
**Generation 1 development and integration plan | December 2026**

## 1. Purpose

Demonstrate the entire promise of the narrative platformer in a short finished sequence: enjoyable action, an emotionally meaningful revelation, a player decision, an observable mechanical consequence, and a satisfying ending shared by both paths.

A vertical slice is a small end-to-end product experience, not a collection of isolated technical experiments. A suggested target is 20–30 minutes once polished, but a shorter coherent experience is preferable to a long unfinished one. The demo can begin directly in the castle (level 2.4); chapters before it need not exist.

Use the existing LÖVE2D codebase and functioning platforming systems. See 01_Generation_1_Narrative_Platformer.md for scope and 02_Interactive_Visual_Novel_Engine.md for the shared state and narrative contract.

## 2. Five-part sequence

### Part 1 — Traditional platforming in Level 2.4
**Player experience:** Move through the castle, overcome enemies, gaps and obstacles, and reach the boss chamber. The player initially experiences the familiar conventions of a traditional platformer.

**Implementation:** Reuse movement, collisions, camera, level map, ordinary enemies, health/checkpoint system and combat. Make one compact castle section polished. The route should remain satisfying regardless of future decisions.

**Narrative signals:** Optional clues in scenery or enemy behavior about mutation and suffering, without obvious instruction to choose compassion.

**Exit:** Boss arena activated and any normal checkpoint recorded.

### Part 2 — Boss encounter and escape
**Player experience:** Fight the mutated boss. Near its defeat it escapes, leading the protagonist deeper into the castle.

**Implementation:** Trigger one escape event at an authored health threshold or fight completion point. Disable further damage to the escaping boss, prevent death/loot logic from firing incorrectly, play a brief movement or fade, and set decisions.castleBossEscaped = true. Freeze gameplay on transition and request graphic novel mode.

**Exit:** The story starts at the pursuit scene exactly once. It should not run during active combat or trigger each frame.

### Part 3 — Interactive graphic novel
**Player experience:** The protagonist pursues the creature, notices that it is trying to communicate, and chooses to listen or ignore. Listening reveals an object near its chest. A second choice offers help or refusal. If helped, the creature's harmful mutation subsides and it becomes an ally.

The protagonist touching the object can also be illustrated as a small physical change, if desired; no gameplay mutation system is needed in this slice. The conclusion when not helping is left to the author's final writing decision (the engine should not assume a kill or force another fight).

**Implementation:** Use content-driven scenes, dialogue, illustration and selection. Confirming choices updates shared flags. At a terminal scene set castleEncounterResolved = true and request loading of 3.1. Release or pause narrative input before the next state resumes.

**Exit:** Both paths go to level 3.1; the helper path unlocks the companion. Listening alone does not unlock it.

### Part 4A — Level 3.1, conventional solo route
**Player experience:** Traverse a full, enjoyable stage with standard movement, jumping and optional enemies. The player is not punished with a deliberately inferior game for declining help.

**Implementation:** Load the shared 3.1 map with ordinary player physics and no castle companion. Design every required segment around attainable solo movement and valid checkpoints.

**Exit:** Reach the shared goal using ordinary mechanics.

### Part 4B — Level 3.1, companion route
**Player experience:** The rescued creature is available to mount. A clear prompt offers riding as an option. The creature makes some obstacles easier or opens an authored route, offering a distinctive gameplay experience. The player can still travel on foot.

**Implementation:** Spawn the companion at a safe authored location. Add mount/dismount controls, a rider attachment, mounted collision/movement, and one signature traversal benefit (e.g. longer jumps). Reuse the boss art/design where practical; its companion animation needs may differ. Make at least one sequence clearly demonstrate the benefit.

If the companion is too large for a corridor, the player can dismount and use normal movement. This is a suggested optional trade-off for the slice, not a requirement to build complex physical mutations. Ensure that the mount never traps the player, clips into a wall on dismount, or invalidates a checkpoint. Decide whether the creature waits, follows, or returns to a safe marker; a simple authored spawn/wait behavior is preferable to complex AI.

**Exit:** Reach the same goal as the solo route; mounting is optional rather than required to complete the level.

### Part 5 — Shared resolution
**Player experience:** Both paths reconverge and conclude the demo with a short memorable emotional beat. A small line or illustration can acknowledge rescue or non-rescue, without needing a separate ending campaign.

**Implementation:** A common goal trigger requests a brief closing scene or completion screen. It reads the same flags and selects optional contextual text. No branch should require a different final map. Preserve story decisions; present explicit completion, restart and exit options.

**Definition of complete:** All three choice routes (ignore; listen/decline; listen/help) reach the shared resolution, and the companion route visibly changes play.

## 3. Flow diagram

```mermaid
flowchart TD
  A[Part 1: Castle platforming 2.4] --> B[Part 2: Boss escapes]
  B --> C[Part 3: Graphic novel pursuit]
  C --> D{Listen?}
  D -- No --> E[No rescue]
  D -- Yes --> F[Reveal lodged object]
  F --> G{Help?}
  G -- No --> E
  G -- Yes --> H[Rescue and unlock companion]
  E --> I[Part 4A: Level 3.1 solo]
  H --> J[Part 4B: Level 3.1 optional mount]
  I --> K[Part 5: Shared resolution]
  J --> K
```

## 4. Communication between engines

Treat platforming and graphic novel as two game modes sharing one progression record. The controller mediates mode transitions. Narrative effects and gameplay interpretation are separate concerns.

```mermaid
sequenceDiagram
  participant P as Platformer
  participant C as Controller
  participant S as Shared state
  participant N as Graphic novel
  P->>S: Set castleBossEscaped
  P->>C: Request narrative castle encounter
  C->>P: Pause/deactivate
  C->>N: Enter story with state
  N->>S: Record listen/rescue/companion unlock
  N->>S: Mark encounter resolved
  N->>C: Request platformer level 3.1
  C->>P: Load 3.1 with shared state
  P->>S: Read companion unlock
  P-->>C: Level loaded successfully
  C->>S: Commit currentLevel
  Note over P,N: At the goal, controller can request the closing scene
```

### Single source of truth
Use the canonical names from document 02.

| Field | Ignore | Listen, decline | Listen, help |
|---|---|---|---|
| decisions.castleBossEscaped | true | true | true |
| decisions.listenedToCreature | false | true | true |
| decisions.rescuedCastleBoss | false | false | true |
| decisions.castleEncounterResolved | true | true | true |
| unlockedFeatures.castleCompanion | false | false | true |
| currentLevel (after successful load) | "3.1" | "3.1" | "3.1" |

The unlock is derived from or atomically synchronized with the rescue flag. The platformer does not have to know which particular dialogue node produced that flag.

### Controller responsibilities
- Validate and enqueue a requested transition; prevent duplicate requests and process outside draw.
- Deactivate the previous mode's simulation and input.
- Initialize the next mode with the same shared progression object.
- On successful level entry, commit currentLevel and update the checkpoint if appropriate.
- On failure, report a useful error, avoid falsely committing a new level, and preserve the pending story result for recovery.
- Ensure audio and camera state transition predictably.

### Illustrative platformer-side logic

```lua
-- Illustrative API: map these calls to the real project methods.
-- 'state' is the central game-state table, not a copy.

local function enterLevel31(state)
    assert(state.decisions.castleEncounterResolved)
    assert(state.unlockedFeatures.castleCompanion ==
           state.decisions.rescuedCastleBoss)

    loadMap("3.1") -- Existing or future map loader
    spawnPlayerAt("entry")

    if state.unlockedFeatures.castleCompanion then
        spawnCompanionAt("castle_ally_entry")
    end

    -- Only the controller commits state.currentLevel on success.
end
```

Mount handling belongs to the platformer:
- Enter mounted state only when an unlocked companion is present and reachable.
- Attach rider to its position and route movement input through mounted controls.
- Use one authoritative collision body during mounted travel; restore the ordinary body on safe dismount. Adapt this concept to existing collision logic.
- A checkpoint may reset mounted status while preserving the companion unlock. Define where the companion returns after death.
- Loading a level again must not duplicate the companion.

## 5. Build order and stop gates

| Milestone | Work | Gate before expansion |
|---|---|---|
| M0 | Inspect repository, existing input/state/physics/assets/checkpoints | Identify minimal integration seams; no engine rewrite |
| M1 | Finish a compact conventional 2.4/3.1 prototype with placeholder maps | Solo route reaches goal reliably |
| M2 | Boss escape and narrative stub | Transition triggers once; platformer pauses |
| M3 | First narrative engine and authored castle branch | Three outcomes produce expected flags |
| M4 | Mount/companion mechanic with one meaningful traversal benefit | Rescue unlock works and optional riding is fun |
| M5 | Shared resolution and checkpoint/restart behavior | All routes complete from start to finish |
| M6 | Polish art, audio, controls, pacing and presentation; package demo | Player-facing quality and complete end-to-end tests |

Favor a thin end-to-end prototype early. Do not spend weeks polishing boss art or building an elaborate dialogue system before proving the state transition and mechanical consequence. Improve one component at a time after the core loop is playable.

## 6. Integration test matrix

| Test | Steps | Expected result |
|---|---|---|
| T01 Boss transition | Reach boss escape trigger; continue input | Exactly one narrative begins, no combat after switching |
| T02 Ignore | Choose ignore; finish story | No mount; 3.1 loads solo route |
| T03 Listen/decline | Hear revelation; decline help | Listening recorded, no mount |
| T04 Listen/help | Remove object; finish story | Rescue true; one companion spawns in 3.1 |
| T05 Mount/dismount | With rescue, mount then dismount at safe location | Correct movement and collision state; no stuck player |
| T06 Solo viability | No rescue, traverse 3.1 | All required gaps/obstacles completable |
| T07 Optional mount | Rescue but never ride | Shared goal still reachable |
| T08 Companion benefit | Ride through signature traversal segment | Player experiences intended advantage without skipping ending |
| T09 Death/checkpoint | Die in 3.1 and reload checkpoint | Choice persists, correct companion availability; no duplicate entity |
| T10 New game | Complete helper route then restart new game | All flags and companion availability reset |
| T11 Rapid confirm | Hold or rapidly press confirm in narrative | No unintended repeated choice or duplicate transition |
| T12 Shared ending | Complete all branches | Same demo resolution with appropriate optional variation |
| T13 Invalid content/failed level load | Developer test using invalid reference | Clear error; no false progression commit |
| T14 Input and display | Test supported devices, resize window | Clear narrative controls; no clipped important text; gameplay input restored |

Checkpoint expectation in T09 assumes the recommended after-entry checkpoint from document 02; if the existing checkpoint design differs, agree on the intended behavior and test accordingly.

Track these tests in the repository, ideally automate Lua data/state invariants and graph validation where practical, then manually play the graphical sequence. Do not claim a playable build merely because data tests pass.

## 7. Scope control and playtest questions

The slice is complete when a tester can play it without explanation, understand the encounter, recognize the consequences of the choice and reach a clear conclusion. Ask:
- Was normal platforming fun?
- Did the creature's communication feel believable, and was the choice understandable?
- Was the narrative pause too long or too short?
- Did the mount feel meaningfully different?
- Was the non-rescue route equally complete, though different?
- Did either branch feel artificially rewarded or punished?

Log feedback, bugs and deferred features separately. Only change the current scope to address a demonstrated problem with the core experience. Future systemic behavior, four global scores, dynamic village responses and combinations of mutations remain outside this slice.

## 8. Deliverable
A runnable LÖVE2D demo with both gameplay modes, one complete story graph, a shared state contract, and two meaningful playstyles in level 3.1. This document is a proposed implementation plan; the current repository has not been inspected or modified.
