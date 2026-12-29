# Rebuild only the Session 3 test map and its new editor template.
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
function Write-ProjectFile($relativePath, $content) {
    [IO.File]::WriteAllText((Join-Path $projectRoot $relativePath), $content, [Text.UTF8Encoding]::new($false))
}
Write-ProjectFile 'assets/editor/tilesets/parasite_dude.tsx' @'
<?xml version="1.0" encoding="UTF-8"?>
<tileset version="1.10" tiledversion="1.12.2" name="parasite_dude" tilewidth="48" tileheight="48" tilecount="1" columns="1" objectalignment="bottomleft">
 <image source="../../sprites/enemies/Parasite Dude/Idle.png" width="48" height="48"/>
</tileset>
'@
Write-ProjectFile 'assets/editor/visual_templates/parasite_dude.tx' @'
<?xml version="1.0" encoding="UTF-8"?>
<template>
 <tileset firstgid="1" source="../tilesets/parasite_dude.tsx"/>
 <object name="parasite_dude_spawn" gid="1" width="48" height="48">
  <properties><property name="editor_preview" type="bool" value="true"/></properties>
 </object>
</template>
'@
$mapText = [Text.StringBuilder]::new()
[void]$mapText.AppendLine('<?xml version="1.0" encoding="UTF-8"?>')
[void]$mapText.AppendLine('<map version="1.10" tiledversion="1.12.2" orientation="orthogonal" renderorder="right-down" width="112" height="11" tilewidth="32" tileheight="32" infinite="0" nextlayerid="5" nextobjectid="40" backgroundcolor="#3a3a6e">')
[void]$mapText.AppendLine('<editorsettings><export target="level_2_1.lua" format="lua"/></editorsettings>')
[void]$mapText.AppendLine('<tileset firstgid="1" source="../editor/tilesets/cave.tsx"/>')
[xml]$templateMap = Get-Content (Join-Path $projectRoot 'assets/maps/stage_template.tmx') -Raw
[void]$mapText.AppendLine($templateMap.map.tileset[1].OuterXml)
foreach ($spec in @(@(62,'preview_player_spawn'),@(63,'preview_dude_monster'),@(64,'preview_owlet_monster'),@(65,'parasite_dude'),@(66,'cherry'),@(83,'preview_fire_bar'),@(84,'preview_moving_platform'),@(85,'preview_falling_crusher'),@(86,'preview_crumbling_platform'))) {
    [void]$mapText.AppendLine(('<tileset firstgid="{0}" source="../editor/tilesets/{1}.tsx"/>' -f $spec[0],$spec[1]))
}
foreach ($layerName in @('ground','obstacles')) {
    $layerId = if ($layerName -eq 'ground') {1} else {2}
    [void]$mapText.AppendLine(('<layer id="{0}" name="{1}" width="112" height="11">' -f $layerId,$layerName))
    if ($layerName -eq 'ground') { [void]$mapText.AppendLine('<properties><property name="collidable" type="bool" value="true"/></properties>') }
    $cells = [Collections.Generic.List[string]]::new()
    for ($y=0;$y -lt 11;$y++) { for ($x=0;$x -lt 112;$x++) {
        $tile = 0
        if ($layerName -eq 'ground') {
            if ($y -eq 9 -and $x -notin 28..30) { $tile=2 }
            elseif ($y -eq 10 -and $x -notin 28..30) { $tile=12 }
            elseif ($y -eq 7 -and (($x -ge 14 -and $x -le 17) -or ($x -ge 78 -and $x -le 81))) { $tile=2 }
        } elseif ($y -eq 8 -and $x -in @(20,21,84,85)) { $tile=61 }
        $cells.Add([string]$tile)
    } }
    [void]$mapText.AppendLine('<data encoding="csv">'+($cells -join ',')+'</data></layer>')
}
$script:objectId = 0
function Add-Placement($templateName, $x, $bottomY, $properties='') {
    $script:objectId++
    [void]$mapText.AppendLine(('<object id="{0}" template="../editor/visual_templates/{1}.tx" x="{2}" y="{3}">{4}</object>' -f $script:objectId,$templateName,$x,$bottomY,$properties))
}
[void]$mapText.AppendLine('<objectgroup id="3" name="spawn" draworder="index">')
Add-Placement 'player_spawn' 64 288
foreach ($spec in @(@(384,'dude_monster'),@(1088,'owlet_monster'),@(2464,'dude_monster'),@(3264,'owlet_monster'))) { Add-Placement $spec[1] $spec[0] 288 }
Add-Placement 'parasite_dude' 1792 288
foreach ($x in @(160,1184,1376,1472,2208)) { Add-Placement 'cherry' $x 288 }
[void]$mapText.AppendLine('</objectgroup><objectgroup id="4" name="hazards" draworder="index">')
Add-Placement 'fire_bar' 720 240 '<properties><property name="length" type="int" value="2"/><property name="speed" type="float" value="45"/></properties>'
Add-Placement 'moving_platform' 864 256 '<properties><property name="distance" type="float" value="160"/><property name="speed" type="float" value="50"/></properties>'
Add-Placement 'falling_crusher' 2848 128
Add-Placement 'crumbling_platform' 3040 224
[void]$mapText.AppendLine('</objectgroup></map>')
Write-ProjectFile 'assets/maps/level_2_1.tmx' $mapText.ToString()
Write-Output 'Built 3584px test stage with Parasite Dude at midpoint x=1792.'
