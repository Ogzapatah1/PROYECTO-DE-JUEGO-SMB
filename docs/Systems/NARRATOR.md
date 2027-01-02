# Programming narrator text

Edit **`src/narration/levels.lua`** to choose what the narrator says, in which
level and when. The system is reusable; enemy AI and maps do not need to change
to add a line. Unlisted levels have no narration. Existing map layouts are
preserved. The user edited and accepted 2.1 and its PixelLab animations before
this narrator feature was added.

## World 1 tutorial and trust — user accepted

The narrator now appears in **1.1–1.4**, using the existing engine/configuration.
Map layouts, enemy behavior and narrator engine are preserved; main's HUD has
been cleaned up separately. Lines are calm white text without shake; red/bold
shaking surprise remains reserved for 2.1. **The user edited and accepted the
conversations**, confirming trust/familiarity and shared shock in 2.1. Preserve
their current text, selected lines and timing. There are 18 World 1 entries.

| Level | Dialogue progression |
| --- | --- |
| 1.1 | Friendly greeting; arrows, X/held jump, C near the high cherry, Z before longer jumps, spike advice, encouragement |
| 1.2 | Fire-bar timing, riding wooden platforms, patience and rhythm |
| 1.3 | Crusher timing, crumbling platforms, growing independence |
| 1.4 | Lava/castle reassurance, stored cherries/A, confidence, calm Mask Dude guidance and closure |

The opening appears after 0.25s. The first jump hint arms after 2s rather than
requiring the player to pass the starting steps. One caption is shown at a time;
equal-priority hints queue. The high-cherry hint uses a region so walking below
it does not claim a pickup. Other hints use X thresholds from the current maps;
boss advice follows actual Mask Dude visibility with a 0.6s delay. Important
cherry/boss guidance can override a lower-priority line. Durations are 3–4.6s.

Edit **src/narration/levels.lua**, save and **R** to replay the current level.
No restart is needed for these data-only additions. R resets tutorials;
ordinary deaths do not repeat delivered lines, and Tab freezes their timers.
Adjust trigger positions if future map edits move encounters. Fast traversal
may queue hints later than a slow first playthrough; any future tuning should
preserve the now-approved narrative rhythm.
See [story plan](../Levels/WORLD_2_AND_STORY.md) for the narrative roles.

## The three lines in 2.1

Longer-term, the narrator initially suggests finding/destroying the source of
evil, then must reconsider when destruction proves impossible. The story now
points toward understanding and transforming it into life-supporting power.
Confession, revised guidance and ending dialogue are planning only; no new
lines for these beats are implemented. Preserve the early trusting relationship
before revealing this complexity.

- After 0.65s of gameplay: white text, "Well, it seems that you are getting
  used to this world...", lasting 4.5s.
- The first living Parasite Dude entering the actual camera rectangle arms
  an **0.8s delay**, then "Wait... that wasn't supposed to be here!" appears
  in **bold red** for 5s. Only the caption shakes, by up to one internal pixel,
  settling over 0.7s. Wave 1 covers enemies originally placed before X2400.
- The later pair (spawn X2400 or greater) triggers "There is something
  seriously wrong here..." with the same red/bold styling, 0.8s reveal delay,
  5s duration and brief shake. This fires once for that wave.

Captions appear in a dark panel near the bottom of the screen. They do not stop
movement, combat or the camera. Tab pauses their timers and hides them behind
the pause screen. Narration is hidden on death/completion screens.

## Add a line

Each level key contains a list of messages. For example:

```lua
return {
    ["2.1"] = {
        {
            id = "first_cherry_hint", -- Unique within this level.
            text = "A cherry might help with what lies ahead.",
            trigger = {type = "player_x", x = 900},
            delay = 0.3,
            duration = 4,
        },
        {
            id = "mutant_warning",
            text = "Wait... that wasn't supposed to be here!",
            trigger = {type = "enemy_visible", kind = "parasite_dude"},
            delay = 0.8,
            duration = 5,
            color = {1, 0.22, 0.26},
            bold = true,
            shake = 1,
            shake_duration = 0.7,
            priority = 10,
        },
    },
}
```

Keep the three existing 2.1 entries when adding further lines; the example above
illustrates syntax rather than a replacement for the current dialogue.

