# Level 2.3 — accepted calm interlude

Launch **Play Level 2.3 Test.cmd** or select2.3 (second row, third card).
Restart LÖVE for this new stage; R reloads map exports and dialogue afterward.

The 2560px level is shorter than2.2. Continuous safe ground, a broad overhead
beam and familiar enemies deliberately return the world to normal. No mutations,
spikes, pits, procedural hazards, hidden scares or closing narrator twist.

| Section | Authored content |
| --- | --- |
| Opening | Three safe cherries at X128/192/256 |
| First sequence | Owlets480/576/672; Dudes896/992/1088 |
| Quiet stretch | 576px between the last Dude and next Owlet; optional low platform with three cherries |
| Second sequence | Owlets1664/1760/1856; Dudes2048/2144/2240 |
| Closure | Cherry2432, straightforward exit2496 |

Ordinary enemy movement/combat rules are unchanged. A map property,
`activate_enemies_on_view=true`, makes this level's groups wait offscreen,
preserving the quiet stretch instead of letting distant Dudes wander into it.
Maps without that property, including accepted2.2, retain their activation rules.

One opening caption after0.6s, lasting4.5s:
"Sorry, I honestly don't know what to say now..."
It uses normal pale text, no bold/shake/red. Narrator remains silent afterward.
Death does not repeat delivered dialogue; R resets it.

Author assets/maps/level_2_3.tmx and export Lua with embedded tilesets and
detached templates. Initial builder tools/build_level_2_3.ps1 refuses to
overwrite an existing TMX, protecting subsequent manual edits.

Fresh acceptance verification: **2046/2046 across 38 suites**, exit 0, stderr empty.
Report: Tests Results/level_2_3_accepted_stdout.txt. New level suite60 checks: sequence,
normal-only enemies, spacing, no hazards, offscreen activation, narrator silence,
render, death and R reload. Stage progression and menu tests include2.3.
Opening preview: Tests Results/level_2_3_opening_preview.png.

The user tested the level, likes how it works and authorized saving the complete
working version to GitHub. Restore tag: **checkpoint-level-2-3-accepted**.
The previous checkpoint-level-2-2-accepted remains available. Preserve this
calm interlude; next plan the second-mutation Dude boss and arena for castle2.4.
