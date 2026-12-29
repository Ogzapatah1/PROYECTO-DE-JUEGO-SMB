"""Build a separate practice map and visual cherry template; leave stages intact."""
from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
def write(path, element):
    ET.indent(element, space=" ")
    ET.ElementTree(element).write(ROOT / path, encoding="UTF-8", xml_declaration=True)

tileset = ET.Element("tileset", version="1.10", tiledversion="1.12.2", name="cherry",
    tilewidth="32", tileheight="32", tilecount="17", columns="17", objectalignment="bottomleft")
ET.SubElement(tileset, "image", source="../../sprites/PowerUps/Cherries.png", width="544", height="32")
write("assets/editor/tilesets/cherry.tsx", tileset)
template = ET.Element("template")
ET.SubElement(template, "tileset", firstgid="1", source="../tilesets/cherry.tsx")
obj = ET.SubElement(template, "object", name="cherry", gid="1", width="32", height="32")
properties = ET.SubElement(obj, "properties")
ET.SubElement(properties, "property", name="editor_preview", type="bool", value="true")
write("assets/editor/visual_templates/cherry.tx", template)

width, height = 64, 11
root = ET.Element("map", version="1.10", tiledversion="1.12.2", orientation="orthogonal",
    renderorder="right-down", width=str(width), height=str(height), tilewidth="32", tileheight="32",
    infinite="0", nextlayerid="5", nextobjectid="20", backgroundcolor="#3a3a6e")
ET.SubElement(root, "tileset", firstgid="1", source="../editor/tilesets/cave.tsx")
for firstgid, name in [(61,"preview_player_spawn"),(62,"preview_dude_monster"),
    (63,"preview_owlet_monster"),(64,"cherry")]:
    ET.SubElement(root,"tileset",firstgid=str(firstgid),source=f"../editor/tilesets/{name}.tsx")
for index, name in [(1,"ground"),(2,"obstacles")]:
    layer=ET.SubElement(root,"layer",id=str(index),name=name,width=str(width),height=str(height))
    if name=="ground":
        p=ET.SubElement(layer,"properties")
        ET.SubElement(p,"property",name="collidable",type="bool",value="true")
    cells=[]
    for y in range(height):
        for x in range(width):
            tile=0
            if name=="ground":
                if y==9: tile=2
                elif y==10: tile=12
                elif x==36 and y in (7,8): tile=2
            cells.append(str(tile))
    ET.SubElement(layer,"data",encoding="csv").text="\n"+",".join(cells)+"\n"
spawn=ET.SubElement(root,"objectgroup",id="3",name="spawn",draworder="index")
for index,(name,x,y) in enumerate([
    ("player_spawn",64,256),("cherry",160,256),("cherry",224,256),("cherry",288,256),
    ("dude_monster",448,256),("owlet_monster",672,256),("dude_monster",960,256),
    ("cherry",608,192),("cherry",1056,256)],start=1):
    ET.SubElement(spawn,"object",id=str(index),template=f"../editor/visual_templates/{name}.tx",
        x=str(x),y=str(y+32))
ET.SubElement(root,"objectgroup",id="4",name="hazards")
write("assets/maps/powerup_demo.tmx",root)
print("Created cherry.tx and separate powerup_demo.tmx. Existing stages untouched.")
