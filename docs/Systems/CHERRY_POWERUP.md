# Cherry power, straight rocks and inventory

**Session 2 close — user acceptance:** The user confirmed being happy with the whole cherry power-up/inventory behavior. Inactive pickup starts 30s immediately; active-time pickups enter inventory without extending it; A activates stored stock. This is the accepted baseline.

**Boss update:** castle 1.4 now includes Mask Dude, requiring **five** rock hits
instead of the one-hit rule for Dude/Owlet. Saved cherries can help with this
optional encounter. See [MASK_DUDE.md](../Enemies%20and%20hazards/MASK_DUDE.md).

Implemented in Session 2, December 27, 2026. Use the practice level before
placing cherries in accepted stages. Levels 1.1–1.4 were not modified.

## Try it

Double-click **Play Rock Practice.cmd** in the game folder, or launch:

```powershell
& 'C:\Program Files\LOVE\lovec.exe' . --powerup-demo
```

Walk right to collect the first cherry, then the two next to it. The first
starts 30 seconds of rock power; the next two enter inventory. Try C against
the enemies, A during play, and Tab to inspect the stored count. R resets the
practice map. This map is separate from the four normal selector stages.

| Control | Result |
| --- | --- |
| C | One rock per press while power is active; 0.35s cooldown |
| A | Consume one stored cherry and set rock power to 30 seconds, during play or pause |
| Tab | Pause/resume and show/hide inventory |
| Arrows / Z / X | Move / run / jump, including during throws |

## Rules

- A cherry collected while rock power is **inactive** immediately starts 30s of
  power, even after an earlier activation expired or after a death/stage change.
  A cherry collected while the timer is running enters inventory and does not
  refresh/extend the active timer. Automatic activation never consumes saved stock.
- A is usable without pausing. It also works while paused. Keyboard-repeat
  events cannot repeatedly consume cherries. With no stored cherry, A does nothing.
- Using a stored cherry resets the remaining time to **30s**, rather than adding
  30s. Unlimited rocks are available during that time, with one shot per C press.
- `rocks: Ns` appears below the life counter while the power is active.
- Pausing freezes power duration, throws, rocks, pickups, enemies and hazards.
  Inventory remains usable; a refreshed timer starts counting down on resume.
- Continuing to another stage, including castle 1.4, preserves stored inventory.
  Returning to stage selection after completion and choosing another stage also
  keeps it. Active power and airborne rocks reset on stage change; the next
  pickup activates if power is inactive, while further active-time pickups are stored.
- Death, retry and reload/repeat preserve inventory. Active power/projectiles
  reset; mapped cherries and enemies return on respawn/reload. Only final Game
  Over/Q clears inventory, after its 3s display. A fresh game starts empty.
  See [lives and retries](LIVES_AND_RETRIES.md) for the shared nine-life run.
- Rocks use the existing **16×16 Rock2.png**, fly horizontally in the throw
  direction at 320px/s, and disappear on their first collision or after 2s.
  Solid decks, crushers and fire-bar pivots also stop rocks; rocks do not defeat
  hazards. They cannot hit Pink or act as platforms.
- One rock defeats a Dude or Owlet. Its death strip plays once, it stops hurting
  Pink immediately, and then it is removed. Living enemy contact stays harmful.
- Shots resolve before enemy-contact damage in the same frame. Stage completion
  retains its existing priority over damage.

## Place a cherry in Tiled

1. Open the shared Tiled project and a TMX.
2. Select **spawn** (object layer).
3. Drag **assets/editor/visual_templates/cherry.tx** onto the map.
4. Position the picture. Keep its name `cherry`, native 32×32 size, Rotation=0
   and `editor_preview=true`. As with other visual templates, Y is the image's
   bottom edge. For a floor at Y=288, use Y=288.
5. Save and export the matching Lua with **Embed tilesets** and **Detach templates**.
6. Relaunch once for the code update; later map edits reload with R.

The image is a preview frame in Tiled. In-game cherries loop all 17 frames from
`assets/sprites/PowerUps/Cherries.png`; collection uses the six-frame
`Collected.png` effect. They are triggers, not solid terrain.

## Code and verification

`src/inventory.lua` stores counts by item ID, ready for additional item types.
Cherry animation/collection lives in `src/entities/cherry.lua`; straight swept
collision lives in `src/entities/rock.lua`. Player owns power duration, stored
items and throw timing. The game loop handles world entities, resets and HUD.
Pink uses its existing four-frame throw strip, releasing on the third pose.
Both enemies use their existing eight-frame death strips.

`tools/build_powerup_demo.py` rebuilds the cherry tileset/template and separate
practice TMX, never stages 1.1–1.4. Re-export the practice map with Tiled after
changing it. The game loads `assets/maps/powerup_demo.lua` for `--powerup-demo`.

Initial validation: **1126/1126 checks across 28 suites, exit 0**, including **74/74**
new power-up checks. Latest inventory carry-over validation: **250/250 across
powerups, levels and stage_select**, including **92/92** power-up checks and
accumulation through all four stages. Coverage includes actual Tiled pickups, C/A keyboard
input, movement and jump during throwing, inventory activation in/out of pause,
expiry, death/reload, fast projectiles hitting walls and both enemy types, death
animation cleanup and pause rendering. The inventory preview was inspected.

The broad run exposed three old castle assertions tied to pre-edit encounter
counts. They now check feature presence while the stable fixtures retain exact
loader checks; the user's edited castle was preserved.

Run feature checks from the game folder:

```powershell
& 'C:\Program Files\LOVE\lovec.exe' . --test=powerups --preview
```

This produces `Tests Results/cherry_inventory_preview.png` and the feature
report. Manual playtesting of feel and encounter placement remains useful.
