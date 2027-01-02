# Session handoff — accepted mounted 3.1, January 2, 2027

The user tested both 3.1 paths and accepted them. Preserve this working
version. The checkpoint tag is checkpoint-level-3-1-accepted.

## Play the accepted sequence

Run Play Level 2.4 Test.cmd or select 2.4. Mask Dude starts with five health.
After two successful rock hits he escapes at three health. The player watches
the retreat, then regains control. The narrator says,
"He escaped, follow him to finish him!" Reaching the opening or stage end
fades to black and starts the illustrated castle story.

Every completed story outcome loads 3.1. Only removing the thorn starts Pink
mounted on the rescued creature. The mounted jump reaches 25% higher and
can access the early 96px upper walkway. It has 11 cherries and one enemy.
Ignoring the creature or listening then declining starts Pink on foot.
The lower route has three cherries and six enemies. Both reach the exit.

## Systems and editing

- src/narrative/ owns the illustrated reader, scenes, choices and progress.
- Edit src/narrative/stories/castle_encounter.lua, save and press R in STORY.
  Activation keys reveal typing first and advance on a later press.
- The Guide portrait is a question mark. The approved thorn-removal animation
  plays once on "The thorn comes free..." and holds its final frame.
  Original stills and both preview versions remain stored.
- main.lua owns narrativeProgress for the current run. It keeps listening,
  rescue, thorn contact and companion eligibility. Preview decisions remain
  separate. Death, retries and R retain the run's decisions.
- Lives, continues and stored cherries follow their existing carry rules.
  New runs reset narrative decisions. Disk save/load is a future feature.
- src/entities/companion.lua reuses enlarged Mask Dude animations. The rider
  and creature share one collision body. The mount returns after death and R.
- Edit level_2_4.tmx or level_3_1.tmx, export the matching Lua map and press R.
  Embed tilesets and detach templates on export.

STORY and V remain preview entry points. Esc from the real castle story
returns outside the opening for another attempt. Directly selecting 3.1
or running Play Level 3.1 Test.cmd starts a fresh solo test.

## Verification and next session

Fresh acceptance run passed 2,365/2,365 across 43 suites, including 24 companion
checks and 90 narrative_slice checks. Report in
Tests Results/companion_full_stdout.txt. User acceptance covers both paths.

Start the next session by choosing the next goal with the user.
Preserve accepted gameplay, maps, narration, story choices and source art.

[Level 3.1](../Levels/LEVEL_3_1.md) · [Castle](../Levels/LEVEL_2_4.md) ·
[Checkpoint](../Checkpoints/CHECKPOINT_LEVEL_3_1_ACCEPTED.md) ·
[Session record](../Sessions/SESSION_2027-01-02.md) · [Tests](../../src/selftest/TESTING.md)
