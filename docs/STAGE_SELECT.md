# Startup stage selector

Ordinary launches (`lovec .` or `love .`) open a **4-column × 3-row stage selector**. The first row holds **1.1, 1.2, 1.3 and 1.4**. Regular stages have white labels; castle **1.4 is red**. Eight unused boxes have empty black faces. Gold corner brackets mark the selected box.

- Use **Left / Right / Up / Down** to move around the grid. Movement stops at the edges.
- Up/down moves four slots, preserving the column. Stage names ending in `.4` use red lettering, including future 2.4 and 3.4 stages.
- Press **Z**, **X**, or **C** to start an available level. A new run starts with three lives/two retries; selecting after completion preserves the current run budget and inventory.
- Empty boxes can be highlighted, but confirmation does nothing on them.
- Gameplay is not simulated behind the menu. Confirming with a held X does not cause an immediate jump.

The screen is drawn by `src/stage_select.lua`, including bitmap lettering and rectangular pixel-art frames. It needs no image asset and uses the same 512x288 logical view / 1280x720 (2.5x) window as the game.

The four available cards use the names/order in `STAGES` in `main.lua`. Register worlds in order, with four stages per world. The grid has twelve slots; a future 2.1 follows 1.4 at the start of row two. A name ending in `.4`, or explicit `isCastle = true`, marks a castle label. Adding a map still requires registering it.

Level 1.4 is the harder castle consolidation test, inspired by the supplied reference. See [CASTLE_LEVELS.md](CASTLE_LEVELS.md) for its enemies, hazards, lava and Tiled editing.

`--level=1.1`, `--level=1.2`, `--level=1.3` or `--level=1.4` **bypasses the menu**, preserving direct test launches. Automated `--test=...` also initializes gameplay directly. Choosing a level does not change completion choices or the 2-second respawn, 3-second game-over and 3-second quit delays.

After changing this code, close and relaunch the game; R reloads a map rather than code.

After completing any level, press **S** on the completion screen to return immediately to this selector. The completed level is highlighted. Arrows and Z/X/C work as at startup; choosing any level rebuilds it while preserving remaining lives, retries and inventory. The completed world stays paused while selecting.

## Verification

The current run rules are in [LIVES_AND_RETRIES.md](LIVES_AND_RETRIES.md). Numerical results below are historical milestones; latest closeout validation is in [SESSION.md](SESSION.md).

The `stage_select` suite covers the grid, navigation boundaries, all confirmation keys, empty-slot rejection, actual startup/level loading, white labels, black unused faces and held-key behavior. It passed **48/48**. The `levels` suite passed **110/110**, including return-to-selector coverage from all four stages, highlighting, paused simulation, drawing and fresh level starts. The complete run passed **978/978 across 26 suites**.

```powershell
& 'C:\Program Files\LOVE\lovec.exe' . --test=stage_select --preview
```

The optional preview is written to `Tests Results/stage_select_preview.png`.