| Trigger | When it arms |
| --- | --- |
| `{type="level_start"}` | First gameplay update of this level visit |
| `{type="time", seconds=12}` | After 12 seconds of active gameplay in the level |
| `{type="player_x", x=900}` | Player's left edge reaches/passes world X900 |
| `{type="region", x=900, y=128, width=160, height=160}` | Player overlaps that world-space rectangle |
| `{type="enemy_visible", kind="parasite_dude"}` | A living enemy of this kind is visible horizontally AND vertically |
| `{type="enemy_state", kind="mutated_owlet", state="recovery"}` | A living, visible enemy is currently in this behavior state; advice clears when the condition ends |

World coordinates are pixels, as in Tiled's object positions; one terrain tile
is 32px. `delay` starts when the condition is first observed, not at level
start. Once armed, it counts down even if the player leaves the area. Only one
caption is displayed at a time. A higher `priority` interrupts a lower one;
equal/lower-priority messages wait, preserving authoring order for ties.

For multiple enemy waves, add `spawn_x_min` (inclusive) and/or `spawn_x_max`
(exclusive) to an `enemy_visible` trigger. These filter the enemies' original
spawn coordinates, while visibility still follows their current position. In
2.1, X2400 separates the two authored groups. A wave-1 mutant chasing the
player past that boundary cannot accidentally become a wave-2 trigger. Update
the boundary if future map edits move enemies between the groups.

Defaults: white text, normal weight, 14px font, no shake, 4s duration, no delay,
priority 0. `font_size` changes font size; `bottom` sets the distance between
the text's bottom edge and the screen bottom in internal pixels. Text wraps
automatically. Use short lines to leave gameplay visible.

## Replay and editing

- Each message fires once per level visit. Ordinary death/respawn does not
  replay delivered messages. A warning armed but never delivered can trigger
  again on the next encounter after respawn.
- **R reloads the dialogue file from disk**, replays the level's narration and
  reloads the exported map. Stage changes/retries also create fresh narration.
- **Restart the game once to install this new code.** Later edits to dialogue
  data need only Save and R. Engine changes in `src/narrator.lua` still require
  a game restart. Preserve valid Lua syntax when editing configuration.
- Dialogue edits live in Lua; Tiled export is needed only for map changes.

## Verification

`--test=narrator --preview` checks visibility/delay, priority, one-time delivery,
death/respawn, alternate trigger types, pause, R reload and actual rendered red
text. It writes `Tests Results/narrator_intro_preview.png` and
`Tests Results/narrator_warning_preview.png`. Tests derive encounter coordinates
from the current map rather than requiring the original starter layout.

Full run after implementation: **1473/1473 checks in 32 suites**, including
40 narrator checks. Standard error is empty; both caption previews were inspected.
Report: `Tests Results/narrator_full_stdout.txt`. After the second-wave addition,
the affected run passed 229/229 in four suites, including 48 narrator checks:
`Tests Results/narrator_waves_stdout.txt`. These are separate runs. Level 2.1
was declared finished at Session 3 close. No fresh game tests for that closeout.

After the World 1 dialogue pass, the latest full run passed **1565/1565 across
33 suites**, including 84 World 1 narration checks. Report:
`Tests Results/world1_narration_full_stdout.txt`. `world1_narration --preview`
also writes `narrator_1_1_preview.png` through `narrator_1_4_preview.png`.
Opening renders in 1.1, 1.3 and 1.4 were inspected; at that first pass user
feedback was pending. Subsequent acceptance is recorded below.

The user subsequently edited/accepted the conversations. Latest full run:
**1559/1559 across 33 suites**, including 78 World 1 checks, stderr empty.
Report: `Tests Results/narrator_accepted_full_stdout.txt`. The tutorial suite
allows author-selected line counts; deleting optional encouragement is valid.
The 1565 first-pass run above is historical, not the current total.

## Castle pursuit cue

Level 2.4 has an encounter_state trigger with state="escaped". It fires
once the boss finishes retreating, when control returns to Pink.
Edit "He escaped, follow him to finish him!" in src/narration/levels.lua.
Save and press R to replay the fight with the updated line.
The caption uses the regular narrator style and lasts five seconds.