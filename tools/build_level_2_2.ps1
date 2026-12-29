# Builds only the new 2.2 test map; existing authored levels are untouched.
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
function Write-GameFile($path,$text){[IO.File]::WriteAllText((Join-Path $root $path),$text,[Text.UTF8Encoding]::new($false))}
Write-GameFile 'assets/editor/tilesets/mutated_owlet.tsx' @'
<?xml version="1.0" encoding="UTF-8"?>
<tileset version="1.10" tiledversion="1.12.2" name="mutated_owlet" tilewidth="48" tileheight="48" tilecount="1" columns="1" objectalignment="bottomleft">
 <image source="../../sprites/enemies/Mutated Owlet/Preview.png" width="48" height="48"/>
</tileset>
'@
Write-GameFile 'assets/editor/visual_templates/mutated_owlet.tx' @'
<?xml version="1.0" encoding="UTF-8"?>
<template>
 <tileset firstgid="1" source="../tilesets/mutated_owlet.tsx"/>
 <object name="mutated_owlet_spawn" gid="1" width="48" height="48">
  <properties><property name="editor_preview" type="bool" value="true"/></properties>
 </object>
</template>
'@
$map=[Text.StringBuilder]::new()
[void]$map.AppendLine('<?xml version="1.0" encoding="UTF-8"?>')
[void]$map.AppendLine('<map version="1.10" tiledversion="1.12.2" orientation="orthogonal" renderorder="right-down" width="96" height="11" tilewidth="32" tileheight="32" infinite="0" nextlayerid="5" nextobjectid="20" backgroundcolor="#3a3a6e">')
[void]$map.AppendLine('<editorsettings><export target="level_2_2.lua" format="lua"/></editorsettings>')
[void]$map.AppendLine('<tileset firstgid="1" source="../editor/tilesets/cave.tsx"/>')
[xml]$template=Get-Content (Join-Path $root 'assets/maps/stage_template.tmx') -Raw
[void]$map.AppendLine($template.map.tileset[1].OuterXml)
foreach($spec in @(@(62,'preview_player_spawn'),@(63,'preview_owlet_monster'),@(64,'mutated_owlet'),@(65,'cherry'))){
 [void]$map.AppendLine(('<tileset firstgid="{0}" source="../editor/tilesets/{1}.tsx"/>' -f $spec[0],$spec[1]))
}
foreach($name in @('ground','obstacles')){
 $id=if($name -eq 'ground'){1}else{2}
 [void]$map.AppendLine(('<layer id="{0}" name="{1}" width="96" height="11">' -f $id,$name))
 if($name -eq 'ground'){[void]$map.AppendLine('<properties><property name="collidable" type="bool" value="true"/></properties>')}
 $cells=[Collections.Generic.List[string]]::new()
 for($y=0;$y -lt 11;$y++){for($x=0;$x -lt 96;$x++){
  $tile=0
  if($name -eq 'ground'){
   if($y -eq 9){$tile=2}elseif($y -eq 10){$tile=12}
   elseif($y -eq 7 -and (($x -ge 23 -and $x -le 26) -or ($x -ge 77 -and $x -le 80))){$tile=2}
  }elseif($y -eq 8 -and $x -in @(12,82)){$tile=61}
  $cells.Add([string]$tile)
 }}
 [void]$map.AppendLine('<data encoding="csv">'+($cells -join ',')+'</data></layer>')
}
$script:placement=0
function Place($name,$x,$bottom){$script:placement++;[void]$map.AppendLine(('<object id="{0}" template="../editor/visual_templates/{1}.tx" x="{2}" y="{3}"/>' -f $script:placement,$name,$x,$bottom))}
[void]$map.AppendLine('<objectgroup id="3" name="spawn" draworder="index">')
Place 'player_spawn' 64 288
foreach($x in @(896,1088,1280)){Place 'owlet_monster' $x 288}
Place 'mutated_owlet' 1536 288
foreach($x in @(160,704,1376,1456,2016,2352)){Place 'cherry' $x 288}
[void]$map.AppendLine('</objectgroup><objectgroup id="4" name="hazards"/></map>')
Write-GameFile 'assets/maps/level_2_2.tmx' $map.ToString()
$export=Start-Process 'C:/Program Files/Tiled/tiled.exe' -ArgumentList @('--new-instance','--embed-tilesets','--detach-templates','--export-map','lua','assets/maps/level_2_2.tmx','assets/maps/level_2_2.lua') -WorkingDirectory $root -WindowStyle Hidden -PassThru -Wait
if($export.ExitCode -ne 0){throw 'Tiled export failed'}
Write-Output 'Built and exported 3072px test stage 2.2, mutated Owlet at X1536.'
