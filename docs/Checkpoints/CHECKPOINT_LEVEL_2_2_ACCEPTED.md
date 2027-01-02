# Accepted level 2.2 checkpoint

Restore tag: **checkpoint-level-2-2-accepted**.

The user tested and accepted the current level 2.2 and requested a complete
GitHub backup. This snapshot includes authored TMX/Lua maps, original PixelLab
PNG/JSON/ZIP, concepts and front/left reference sprites, extracted runtime
animation strips, editor template, Owlet AI/effects, narrator lines and tests.
The existing reference JPG move from art/imports to art/concepts is preserved.

Final play: walking → pursuit with warning effects → committed charge →
three-second recovery with stars. Seven HP; damage only while walking/recovering.
The user's saved source values are200/170/75 for pursuit/retreat/charge distances.
Keep this tested checkpoint unchanged before any subsequent tuning.

Fresh full verification: **1983/1983 across37 suites**, exit0, stderr empty.
Report: [level_2_2_accepted_stdout.txt](../../Tests%20Results/level_2_2_accepted_stdout.txt).
Human acceptance is separate: user reports that level2.2 works and they like it.

Launch **Play Level 2.2 Test.cmd** or choose2.2 from stage selection. R reloads
maps/dialogue; restart for Lua code. Do not regenerate the initial map over
the accepted manually edited layout.

Previous restore tag: checkpoint-hud-level-loader-refactor, commit345a93a.
Next: plan normal2.3 and the second-mutation Dude boss/arena for castle2.4.
See [handoff](../01%20Main%20Docs/SESSION%20HANDOFF.md) and [accepted Owlet details](../Enemies%20and%20hazards/MUTATED_OWLET_PLAN.md).
