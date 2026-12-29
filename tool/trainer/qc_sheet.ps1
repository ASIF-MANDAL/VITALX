param([string]$IdList, [string]$Prefix = 'qc')
$Ids = $IdList -split ','
$base = "C:\Users\Asif Mandal\AppData\Local\Temp\opencode\blender\frames"
$qc = "C:\Users\Asif Mandal\AppData\Local\Temp\opencode\blender\qc"
New-Item -ItemType Directory -Force -Path $qc | Out-Null
foreach ($id in $Ids) {
  $src = "$base\$id\threeQuarter"
  $tmp = "$qc\tmp_$id"
  New-Item -ItemType Directory -Force -Path $tmp | Out-Null
  $n = 1
  foreach ($f in @('001','006','011','016','021','026')) {
    Copy-Item "$src\frame_$f.png" "$tmp\p_$(('{0:D2}' -f $n)).png" -Force
    $n++
  }
  ffmpeg -y -hide_banner -loglevel error -framerate 1 -i "$tmp\p_%02d.png" -vf "scale=240:300,tile=6x1:padding=4:color=0x15181D" -frames:v 1 "$tmp\sheet.png"
  ffmpeg -y -hide_banner -loglevel error -f lavfi -i "color=c=0x15181D:s=1920x600" -i "$tmp\sheet.png" -filter_complex "[1:v]scale=1920:600[fg];[0:v][fg]overlay=0:0" -frames:v 1 "$qc\${Prefix}_$id.png"
  Remove-Item -Recurse -Force $tmp
}
"sheets done: $($Ids.Count)"
