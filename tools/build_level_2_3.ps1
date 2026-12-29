# Initial calm 2.3 layout only. Refuse to overwrite later authored work.
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$path=Join-Path $root 'assets/maps/level_2_3.tmx'
if(Test-Path -LiteralPath $path){throw '2.3 already exists; edit it in Tiled rather than rebuilding.'}
$map=[Text.StringBuilder]::new()
[void]$map.AppendLine('<?xml version="1.0" encoding="UTF-8"?>')
[void]$map.AppendLine('<map version="1.10" tiledversion="1.12.2" orientation="orthogonal" renderorder="right-down" width="80" height="11" tilewidth="32" tileheight="32" infinite="0" nextlayerid="5" nextobjectid="30" backgroundcolor="#3a3a6e">')
[void]$map.AppendLine('<editorsettings><export target="level_2_3.lua" format="lua"/></editorsettings>')
[void]$map.AppendLine('<properties><property name="activate_enemies_on_view" type="bool" value="true"/></properties>')
[void]$map.AppendLine('<tileset firstgid="1" source="../editor/tilesets/cave.tsx"/>')
foreach($s in @(@(61,'preview_player_spawn'),@(62,'preview_owlet_monster'),@(63,'preview_dude_monster'),@(64,'cherry'))){
 [void]$map.AppendLine(('<tileset firstgid="{0}" source="../editor/tilesets/{1}.tsx"/>' -f $s[0],$s[1]))
}
foreach($name in @('ground','obstacles')){
 $id=if($name -eq 'ground'){1}else{2}
 [void]$map.AppendLine(('<layer id="{0}" name="{1}" width="80" height="11">' -f $id,$name))
 if($name -eq 'ground'){[void]$map.AppendLine('<properties><property name="collidable" type="bool" value="true"/></properties>')}
 $cells=[Collections.Generic.List[string]]::new()
 for($y=0;$y -lt 11;$y++){for($x=0;$x -lt 80;$x++){
  $tile=0
  if($name -eq 'ground'){
   if($y -eq 9){$tile=2}elseif($y -eq 10){$tile=12}
   elseif($y -eq 3 -and $x -ge 10 -and $x -le 69){$tile=2}
   elseif($y -eq 7 -and $x -ge 44 -and $x -le 49){$tile=2}
  }
  $cells.Add([string]$tile)
 }}
 [void]$map.AppendLine('<data encoding="csv">'+($cells -join ',')+'</data></layer>')
}
$script:placement=0
function Place($name,$x,$bottom){$script:placement++;[void]$map.AppendLine(('<object id="{0}" template="../editor/visual_templates/{1}.tx" x="{2}" y="{3}"/>' -f $script:placement,$name,$x,$bottom))}
[void]$map.AppendLine('<objectgroup id="3" name="spawn" draworder="index">')
Place 'player_spawn' 64 288
foreach($x in @(128,192,256)){Place 'cherry' $x 288}
foreach($x in @(480,576,672)){Place 'owlet_monster' $x 288}
foreach($x in @(896,992,1088)){Place 'dude_monster' $x 288}
foreach($x in @(1440,1504,1568)){Place 'cherry' $x 224}
foreach($x in @(1664,1760,1856)){Place 'owlet_monster' $x 288}
foreach($x in @(2048,2144,2240)){Place 'dude_monster' $x 288}
Place 'cherry' 2432 288
[void]$map.AppendLine('</objectgroup><objectgroup id="4" name="hazards"/></map>')
[IO.File]::WriteAllText($path,$map.ToString(),[Text.UTF8Encoding]::new($false))
$export=Start-Process 'C:/Program Files/Tiled/tiled.exe' -ArgumentList @('--new-instance','--embed-tilesets','--detach-templates','--export-map','lua','assets/maps/level_2_3.tmx','assets/maps/level_2_3.lua') -WorkingDirectory $root -WindowStyle Hidden -PassThru -Wait
if($export.ExitCode -ne 0){throw 'Tiled export failed'}
Write-Output 'Built 2560px calm level 2.3, two normal Owlet/Dude sequences and no hazards.'
