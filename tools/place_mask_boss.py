"""Add the approved boss only. Preserve all existing level objects/terrain."""
from pathlib import Path
import re
import xml.etree.ElementTree as ET

path = Path(__file__).resolve().parents[1] / "assets/maps/level_1_4.tmx"
source = path.read_bytes().decode("utf-8")
root = ET.fromstring(source)
spawn = root.find("./objectgroup[@name='spawn']")
if any(o.get("template", "").endswith("/mask_dude.tx") or o.get("name") == "mask_dude_spawn"
       for o in spawn.findall("object")):
    print("Mask Dude already placed; left existing placement unchanged.")
else:
    newline = "\r\n" if "\r\n" in source else "\n"
    # Allocate after every actual tile/tileset, including future user additions.
    last = 0
    for ts in root.findall("tileset"):
        definition = ts
        if ts.get("source"):
            definition = ET.parse(path.parent / ts.get("source")).getroot()
        last = max(last, int(ts.get("firstgid")) + int(definition.get("tilecount", "1")))
    tileset = f' <tileset firstgid="{last}" source="../editor/tilesets/mask_dude.tsx"/>{newline}'
    insert_at = source.index(" <layer")
    source = source[:insert_at] + tileset + source[insert_at:]
    object_id = max(int(root.get("nextobjectid")),
        1 + max(int(o.get("id")) for o in root.iter("object")))
    pattern = r'(<objectgroup\b[^>]*name="spawn"[^>]*>)(.*?)( </objectgroup>)'
    match = re.search(pattern, source, flags=re.S)
    assert match, "Expected spawn object layer"
    addition = f'  <object id="{object_id}" template="../editor/visual_templates/mask_dude.tx" x="3712" y="288"/>{newline}'
    source = source[:match.start(3)] + addition + source[match.start(3):]
    source = re.sub(r'nextobjectid="\d+"', f'nextobjectid="{object_id+1}"', source, count=1)
    path.write_bytes(source.encode("utf-8"))
    print(f"Added Mask Dude #{object_id} at world top-left (3712,256), near castle exit.")
