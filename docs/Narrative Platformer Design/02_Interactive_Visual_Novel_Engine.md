# Interactive Visual Novel Engine in LÖVE2D
**Generation 1 technical design | December 2026 | Proposed interfaces; adapt to the existing repository**

## 1. Objective

Implement a simple interactive illustrated narrative mode inside the current LÖVE2D game. It must show illustrations, dialogue, and two or more choices, branch between authored scenes, record the player's decisions, and return to platforming with those decisions intact. The first complete use case is the wounded mutated boss in level 2.4 and its optional role as a rideable ally in level 3.1.

This is not a project to recreate a complete visual novel framework. Build only features that are necessary for the castle sequence, then reuse them for additional scenes.

## 2. Conceptual architecture
- **Game controller/state manager:** owns the active mode, calls update/draw/input handlers, switches modes.
- **Platformer:** handles levels, physics, combat, and companion behavior; emits a narrative transition request.
- **Visual novel state:** displays the current authored scene, advances dialogue, picks choices, applies approved story effects.
- **Content:** plain Lua data tables, kept separate from the rendering and input logic.
- **Shared game state:** the single authoritative story/progression record. Passed by reference to both modes or accessed through the project's existing state service.
- **Persistence:** existing save/checkpoint facilities, if present. Do not persist transient UI objects or graphics resources.

Suggested conceptual modules (names are examples): states/visual_novel.lua, systems/dialogue.lua, systems/game_state.lua, content/stories/castle_encounter.lua. Integrate into the actual repository instead of automatically recreating these paths.

The platformer pauses or is deactivated while the narrative mode is active. Its update, physics, and combat input are not simultaneously processed. The controller remains responsible for switching; avoid circular module imports and duplicate copies of progression variables.

## 3. Implementation sequence

Implement and test one small stage at a time.

| Order | Feature | Minimum deliverable | Acceptance check |
|---|---|---|---|
| 1 | Mode/state integration | Enter and exit a test narrative screen | Only the active state receives gameplay updates/input |
| 2 | Illustration renderer | One background image, fit scaled to logical screen | Art is readable at different window sizes without distortion |
| 3 | Dialogue UI | Speaker, wrapped text, legible contrasting panel | Long text wraps; no clipping |
| 4 | Dialogue advancement | Advance through two or more lines | One input advances one step; holding input cannot skip choices |
| 5 | Scene transitions | Named scenes and next-scene references | All referenced scenes resolve |
| 6 | Choices | Selected option, confirm, keyboard/controller support matching existing input | Clear selection; only one decision commits |
| 7 | Story effects | Set validated explicit flags | Choice effects are recorded once; unknown commands rejected |
| 8 | Return to platforming | Request loading level 3.1 | Platformer sees the same progression data and correct level |
| 9 | End-to-end save/restart behavior | Session state and checkpoint integration where applicable | No stale flags on new game; consistent reload |
| 10 | Presentation polish | Fade, optional typewriter reveal, optional music and ambient sounds | Skip/reveal text works; transitions do not swallow or duplicate decisions |

Only after stages 1–9 work should the developer add portrait layers, comic panels, camera motion, sophisticated effects, or an authoring tool.

## 4. Shared state contract (canonical for the proposed slice)

A single root table can contain the following. Names are camelCase; levels are strings, not decimal numbers. All decision fields start false in a fresh game.

| Field | Type/default | Writer | Reader / purpose |
|---|---|---|---|
| currentLevel | string, "2.4" in slice | Controller when a level is successfully entered | Controller/checkpoints |
| decisions.castleBossEscaped | boolean, false | Platformer once boss escape triggers | Narrative entry guard |
| decisions.listenedToCreature | boolean, false | Narrative after listen choice | Later dialogue and story |
| decisions.rescuedCastleBoss | boolean, false | Narrative after remove-object choice | Later story; derive companion unlock |
| decisions.castleEncounterResolved | boolean, false | Narrative terminal scene | Prevent repeated encounter; stage exit guard |
| unlockedFeatures.castleCompanion | boolean, false | Shared state effect/normalization on rescue | Platformer 3.1 companion availability |

For Generation 1, castleCompanion is logically equivalent to rescuedCastleBoss. Prefer deriving the unlock from the rescue flag or updating both atomically and validating the invariant. Avoid independently editing the same fact in separate modules.

Optional story-only flag: decisions.touchedMutationObject, set true on rescue if it will be referenced in illustrations or dialogue. It is not an active mutation score or a requirement for 3.1. Preserve future expansion without implementing psychological metrics.

Runtime-only data such as current scene ID, selected choice index, fade timer, mount status and loaded image handles belongs to the appropriate mode. Mount status is not the same as companion unlock: the player has to choose to ride the available companion.

Example state initialization:

```lua
-- Illustrative Lua; integrate with the project's existing game-state owner.
local function newGameState()
    return {
        currentLevel = "2.4",
        decisions = {
            castleBossEscaped = false,
            listenedToCreature = false,
            rescuedCastleBoss = false,
            castleEncounterResolved = false
        },
        unlockedFeatures = {
            castleCompanion = false
        }
    }
end
```

## 5. Authored content model

Use a small directed graph of scenes. Each scene has an ID, image reference, lines, and either a next scene, choices, or a terminal action. An option may carry an allowlisted effect. The data should be declarative; do not execute arbitrary code embedded in story content.

