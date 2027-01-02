# Thorn removal · preview v1

Preview v2 is user-approved and integrated on the thorn-removal line.

- removal-preview-v1.gif repeats the four-second sequence for review.
- removal-v1.png contains eight 768×256 frames in two columns and four rows.
- The VN uses the PNG at two frames per second and holds its last frame.
- The starting reference is the upper panel of assets/story/castle/thorn_relief.png.
  That original file is retained, with SHA256
  5D68847C6D320C5FBA2147AA51E73667195E312641DC0F2169FDF88ED338C3AC.
- Pink reaches, closes his hand, withdraws the thorn and draws smoke toward
  his wrist. A small red streak appears at the chest wound.
- This is a simple eight-frame animation with stepped movement.
- Preview v2 uses a line image override on the Guide line beginning
  "The thorn comes free..." in contact. Keep the original wound picture
  for Pink's preceding line and the existing relief image afterward.

Engine playback support lives in src/narrative/panel.lua and mode.lua.
The narrative and selector suites passed 181/181 checks after the change.
## Preview v2

removal-preview-v2.gif and removal-v2.png add more blood flowing downward
in frames 6, 7 and 8. The first five frames match v1 pixel for pixel.
The rest of each final frame is preserved outside the added blood.
Timing remains eight frames over four seconds. The runtime copy is assets/story/castle/thorn_removal.png.