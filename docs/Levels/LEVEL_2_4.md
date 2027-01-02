# Level 2.4 · Mask Dude escape test

Run Play Level 2.4 Test.cmd or select the red 2.4 card in the second row.
Three cherries precede a single Mask Dude in a short castle arena.
Collect a cherry and use C to throw rocks. His five-segment health bar
drops to four after one hit. The second hit leaves three health points.

At three health points he stops fighting and runs into the dark recess.
Pink and the power timer pause during this retreat. Further rocks cannot
hurt him. He fades into the opening. Pink regains control and the narrator says, "He escaped, follow him to finish him!" R repeats
the test, including during retreat. Death restores the boss and cherries.
Walking past the boss cannot complete this encounter.

## Editing and implementation

- Edit assets/maps/level_2_4.tmx and export level_2_4.lua, then press R.
- The map property escape_health is 3.
- The boss_escape point marks the retreat destination at x1040, y256.
  It sits on continuous ground. Move it with the floor if editing the arena.
- src/castle_encounter.lua handles the retreat, camera destination and opening.
  Only maps with escape_health use this encounter.
- This instance opts into the escape threshold in Enemy:takeHit.
  It leaves combat immediately on the threshold hit, keeping three health.
- The ordinary Mask Dude hopping/chasing behavior and 1.4 five-hit fight remain.

Reaching the boss_escape opening or the far end of the stage after his retreat
starts a 0.8-second fade, followed by a short black hold and the castle story.
The story receives the actual boss kind, source level and two successful hits.
The reader keeps its dialogue reload, choices and approved removal animation.
Finishing the actual story loads 3.1 and keeps its decisions for this run. Esc returns to the castle outside the opening.
A basic playable 3.1 now loads after every completed story outcome.

## Verification

All 2,250 checks passed in 41 suites. The castle_escape suite passed 58 checks,
including actual rock impacts, same-frame shots, three-health retreat,
frozen player/timer during retreat, pursuit controls and narration, fade to full black, automatic story entry, actual encounter facts, rescue outcome, R during fade, replay, death and the ordinary 1.4 boss.
Report in Tests Results/castle_escape_full_stdout.txt.
Arena and escape previews are level_2_4_arena.png and level_2_4_escape.png.