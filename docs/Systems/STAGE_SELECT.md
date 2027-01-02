# Startup stage selector

The 4×3 selector has levels 1.1–1.4 in row one and 2.1–2.4 in row two.
The bottom-right **STORY** card opens the [castle preview](VISUAL_NOVEL.md).
Select it with Z, X or C. Finish or press Esc to return to the selector.
During a level, **V** opens the preview and suspends the current run.
Two slots are empty. The first card in row three opens 3.1. Gold brackets show the selection.

- Use **Left / Right / Up / Down** to move around the grid. Movement stops at the edges.
- Up/down moves four slots, preserving the column. Stage names ending in `.4` use red lettering, including future 2.4 and 3.4 stages.
- Press **Z**, **X**, or **C** to start an available level. A new run starts with three lives/two retries; selecting after completion preserves the current run budget and inventory.
- Empty boxes can be highlighted, but confirmation does nothing on them.
- Gameplay is not simulated behind the menu. Confirming with a held X does not cause an immediate jump.

The screen is drawn by `src/stage_select.lua`, including bitmap lettering and rectangular pixel-art frames. It needs no image asset and uses the same 512x288 logical view / 1280x720 (2.5x) window as the game.

`STAGES` in `main.lua` provides nine levels in world order. `src/stage_select.lua` reserves slot 12 for STORY while that slot has no level. A `.4` suffix or `isCastle = true` marks a castle.

Level 1.4 is the harder castle consolidation test, inspired by the supplied reference. See [CASTLE_LEVELS.md](../Levels/CASTLE_LEVELS.md) for its enemies, hazards, lava and Tiled editing.

Use `--level=2.3` or another registered ID for a direct launch. Automated tests can also start gameplay directly.

Relaunch after selector code changes. R in a level reloads its map. R inside STORY reloads the castle script.

After completing any level, press **S** on the completion screen to return immediately to this selector. The completed level is highlighted. Arrows and Z/X/C work as at startup; choosing any level rebuilds it while preserving remaining lives, retries and inventory. The completed world stays paused while selecting.

## Verification

The current run rules are in [LIVES_AND_RETRIES.md](LIVES_AND_RETRIES.md). Numerical results below are historical milestones; latest closeout validation is in [SESSION.md](../01%20Main%20Docs/SESSION%20HANDOFF.md).

The `stage_select` suite covers navigation, confirmation keys, empty slots, STORY, starting levels and held input. See [testing](../../src/selftest/TESTING.md).

```powershell
& 'C:\Program Files\LOVE\lovec.exe' . --test=stage_select --preview
```

The optional preview is written to `Tests Results/stage_select_preview.png`.
