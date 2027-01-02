# Level 3.1 · rescued creature and two routes

User tested both paths and accepted this version on January 2, 2027.
Restore tag is checkpoint-level-3-1-accepted.

Finish the castle story after helping the creature to start 3.1 already mounted.
Ignoring it or listening and declining starts on foot. The user accepted the
earlier basic 3.1 and decision carry before this change.

The fork begins at x320, inside the first screen. The upper walkway is 96px
above the floor. A full held mounted jump reaches it. The ordinary jump cannot.
Both routes reconnect near the exit. Hold X for the full jump and use arrows
to move, or Z to run. The creature remains with the rider throughout this level.

| Route | Enemies | Cherries |
| --- | --- | --- |
| Upper | 1 normal Dude | 11 |
| Lower | 6 normal Dudes/Owlets | 3 |

There is continuous ground beneath the upper route. The lower route's enemies
and low overhead clearance make it harder. The rider can also use the lower
route. Existing rock throwing, contact damage and run controls still apply.

## Implementation

src/entities/companion.lua uses the existing Mask Dude idle/run/jump/fall art,
drawn at 1.25 scale. Pink sits above it. Rider and creature share a 40×64 body
for terrain collision and contact. The actor does not separate during a jump.
Mounted jump velocity is multiplied by sqrt(1.25) under the same gravity,
giving 25% more maximum jump height. Releasing X still cuts the jump short.

main.lua chooses the mount when constructing 3.1 from the completed story's
Progress record. Only unlockedFeatures.castleCompanion grants the mount.
Death and R restore it from that record. Other levels use ordinary player
physics. Directly selecting 3.1 starts a fresh solo test.

Play Level 2.4 Test.cmd tests rescue versus refusal through the full story.
Play Level 3.1 Test.cmd tests the solo lower route independently.
Edit assets/maps/level_3_1.tmx, export level_3_1.lua and press R.
The map is 64×11 tiles. The upper platform spans columns 10 through 53.

Story decisions remain in narrativeProgress for this run. Listening alone
does not grant the vehicle. Lives, continues and inventory carry through.
The record is in memory and resets for a new run.

## Verification

All 2,365 checks passed across 43 suites. companion passed 24 checks,
including measured jump height, the actual fork collision for mounted/solo
players, route rewards and enemy counts. narrative_slice passed 90 checks,
including all outcomes, initial mount, reload, death and aligned respawn.
Report in Tests Results/companion_full_stdout.txt.
The mounted opening preview is Tests Results/level_3_1_opening.png.