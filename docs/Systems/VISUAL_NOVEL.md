# Visual novel playtest · Milestone 1

[Walk through editing castle_encounter.lua](EDITING_CASTLE_ENCOUNTER.md) to change dialogue,
speakers, choices and scene destinations.

The STORY card occupies the bottom-right slot of Stage Select. From the upper
left, move Down twice and Right three times, then press X. During a running
level, press V to try the same encounter with the platformer suspended.

| Key | Action |
| --- | --- |
| Space, Tab, Z, X, C, Right arrow or Enter | Reveal the current line, then advance on the next press. Confirm the highlighted response |
| Up / Down | Choose a response |
| R | Reload the saved castle script and restart the conversation with fresh choices |
| Esc | Leave early and return to the point of entry |

The last dialogue line advances to a choice. Confirm again to make a decision.
At the end, X returns to the selector or resumes the current level. Each preview
starts fresh. During the playtest, try all three paths and notice when you
start to understand what the creature wants. Check whether the second choice
communicates enough about the risk. Try V while a cherry timer is running.

## Castle art approved December 31

The user approved the [passage](../../Tests%20Results/vn_passage.png) and
[chamber](../../Tests%20Results/vn_listen.png). Dim torchlight and a blood
trail lead Pink to the chest wound. Keep the black amber thorn and its shadow
distinct from the creature's warm eyes. The close-up shows darkness reaching
toward Pink's fingers. A rescue earns the warmer relief scene.

The passage and chamber share `assets/story/castle/passage_chamber.png`,
which also supplies portraits. The wound and relief share `thorn_relief.png`.
After an art edit, check both panels and every portrait that uses that sheet.
[Guide to picture crops](EDITING_CASTLE_ENCOUNTER.md).

## Dialogue typing

Dialogue reveals at 35 letters per second with a quiet tapping sound.
An activation key reveals the full line immediately. Press again to continue.
Choices appear together and use Up/Down plus an activation key to confirm.
The Guide portrait is a question mark, keeping their appearance mysterious.

## How it works

The preview supplies a simulated castle escape after two rock hits. It uses a
fresh in-memory decision record per preview. The host takes one result on
completion, with the encounter ID, listening and rescue decisions, resolution
and intended 3.1 destination. Esc before completion cancels the preview.
The real castle escape, loading 3.1 and physically riding the companion belong
to the following milestones.

- Edit dialogue and branches in `src/narrative/stories/castle_encounter.lua`.
  Each scene has a background key, speaker/text lines and one exit through
  `next`, two choices or `finish`. Keep lines within three wrapped rows.
- `src/narrative/session.lua` validates paths, advances and resolves choices.
  `progress.lua` owns decision effects. Rescue requires listening and records
  contact with the object and eligibility for the companion.
- `src/narrative/mode.lua` handles layout and controls. Art and portraits use
  source rectangles (PNG path, x, y, width, height). Two original AI-generated
  placeholder sheets in `assets/story/castle/` supply four backdrops plus
  portraits. A question mark represents the unseen Guide, and Pink is a working name.
- Save edits to `castle_encounter.lua` and press R inside STORY, even at the
  ending. A successful reload clears preview decisions and opens the first line.
  If loading or validation fails, the current conversation stays available.
  Correct the reported error, save and press R again. Opening STORY also reads
  the file afresh. During gameplay, R retains its regular level reload behavior.
  Restart LÖVE for changes to the engine modules themselves.

Focused check from the project root in PowerShell

```powershell
& 'C:\Program Files\LOVE\lovec.exe' . --test=narrative_session,narrative_mode,stage_select --preview
```

The optional preview flag writes the selector and scene captures into
`Tests Results/vn_*.png`. See the [original art and story direction](../Narrative%20Platformer%20Design/06_Castle_Encounter_Art_and_Story_Direction.md).

## Approved removal animation

On "The thorn comes free...", the reader plays an eight-frame, four-second
clip of Pink withdrawing the thorn, smoke reaching his hand and blood falling
from the wound. It plays once and holds the last pose. Activating during
typing reveals the text. The next activation advances normally to relief.
The original still image remains in assets/story/castle/thorn_relief.png.
## Entering from the castle

After Mask Dude escapes at three health in 2.4, the player can follow him.
Entering the recess or reaching the end starts a fade to black and then opens
the same castle script automatically. Mode.open receives the actual encounter
context. R reloads the dialogue while keeping that context.
Finishing this story loads 3.1 and keeps its decisions. Esc returns outside the castle opening.
STORY and V remain previews that return to their point of entry.
## Choices after the story

Completed real stories load 3.1 directly. main.lua keeps their Progress record
as narrativeProgress, including listening, rescue, thorn contact and eligibility
for castleCompanion. The current level changes to 3.1 after it loads.
Previewing with STORY or V never commits its decisions to the active run.
The record survives death and R in the current run. See ../Levels/LEVEL_3_1.md.