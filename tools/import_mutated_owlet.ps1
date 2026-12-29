# Extract the user-provided PixelLab sheet without scaling any artwork.
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$root=Split-Path $PSScriptRoot -Parent
$source=Join-Path $root 'art/imports/A_corrupted_owl_monster'
$meta=Get-Content (Join-Path $source 'A_corrupted_owl_monster-Idle.json') -Raw | ConvertFrom-Json
if ($meta.spritesheet.cell_size.width -ne 80 -or $meta.spritesheet.cell_size.height -ne 80) { throw 'Unexpected cell size' }
$sheet=[Drawing.Bitmap]::new((Join-Path $source $meta.spritesheet.path))
if ($sheet.Width -ne 640 -or $sheet.Height -ne 320) {throw 'Unexpected sheet dimensions'}
$destination=Join-Path $root 'assets/sprites/enemies/Mutated Owlet'
New-Item -ItemType Directory -Path $destination -Force | Out-Null
foreach($spec in @(@(1,6,'Walk',$true),@(2,6,'Run',$true),@(3,4,'Idle',$false))) {
    $row,$frames,$name,$flip=$spec
    $strip=[Drawing.Bitmap]::new(48*$frames,48,[Drawing.Imaging.PixelFormat]::Format32bppArgb)
    for($frame=0;$frame -lt $frames;$frame++) {
        # One fixed crop for every frame: X15..62, Y16..63. A centered X16
        # crop would cut one pixel from the running beak. Preserve alignment.
        for($y=0;$y -lt 80;$y++){for($x=0;$x -lt 80;$x++){
            $pixel=$sheet.GetPixel($frame*80+$x,$row*80+$y)
            if($pixel.A -gt 0 -and ($x -lt 15 -or $x -gt 62 -or $y -lt 16 -or $y -gt 63)){throw "Crop clips $name frame $frame"}
        }}
        for($y=0;$y -lt 48;$y++){for($x=0;$x -lt 48;$x++){
            $targetX=if($flip){47-$x}else{$x}
            $strip.SetPixel($frame*48+$targetX,$y,$sheet.GetPixel($frame*80+15+$x,$row*80+16+$y))
        }}
    }
    $strip.Save((Join-Path $destination "$name.png"),[Drawing.Imaging.ImageFormat]::Png)
    Write-Output "$name : $($strip.Width)x48; $frames frames; right-facing=$flip"
    if($name -eq 'Idle'){
        $pose=$strip.Clone([Drawing.Rectangle]::new(0,0,48,48),[Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $pose.Save((Join-Path $destination 'Preview.png'),[Drawing.Imaging.ImageFormat]::Png);$pose.Dispose()
    }
    $strip.Dispose()
}
$sheet.Dispose()
