# Platformer project — vision and current summary

> **Current direction — Session 2 close:** next develop **2.1–2.4** and more
> power-ups (including extra life). **From 2.2 onward**, harder enemies and
> less "cute", more "ugly" art make enemies/stages increasingly corrupted
> and harder as part of the story, after an SMB-clone-like opening. Future
> bigger monsters/stages require more pixel-art learning. [Agreed plan](../Levels/WORLD_2_AND_STORY.md).

Updated at **Session 2 close, December 27, 2026**.
[README](../../README.md), [current handoff](../01%20Main%20Docs/SESSION%20HANDOFF.md),
[story/World 2 plan](../Levels/WORLD_2_AND_STORY.md).

## Purpose and story

A Lua/LÖVE2D platformer used to learn game systems and develop a playable game.
The beginning deliberately resembles an **SMB clone**, with familiar platforming
and cute art. **Starting at level 2.2 onward**, harder enemies appear and the art
becomes less "cute" and more "ugly". Enemies and stages become increasingly
corrupted and harder as part of the story. The onset is 2.2, not 2.1.

The user will eventually need to **learn more pixel art for bigger monsters and
stages**. Pixelorama/PixelLab learning remains a supporting goal; no tool setup
or new original art is claimed verified by this closing document.

## Accepted state

The user is happy with **the end monster of 1.4 (Mask Dude)** and the whole
**cherry power-up, inventory, lives and continues/retries behavior**. Earlier
1.1/1.2/castle acceptance is retained; preserve all user layouts/assets.

Four stages 1.1–1.4 are registered. Mask Dude has 5HP, safe chase hops about every
2s and five health segments; reaching the exit wins even with the boss alive.
Cherry pickup starts 30s when inactive; pickups during active power enter
inventory without refreshing time. C throws straight rocks, A activates stock,
Tab shows inventory. Stock persists across deaths, retries, reloads and levels.
Three lives + two shared retries give nine base lives. R/Q is offered at zero
lives; final loss/Q shows white Game Over for 3s, clears stock and returns to
selection. Normal R reload preserves the budget. Active power resets on death/
reload/stage changes. Display is 512×288 enlarged to 1280×720 (2.5×).

New Tiled placements use visual templates, old points remain compatible.
Spikes, fire bars, moving decks, crushers, crumbling decks and lava are reusable.
The game uses bump, anim8, STI and a custom camera. Main still owns game flow;
SceneManager is not implemented. Three context-specific music tracks are wired.

## Next work

Start **2.1–2.4** and other power-ups such as **extra life**, implementing the
harder/corrupted direction from **2.2 onward**. Specific layouts/enemies, 2.4 boss,
item art, activation and life-cap rules remain undecided. World 2 and extra life
are not implemented yet. Larger art requires deliberate frame/collider/Tiled
alignment and stage-clearance work, not image scaling alone.

Last full implementation validation: 1355/1355 in 30 suites before the final
cherry rule adjustment; latest affected run: 225/225 (powerups 98, retries 127).
No new tests, gameplay edits or commit/push were made for this documentation
close. Work remains local/uncommitted. Earlier vision and notes are preserved
in [the archive](README.md).
