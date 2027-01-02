# Writing the castle conversation

Open [castle_encounter.lua](../../src/narrative/stories/castle_encounter.lua)
in your code editor and launch **STORY** from the bottom-right corner of Stage
Select. Keep both windows open. After each edit, save the Lua file, switch back
to the story and press **R**. A successful reload starts at the first line and
clears the choices from the previous preview.

For artwork, jump to [adding illustrations](#7-add-a-new-illustration),
[changing a background](#8-change-the-background-for-one-scene) or
[adding a portrait](#9-add-a-new-character-portrait).

## 1. Give Pink one more line

Search for `pursuit={` inside `scenes`. This is the opening scene because
`start="pursuit"` appears at the top of the file. Inside this scene, replace
just the `lines={ ... },` block with the following example.

```lua
lines={
    {speaker="Guide",text="Two hits. Then it ran. I thought it was leading us into a trap."},
    {speaker="Pink",text="Look at the tracks. It's dragging one foot."},
    {speaker="Pink",text="And look how far apart the prints are."},
    {speaker="Guide",text="It's trying to get away from us."},
},
```

Save, press **R**, then tap **X** twice. Pink's new line about the prints
should be on screen. Each row inside `lines` takes one turn, so the same
character can speak several times in a row. Move a whole row to change
the order, or delete a row to remove a line. Keep at least one per scene.

The `next="chamber",` below the block sends the player to the chamber after
the last line. Adding dialogue above it keeps that transition in place.

**Lua punctuation.** Use straight double quotes around the words and keep the
comma after each closing brace. Apostrophes like `It's` work inside double
quotes. To quote a word inside the dialogue, escape the inner quotes like this.

```lua
{speaker="Pink",text="Did it just say \"wait\"?"},
```

The dialogue panel fits **three wrapped rows** per entry. For a longer speech,
split the text into two entries with the same speaker. This also lets the
player decide how long to pause between thoughts.

## 2. Change who speaks and which portrait appears

The word inside `speaker` controls both the nameplate and the portrait.
For example, replace one row in `chamber.lines` with this one to give the
creature another chance to speak.

```lua
{speaker="Creature",text="Please... let me breathe."},
```

| Exact spelling | Portrait shown |
| --- | --- |
| `"Pink"` | The pink protagonist |
| `"Creature"` | The wounded masked creature |
| `"Guide"` | A question mark for the unseen narrator |

Capitalization matters. A new speaker name appears on the nameplate with an
empty portrait unless you also give it an entry in `portraits`. For example,
to use **Narrator** as the label while keeping the question mark, add the
following row inside `portraits={ ... }` alongside `Guide`, then write
`speaker="Narrator"` on the lines you want to change.

```lua
Narrator="question",
```

The four numbers select a rectangle in the source image, in pixels, in the
order left, top, width, height. The `art` table uses the same format for the
large illustration. A scene's `image` picks one of those illustrations.

## 3. Follow the current story

The names on the left of `={` inside `scenes` are scene IDs. The player sees
the dialogue and choice wording. The engine uses the IDs to find the next scene.

```text
pursuit  (passage)
  └─ chamber  (chamber)
       ├─ Listen → revelation  (wound)
       │             ├─ Help → contact  (wound) → relief  (relief) → rescue ending
       │             └─ Pull back → decline  (chamber) → solo ending
       └─ Walk past → leave  (passage) → solo ending
```

The words in parentheses are the `image` keys. For example, `revelation` and
`contact` share the close-up of the thorn. You can move between scenes even
when the background stays the same.

## 4. Rewrite a choice or change where it leads

Find the first `choices={` inside `chamber`. Here is a replacement for that
whole block with shorter wording and the same two paths.

```lua
choices={
    {text="Put the rock down. Listen.",effect="listen",next="revelation"},
    {text="Keep walking.",next="leave"},
},
```

| Field | What it does |
| --- | --- |
| `text` | The words the player selects. Keep each choice on one row. |
| `next` | The scene to open when the player confirms. Match a scene ID exactly. |
| `effect` | The decision the game records when the player confirms. Omit it for an ordinary transition. |

The first row is highlighted initially. To change the order, swap the **two
complete rows** so the words, destination and decision stay together. The
reader shows the choices after the last line. Use **Up / Down** to highlight
and **X** to commit. Highlighting alone leaves the decision open.

**Keep the decision consistent with the destination.** The first choice's
`effect="listen"` records that Pink heard the creature. At the second choice,
`effect="rescue"` records the rescue, contact with the object and access to the
companion. Rescue requires listening first. Sending a player straight to
`relief` with only `next` would show the rescue dialogue while still giving
the solo ending. A rescue effect on a path that skipped listening raises an
error when the player confirms it.

## 5. Add a new scene on just one branch

Suppose you want a moment of hesitation after Pink decides to listen. Make
both edits below before reloading.

**First**, inside `scenes`, immediately above `revelation={`, insert this
complete scene. Align `hesitation` with `revelation` in the editor.

```lua
        hesitation={
            image="chamber",
            lines={
                {speaker="Pink",text="All right. I'm listening."},
                {speaker="Creature",text="Closer. I can only whisper."},
            },
            next="revelation",
        },
```

**Second**, replace just the listening option in `chamber.choices` with
this row. The new destination is `hesitation`. Keep the listening effect.

```lua
                {text="Put the rock down. Listen.",effect="listen",next="hesitation"},
```

Save and press **R**. Listening now plays two extra lines before the close-up.
Walking past still leads directly to `leave`. If you later remove this scene,
restore the option's destination to `revelation` and delete the entire
`hesitation` block before reloading.

## 6. Edit the ending

Each scene needs **exactly one** way out after its dialogue.

| Exit | When to use it |
| --- | --- |
| `next="chamber",` | Continue automatically to one scene. |
| `choices={ ... },` | Present exactly two options, each with its own `next`. |
| `finish="continue_to_3_1",` | Resolve the encounter and show the preview ending. |

The final scenes are `leave`, `decline` and `relief`. Edit their `lines` for
the last exchange. To change the short message **after** that exchange,
edit `ending` near the top of the file. For example, try this replacement.

```lua
ending={
    solo="You follow the stairs down alone.",
    rescue="The creature waits for you at the foot of the stairs.",
},
```

Both solo paths share `ending.solo`. Give them different last words in
`leave.lines` and `decline.lines`. The rescue path uses `ending.rescue`.
All three request 3.1. In this preview, confirming the ending returns you to
Stage Select or the level you suspended with **V**.

## 7. Add a new illustration

The story file connects each picture to the conversation in two steps.
Give the picture a short name in `art`, then use that name in a scene's
`image` field. Portraits have their own table, `portraits`, and follow the
speaker as the dialogue advances.

**Try it with the existing artwork first.** Open the [castle art folder](../../assets/story/castle/)
and look at [passage_chamber.png](../../assets/story/castle/passage_chamber.png).
It contains two illustrations stacked vertically. Near the top of
[castle_encounter.lua](../../src/narrative/stories/castle_encounter.lua),
find these two entries inside `art={ ... }`.

```lua
passage={"assets/story/castle/passage_chamber.png",0,0,1536,459},
chamber={"assets/story/castle/passage_chamber.png",0,464,1536,560},
```

Read the numbers as **left, top, width, height**. Imagine drawing a selection
rectangle in your image editor. The upper-left corner of the PNG is `0,0`.
Moving right increases the first number. Moving down increases the second.
The last two numbers give the size of your selection in **source pixels**.

| Illustration | Starting point | Size of the selected area |
| --- | --- | --- |
| `passage` | Left edge, top of the PNG | 1536 × 459 pixels |
| `chamber` | Left edge, 464 pixels down | 1536 × 560 pixels |

**To add a new, standalone picture**, try a moonlit stairway for the moment
Pink walks past the creature.

1. Save your illustration as `moonlit_stairs.png` in `assets/story/castle/`.
   In Windows, right-click the PNG and open **Properties → Details** to check
   its dimensions. This example assumes **1024 × 368**.
2. Inside `art={ ... }`, add the following row below `relief`, before the
   closing `},`. Use the actual width and height of your PNG.

```lua
        stairs={"assets/story/castle/moonlit_stairs.png",0,0,1024,368},
```

3. Keep the path relative to the game folder that contains `main.lua`.
   Use forward slashes and match the file's spelling and capitalization.
   Save the script and press **R**. The picture is now available to scenes.
   Assign it in section 8 to see it on screen.

The reader fits the selected area inside **512 × 184** while preserving
its proportions. A 1024 × 368 panorama fills that space. A taller image,
such as a 16:9 illustration, leaves space on the sides. Keep faces and other
important details away from the lower-left edge, where the portrait and
nameplate overlap the illustration.

## 8. Change the background for one scene

For a quick experiment using only the included art, search for `leave={`
under `scenes`. Change its `image="passage",` line to the following.

```lua
image="chamber",
```

Save and press **R**, advance to the first decision and choose the **second**
option to walk past the creature. Pink's departure now takes place in the
chamber. The opening still uses the passage.

If you added the stairway in section 7, replace that same line with this one.

```lua
image="stairs",
```

Use the short name from `art` here. The PNG path belongs in the `art` entry.
Changing a scene's `image` affects that scene alone. Changing the definition
of `passage` in `art` affects **every** scene that uses it, including both
`pursuit` and `leave` in the original script.

**To change the illustration halfway through a conversation**, start a new
scene at the line where you want the picture to change. Move the remaining
lines and the original exit into that new scene. Give the first scene a
`next` pointing to it. Section 5 shows how to connect scenes. The current
reader uses one background throughout a scene, including its choices.

## 9. Add a new character portrait

Imagine a castle guard calling out as Pink follows the tracks. Here are two
ways to give the guard a portrait. Pick one entry for `Guard`.

**Use a separate portrait file.** Save a square portrait as
`assets/story/castle/guard.png`. A transparent background lets the dark frame
show around the character. For a **256 × 256** file, add this row inside
`portraits={ ... }`, alongside `Pink`, `Creature` and `Guide`.

```lua
        Guard={"assets/story/castle/guard.png",0,0,256,256},
```

**Or try a crop from an existing illustration.** To test the wiring
immediately, use the masked face as a temporary portrait for the guard.
This example uses a PNG already in the project.

```lua
        Guard={"assets/story/castle/passage_chamber.png",740,476,308,308},
```

Now add this row inside `pursuit.lines`, immediately after Pink comments on
the tracks. Leave the scene's `next="chamber",` in place.

```lua
                {speaker="Guard",text="The footprints stop at the iron gate."},
```

Save, press **R** and tap **X** twice from the original opening. You should see
**Guard** on the nameplate, the new portrait on the left and the footprints
line beside it. If you added extra opening lines in section 1, keep advancing
until you reach the guard.

The reader fits the portrait inside **84 × 86** logical pixels. A tight square
crop around the face keeps the expression readable. You can reuse a larger
illustration by selecting the face in your image editor and copying the
selection's X, Y, width and height into the portrait row.

For a name containing spaces, use Lua's bracket spelling for the portrait key.
For example, replace `Guard` with `["Castle Guard"]` in the portrait table and
use `speaker="Castle Guard"` in the dialogue. The same speaker always uses the
same portrait throughout this story.

## 10. Check your edits

| Try this path | What to look for |
| --- | --- |
| Walk past | Pink leaves without hearing the request. |
| Listen, then pull back | The creature explains the thorn. Pink leaves alone. |
| Listen, then help | The thorn comes free, Pink notices the mark and the creature offers a ride. |

Press **R** between runs. If reloading fails, the last working conversation
stays open. Read the message at the top, correct the file, save and press **R**
again. For a syntax error, check the indicated line and the one just above it.

| Message | What to check |
| --- | --- |
| `Missing scene` | Check the spelling and capitalization of each `next` and `start`. |
| `Unreachable scene` | Follow a path from `pursuit` to the named scene. Redirecting an option may have left its old destination disconnected. |
| `Circular path` | A link goes back to a scene already on this path. Give it a forward destination. |
| `Expected one exit` | Keep one of `next`, `choices` or `finish` on the scene. |
| `Dialogue too long` or `Choice too long` | Split a speech, shorten the speaker name or shorten the option. |
| `Missing panel in leave` | Match the scene's `image` to a key inside `art`. Check spelling and capitalization. |
| `Invalid art crop` | Check that left + width fits the PNG width and top + height fits its height. Use positive widths and heights. |
| File fails to load | Check the path, file extension and spelling. The reader loads every registered illustration and portrait when you press R, even on branches you haven't visited. |
| Name appears with an empty portrait | Match the dialogue's `speaker` to a key in `portraits`, including spaces and capital letters. |
| Another scene changed too | Give the new picture a unique key in `art` and change only the intended scene's `image`. |

For the complete controls, see the [visual novel playtest guide](VISUAL_NOVEL.md).

## 10. Short animations on a specific line

The reader accepts a regular image crop or a sprite sheet. All animation frames
have the same size and sit in row order, from left to right. For example,

```lua
-- Approved four-second clip, used on the thorn-removal line.
removal={"assets/story/castle/thorn_removal.png",0,0,768,256,
    frames=8,columns=2,fps=2},
```

This plays eight frames in four seconds, then holds the last frame.
Put the entry in the story's art table. Add image="removal" to the single
dialogue line that should start it. Other lines use their scene's image.
The clock starts when the displayed image changes. Revealing the text with
an activation key keeps the animation running. R builds a fresh reader.
Advancing to another image replaces the animation immediately.

The user approved preview v2. The Guide line beginning "The thorn comes free..." uses this clip. The
original image remains stored in assets/story/castle/thorn_relief.png.