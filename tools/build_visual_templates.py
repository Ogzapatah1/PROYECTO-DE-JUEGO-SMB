"""Build editor-only resources; never rewrite the four existing levels."""
from pathlib import Path
import json
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
EDITOR = ROOT / "assets/editor"
DEFS = {
    "player_spawn": (32, 32), "dude_monster": (32, 32),
    "owlet_monster": (32, 32), "moving_platform": (64, 16),
    "crumbling_platform": (64, 16), "falling_crusher": (64, 64),
    "fire_bar": (128, 32), "lava": (64, 32),
}

def write_xml(path, element):
    ET.indent(element, space=" ")
    ET.ElementTree(element).write(path, encoding="UTF-8", xml_declaration=True)

for name, (width, height) in DEFS.items():
    tileset = ET.Element("tileset", version="1.10", tiledversion="1.12.2",
        name="preview_" + name, tilewidth=str(width), tileheight=str(height),
        tilecount="1", columns="1", objectalignment="bottomleft")
    ET.SubElement(tileset, "image", source=f"../previews/{name}.png",
        width=str(width), height=str(height))
    write_xml(EDITOR / "tilesets" / f"preview_{name}.tsx", tileset)

    # Copy behavior defaults into NEW templates; preserve all legacy files/links.
    old = ET.parse(EDITOR / "templates" / f"{name}.tx").getroot().find("object")
    template = ET.Element("template")
    ET.SubElement(template, "tileset", firstgid="1", source=f"../tilesets/preview_{name}.tsx")
    obj = ET.SubElement(template, "object", name=old.get("name"), gid="1",
        width=str(width), height=str(height))
    props = old.find("properties")
    if props is None:
        props = ET.Element("properties")
    obj.append(props)
    ET.SubElement(props, "property", name="editor_preview", type="bool", value="true")
    write_xml(EDITOR / "visual_templates" / f"{name}.tx", template)

# Separate review map, deliberately not registered in the stage selector.
width, height = 40, 11
m = ET.Element("map", version="1.10", tiledversion="1.12.2", orientation="orthogonal",
    renderorder="right-down", width=str(width), height=str(height), tilewidth="32",
    tileheight="32", infinite="0", nextlayerid="6", nextobjectid="30", backgroundcolor="#3a3a6e")
props = ET.SubElement(m, "properties")
ET.SubElement(props, "property", name="theme", value="castle")
ET.SubElement(m, "tileset", firstgid="1", source="../editor/tilesets/cave.tsx")
for gid, name in enumerate(DEFS, start=61):
    ET.SubElement(m, "tileset", firstgid=str(gid), source=f"../editor/tilesets/preview_{name}.tsx")
for layer_id, name in [(1, "ground"), (2, "obstacles")]:
    layer = ET.SubElement(m, "layer", id=str(layer_id), name=name, width=str(width), height=str(height))
    if name == "ground":
        p = ET.SubElement(layer, "properties")
        ET.SubElement(p, "property", name="collidable", type="bool", value="true")
    rows = []
    for y in range(height):
        rows.append(",".join(str(2 if name == "ground" and y == 10 and not 34 <= x <= 37 else 0)
            for x in range(width)))
    ET.SubElement(layer, "data", encoding="csv").text = "\n" + ",\n".join(rows) + "\n"
spawn = ET.SubElement(m, "objectgroup", id="3", name="spawn", draworder="index")
hazards = ET.SubElement(m, "objectgroup", id="4", name="hazards", draworder="index")
labels = ET.SubElement(m, "objectgroup", id="5", name="Editor labels", draworder="index")
placements = [
    ("player_spawn", 64, 288), ("dude_monster", 192, 288),
    ("owlet_monster", 320, 288), ("moving_platform", 448, 240),
    ("crumbling_platform", 576, 288), ("falling_crusher", 704, 176),
    ("fire_bar", 864, 272), ("lava", 1088, 320),
]
for index, (name, x, top) in enumerate(placements, start=1):
    w, h = DEFS[name]
    layer = spawn if name in ("player_spawn", "dude_monster", "owlet_monster") else hazards
    attrs = dict(id=str(index), template=f"../editor/visual_templates/{name}.tx", x=str(x), y=str(top+h))
    if name == "lava": attrs.update(width="128", height="32")
    ET.SubElement(layer, "object", attrs)
    label = ET.SubElement(labels, "object", id=str(index+10), x=str(x-16), y="80", width="128", height="50")
    ET.SubElement(label, "text", pixelsize="12", color="#ffffff", wrap="1").text = name.replace("_", " ")
# One old point proves mixed maps remain supported without a migration.
legacy = ET.SubElement(spawn, "object", id="9", name="dude_monster_spawn", x="384", y="288")
ET.SubElement(legacy, "point")
label = ET.SubElement(labels, "object", id="19", x="368", y="200", width="96", height="50")
ET.SubElement(label, "text", pixelsize="12", color="#ffffff", wrap="1").text = "Old point\n(still works)"
write_xml(ROOT / "assets/maps/visual_objects_preview.tmx", m)

# New-stage starter uses the visual player marker. Existing levels are untouched.
starter_path = ROOT / "assets/maps/stage_template.tmx"
starter = ET.parse(starter_path).getroot()
if not any(t.get("source", "").endswith("preview_player_spawn.tsx") for t in starter.findall("tileset")):
    starter.insert(2, ET.Element("tileset", firstgid="62", source="../editor/tilesets/preview_player_spawn.tsx"))
player = starter.find("./objectgroup[@name='spawn']/object")
player.attrib.clear()
player.attrib.update(id="1", template="../editor/visual_templates/player_spawn.tx", x="64", y="288")
for child in list(player): player.remove(child)
write_xml(starter_path, starter)

project_path = ROOT / "Platformer SMB.tiled-project"
project = json.loads(project_path.read_text(encoding="utf-8-sig"))
project["folders"] = ["assets/editor/visual_templates", "assets/maps", "assets/editor/tilesets", "assets/sprites"]
project_path.write_text(json.dumps(project, indent=4) + "\n", encoding="utf-8")
print("Built 8 visual templates, their tilesets, and the separate review map. Existing levels untouched.")
