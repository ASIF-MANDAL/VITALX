$map = [ordered]@{
  "hero_athlete"        = "1603287681836-b174ce5074c2@1400"
  "hero_athlete_2"      = "1550345332-09e3ac987658@1200"
  "coach"               = "1571019614242-c5c5dee9f50b@1100"
  "img_deadlift_dark"   = "1517838277536-f5f99be501cd@1000"
  "img_deadlift_teal"   = "1517963879433-6ad2b056d712@1000"
  "img_deadlift_floor"  = "1521805103424-d8f8430e8933@1000"
  "img_deadlift_rack"   = "1584863231364-2edc166de576@1000"
  "img_curl"            = "1581009146145-b5ef050c2e1e@1000"
  "img_curl_woman"      = "1532384748853-8f54a8f476e2@1000"
  "img_pullup_back"     = "1526506118085-60ce8714f8c5@1000"
  "img_pullup_woman"    = "1541534741688-6078c6bfb5c5@1000"
  "img_ropes"           = "1599058917212-d750089bc07e@1000"
  "img_ropes_blur"      = "1534258936925-c58bed479fcb@1000"
  "img_yoga_sunset"     = "1544367567-0f2fcb009e0b@1000"
  "img_yoga_stretch"    = "1575052814086-f385e2e2ad1b@1000"
  "img_downward_dog"    = "1599901860904-17e6ed7083a0@1000"
  "img_meditation"      = "1506126613408-eca07ce68773@1000"
  "img_crunch"          = "1594381898411-846e7d193883@1000"
  "img_pushup_woman"    = "1594737625785-a6cbdabd333c@1000"
  "img_pushup_man"      = "1598971639058-fab3c3109a00@1000"
  "img_squat_barbell"   = "1574680096145-d05b474e2155@1000"
  "img_squat_rack"      = "1596357395217-80de13130e92@1000"
  "img_runners"         = "1552674605-db6ffd4facb5@1000"
  "img_sprinter"        = "1461896836934-ffe607ba8211@1000"
  "img_stairs"          = "1476480862126-209bfaa8edc8@1000"
  "img_boxing"          = "1584464491033-06628f3a6b7b@1000"
  "img_gloves"          = "1549719386-74dfcbf7dbed@1000"
  "img_overhead_press"  = "1534367610401-9f5ed68180aa@1000"
  "img_dumbbell_row"    = "1583454110551-21f2fa2afe61@1000"
  "img_dumbbells_floor" = "1584735935682-2f2b69dff9d2@1000"
  "img_chalk"           = "1517344884509-a0c97ec11bcc@1000"
  "img_situps"          = "1571019613454-1cb2f99b2d8b@1000"
  "img_plank_class"     = "1518611012118-696072aa579a@1000"
  "img_dumbbell_rack"   = "1534438327276-14e5300c3a48@1000"
}
$dir = Join-Path $PSScriptRoot "..\assets\images"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
foreach ($name in $map.Keys) {
  $parts = $map[$name].Split("@")
  $url = "https://images.unsplash.com/photo-" + $parts[0] + "?w=" + $parts[1] + "&q=80"
  $out = Join-Path $dir ($name + ".jpg")
  curl.exe -L -s -o $out $url
  $len = (Get-Item $out).Length
  Write-Output ($name + " " + $len)
}
