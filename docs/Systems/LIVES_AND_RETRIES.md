# Lives, inventory and retries

**Session 2 close — user acceptance:** The user confirmed being happy with the whole lives/continues flow: inventory survives deaths/retries, the run has 3 lives plus two shared retries, and final Game Over clears stock after 3s before selection. This is the accepted baseline.

Session 2 rules confirmed by the user: **3 lives initially, plus two retries of
3 lives each = 9 lives total**. Retries are shared across the whole run, not per level.

| Attempt | Lives | Retries available at its start |
| --- | --- | --- |
| Initial attempt | 3 | 2 |
| First retry | 3 | 1 |
| Second and final retry | 3 | 0 |

## Losing a life

With lives remaining, the existing two-second death screen leads to respawn.
**All inventory is preserved**, including cherries and future item IDs. The
next pickup activates power if it is inactive; pickups while power is active
go into inventory. Active rock power and projectiles end on death; the inventory
itself is not consumed.
Mapped pickups, enemies and hazards reset as before, including boss health.

R cannot skip the death countdown. The world and inventory are not usable on
death/retry/Game Over screens.

## At zero lives

If retries remain, gameplay freezes and waits indefinitely for a choice:

- **press r for retry**: spend exactly one retry, restart the current stage with
  three lives and preserve all carried inventory.
- **q to quit**: end the run, show Game Over for three seconds, then clear
  inventory and return to stage selection. This quits the run, not the app.

Holding R cannot consume multiple retries. Other gameplay keys cannot bypass
the choice. The prompt shows how many retries remain.

![Retry prompt](../../Tests%20Results/retry_prompt_preview.png)

When the final attempt's three lives are exhausted, no retry is offered.
A large white **Game Over** appears for **3 seconds**. Keys cannot skip it.
Inventory remains intact until the end of that display, then is cleared along
with the old world, and the stage selector appears. Choosing a stage starts a
new run with three lives, two retries and empty inventory.

![Final Game Over](../../Tests%20Results/game_over_preview.png)

## Reloading and changing levels

- **R during gameplay** reloads the current map from disk while preserving
  remaining lives, inventory and retries. Active rock power/projectiles reset.
- **R after completion** repeats the stage with the same run budget and inventory.
- **Continue** carries remaining lives, retries and inventory to the next stage.
- **S after completion**, then choosing a stage, keeps the same run budget and
  inventory. Selecting another stage cannot refill lives or retries mid-run.
- A fresh launch or a new run after Game Over starts with an empty inventory.

Code changes still need a complete game relaunch; R reloads stage data.

## Implementation and verification

`Gameplay.loseLife` chooses `died`, `retry_wait` or `game_over` using remaining
lives/retries. Ordinary deaths request respawn; final Game Over requests stage
selection. The main loop manages the shared run allowance and clears inventory
only after the final display. `Player:resetPowerups(true)` ends active effects
without discarding the generic inventory.

**1355/1355 checks passed across 30 suites**, including **127 retry checks**.
Coverage includes all nine deaths, two explicit retries, inventory with multiple
item IDs, map reloads, cross-level transitions, held keys, prompt labels, large
white Game Over rendering, its three-second delay, Q and a fresh run afterward.
Both screen renders were inspected. Existing map files were not changed for
this feature. Earlier tests that expected automatic life refills were updated
to exercise the explicit retry choice and preserved counters.

```powershell
& 'C:\Program Files\LOVE\lovec.exe' . --test=retries --preview
```
