# Mutated Owlet — accepted level 2.2

The user tested and accepted the current level, enemy behavior, animations and
narration, and requested a GitHub checkpoint. Preserve the authored TMX/Lua map
and latest saved tuning. This supersedes the earlier prototype design notes.

## Behavior and damage

Walk → run → committed charge → three-second recovery. There is no warning idle.
During the final running approach, the sprite pulses red-orange/amber and shows
an exclamation mark above its seven-segment health bar. Recovery uses front idle
and separately drawn orbiting stars. Front idle/hit/death poses stay unmirrored.

Seven damaging rock hits defeat it; only patrol/walking and recovery accept
hits. Pursuit and charge are invulnerable, consuming rocks without damage or hit
feedback. The charge locks direction, does not jump, and ends early at walls or
cliffs. Existing shared contact and death/fade behavior is reused.

Latest user-saved source values in src/ai/mutated_owlet.lua:

| Setting | Value |
| --- | --- |
| Walking / running / charging | 30 / 80 / 160 pixels per second |
| Enter pursuit / leave pursuit | 200 / 170 pixels |
| Warning effects / charge trigger | Within128 / within75 pixels |
| Charge / recovery duration | 0.45 / 3 seconds |

The saved enter/exit ranges overlap: the 170–200px band can alternate walking
and running. This is preserved as part of the accepted working version, not
silently changed to the earlier equal200px thresholds. Future tuning is separate.

## Artwork and authoring

Source: art/imports/A_corrupted_owl_monster PNG+JSON and original ZIP.
Runtime: assets/sprites/enemies/Mutated Owlet, Walk/Run six frames each and Idle
four frames. All are48x48, transparently cropped without scaling. Original
80px cells use fixed crop X15..62/Y16..63; a centered X16 crop clips the beak.
Walk/Run are flipped to the renderer's right-facing convention. Charge reuses
Run faster. tools/import_mutated_owlet.ps1 reproduces the extraction.

The editor template is assets/editor/visual_templates/mutated_owlet.tx. Edit
assets/maps/level_2_2.tmx and export Lua with embedded tilesets/detached templates
as for other maps. Restart for code changes; R reloads maps/dialogue.
**Do not rerun tools/build_level_2_2.ps1 over the accepted map**: it recreates
only the original prototype, discarding later manual layout work.

The accepted map contains multiple mutants and mixed encounters. Preserve it;
the earlier single-mutant X1536 map was only the initial prototype.

## Narration

Four red/bold/trembling one-time lines live in src/narration/levels.lua:
- First visible Owlet: "NO, NO, NO... This cannot happen again!"
- First visible recovery: "It's tired - shoot at it now!"
- Later pair (Owlet spawn X2000..2399): "This must be a dream, everything is OK!"
- Player X2560: "I didn't see that right, that just didn't happens"

The last two are the user's exact wording. Recovery advice clears when recovery
ends, the enemy dies or leaves view. Delivered lines survive ordinary respawn;
R reloads narration history. Existing World1 and2.1 dialogue is unchanged.

## Verification and continuation

Fresh full run: **1983/1983 across37 suites**, exit0 and stderr empty; report
Tests Results/level_2_2_accepted_stdout.txt. Includes147 mutated-Owlet checks and
21 denial-line checks. These cover original-pixel extraction/facing, phase-based
rock/direct damage, seven HP, charge commitment/duration, walls/cliffs, visual
warning and moving stars, pause, death/R resets and actual level rendering.

Restore tag: checkpoint-level-2-2-accepted. Next plan normal2.3 and the more
mutated Dude boss for2.4; their maps/art/mechanics are not implemented yet.
[Story direction](../Levels/WORLD_2_AND_STORY.md), [handoff](../01%20Main%20Docs/SESSION%20HANDOFF.md).