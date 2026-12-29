param(
  [string]$Root = "C:\Flutter_Projects\vitalx",
  [string[]]$Ids = @(),
  [int]$StartIndex = 0,
  [int]$Count = 0,
  [string]$Tag = "main",
  [switch]$SkipRender
)
$ErrorActionPreference = 'Continue'
$temp = "C:\Users\Asif Mandal\AppData\Local\Temp\opencode\blender\frames_$Tag"
$assets = Join-Path $Root "assets\trainer"
New-Item -ItemType Directory -Force -Path $assets | Out-Null
New-Item -ItemType Directory -Force -Path $temp | Out-Null
if ($Ids.Count -eq 0) {
  $manifest = Get-Content (Join-Path $Root "tool\trainer\cache\manifest.json") -Raw | ConvertFrom-Json
  $allIds = $manifest | ForEach-Object { $_.id }
  if ($Count -gt 0) {
    $end = [math]::Min($allIds.Count - 1, $StartIndex + $Count - 1)
    $Ids = $allIds[$StartIndex..$end]
  } else {
    $Ids = $allIds
  }
}
$blender = "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe"
$blend = Join-Path $Root "tool\trainer\trainer_base.blend"
$script = Join-Path $Root "tool\trainer\render_trainer.py"
$log = "C:\Users\Asif Mandal\AppData\Local\Temp\opencode\blender\render_all_${Tag}_log.txt"
$total = $Ids.Count * 3
$done = 0
foreach ($id in $Ids) {
  foreach ($cam in @('threeQuarter','front','side')) {
    $out = "$temp\$id\$cam"
    $sheet = "$assets\${id}_$cam.webp"
    if (-not $SkipRender -or -not (Test-Path "$out\frame_048.png")) {
      if (Test-Path $out) { Remove-Item -Recurse -Force $out }
      & $blender -b $blend --python $script -- --demo $id --cam $cam --out $out *>> $log
      if ($LASTEXITCODE -ne 0) { "RENDER_FAIL $id $cam" }
    }
    if (Test-Path "$out\frame_048.png") {
      $png = "$temp\sheet_${id}_$cam.png"
      $tmpWebp = "$temp\sheet_${id}_$cam.webp"
      ffmpeg -y -hide_banner -loglevel error -framerate 30 -start_number 1 -i "$out\frame_%03d.png" -vf "tile=8x6" -frames:v 1 $png
      ffmpeg -y -hide_banner -loglevel error -i $png -c:v libwebp -lossless 0 -quality 80 -compression_level 6 -pix_fmt yuva420p $tmpWebp
      Move-Item -Force $tmpWebp $sheet
      Remove-Item -Force $png -ErrorAction SilentlyContinue
      Remove-Item -Recurse -Force $out -ErrorAction SilentlyContinue
      $done++
      "SHEET [$Tag] $id $cam $([math]::Round((Get-Item $sheet).Length/1KB))KB ($done/$total)"
    } else {
      "MISSING_FRAMES [$Tag] $id $cam"
    }
  }
}
"ALL_DONE [$Tag] $done/$total"