Example Lua content module (the illustration names are illustrative placeholders, not existing assets):

```lua
return {
    start = "pursuit",

    scenes = {
        pursuit = {
            image = "castle_chamber.png",
            lines = {
                {speaker = "Narrator", text = "The creature retreats into the chamber."},
                {speaker = "Creature", text = "...please..."}
            },
            choices = {
                {text = "Lower your weapon and listen",
                 effect = "listen", next = "revelation"},
                {text = "Ignore the creature",
                 next = "leave_without_rescue"}
            }
        },
        revelation = {
            image = "wounded_creature.png",
            lines = {
                {speaker = "Narrator", text = "An object is lodged near its chest."},
                {speaker = "Creature", text = "Please... help me."}
            },
            choices = {
                {text = "Remove the object",
                 effect = "rescue", next = "rescue_resolution"},
                {text = "Decline to help", next = "leave_without_rescue"}
            }
        },
        rescue_resolution = {
            image = "creature_recovery.png",
            lines = {
                {speaker = "Narrator", text = "Its suffering subsides."}
            },
            finish = "continue_to_3_1"
        },
        leave_without_rescue = {
            image = "castle_exit.png",
            lines = {
                {speaker = "Narrator", text = "You leave without the creature's help."}
            },
            finish = "continue_to_3_1"
        }
    }
}
```

This deliberately leaves the precise no-rescue outcome and final dialogue as writing decisions. The data structure can express a more specific confrontation later without changing the core engine.

## 6. Applying decisions and requesting level transitions

Keep a small allowlist of supported effects. Commit only on confirmed choices; do not apply effects when merely highlighting an option or rerendering dialogue.

```lua
-- Illustrative functions: not a tested drop-in implementation.
local function applyStoryEffect(state, effect)
    if not effect then return end

    if effect == "listen" then
        state.decisions.listenedToCreature = true
    elseif effect == "rescue" then
        -- Rescue is only valid after the creature has been heard.
        assert(state.decisions.listenedToCreature,
               "Rescue requires the listen decision")
        state.decisions.rescuedCastleBoss = true
        state.unlockedFeatures.castleCompanion = true
    else
        error("Unknown story effect: " .. tostring(effect))
    end
end

local function finishCastleEncounter(state, requestTransition)
    assert(state.decisions.castleBossEscaped)
    assert(state.unlockedFeatures.castleCompanion ==
           state.decisions.rescuedCastleBoss)

    state.decisions.castleEncounterResolved = true

    -- The controller loads the new level, then commits currentLevel.
    -- It should reject duplicate in-flight requests.
    requestTransition({mode = "platformer", levelId = "3.1"})
end
```

Do not put mount physics in the dialogue engine. It reports decisions, while the platformer interprets them. Do not load maps directly from the graphic novel's draw function.

## 7. Input, rendering, and resource handling
- Reuse the project's logical viewport, scaling and controller mappings. Narrative controls: advance/confirm, up/down or left/right, optional back/pause. Mouse selection optional if desktop support is useful.
- Separate state update, drawing and input handling. A prompt should be advanced only on an intentional confirm, not every frame the key is held.
- If typewriter reveal is implemented, the first confirm may reveal the remaining text and the next may advance. Once choices appear, a fresh press is required.
- Cache scene illustrations instead of loading repeatedly every draw. Use a fallback or clear diagnostic for missing art during development. Validate final content before shipping.
- Wrap dialogue within a safe text area. Use original static illustrations and a consistent visual language; animation is optional.
- Pause the platformer's regular simulation; manage music transitions with the existing audio system. Avoid abrupt overlapping loops.

## 8. Persistence policy
Decide checkpoint semantics before implementing save support. Recommended first-slice checkpoint boundaries: before the 2.4 boss encounter and after successful entry to 3.1. Reloading a pre-choice checkpoint restores the corresponding earlier state; reloading after the encounter retains the decision and unlock. If mid-narrative saves are not supported, make that explicit rather than silently losing decisions. A new game clears all choice flags.

If loading fails, do not falsely mark the level as entered. Preserve the in-memory choice and handle the error/retry without duplicating effects. Boolean effects are intentionally idempotent.

## 9. Validation checklist
- Start scene exists; all scene references and effects are valid; terminal paths exist.
- Listen -> help: rescue and unlock true; encounter resolved; level 3.1.
- Listen -> decline: listened true, rescue/unlock false; 3.1.
- Ignore: listened/rescue/unlock false; 3.1.
- Companion eligibility cannot be true without rescue.
- Advancing repeatedly does not execute the same choice twice.
- Entering narrative stops platformer simulation.
- Returning to platforming restores normal input and camera behavior.
- New game resets flags; restart/checkpoint follows the declared persistence policy.
- Missing image and invalid story ID produce understandable diagnostics.
- No additional psychological scoring, complex scripting, or narrative editor is required for completion.

## 10. Completion definition
A player can finish the complete castle scene with either outcome and enter the next level with the correct companion availability. The dialogue engine can play another authored scene by adding content data rather than rewriting its renderer or choice logic.

See 03_Vertical_Slice_Integration.md for the gameplay sequence and integration tests. The design is intentionally minimal for Generation 1.
