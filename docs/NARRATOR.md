# Programming narrator text

Edit **`src/narration/levels.lua`** to choose what the narrator says, in which
level and when. The system is reusable; enemy AI and maps do not need to change
to add a line. Unlisted levels have no narration. Existing map layouts are
preserved. The user edited and accepted 2.1 and its PixelLab animations before
this narrator feature was added.

## The three lines in 2.1

**Next-session priority:** introduce the narrator as a reassuring tutorial guide
in **1.1**, teaching controls contextually and building trust through **1.4**.
Then the 2.1 warnings disturb a relationship already familiar to the player.
This early arc is approved planning, **not implemented**: current data has only
2.1. Author exact lines/trigger locations next session with short, useful cues,
increasing independence and no premature ominous hints. Preserve existing maps.
See [story plan](WORLD_2_AND_STORY.md) for the level-by-level intended roles.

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
