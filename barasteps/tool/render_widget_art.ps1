<#
  Renders the widget art from the canvas SVGs (Windows; needs Microsoft Edge or Chrome).

    pwsh tool/render_widget_art.ps1            # from the repo root

  Writes:
    app/ios/BaraWidgets/Assets.xcassets/
      bara_<pose>.imageset        @2x/@3x PNG, 116 pt (the largest widget size)
      scene_small.imageset        hot spring strip, 170 x 54 pt, left edge faded
      scene_wide.imageset         meadow panel, 156 x 170 pt, left edge faded
      bara_glyph[_sleepy].imageset, paw.imageset   one-colour SVG templates (design/art)
    app/android/app/src/main/res/
      drawable-nodpi/bara_<pose>.png         312 px (104 dp at xxhdpi)
      drawable-nodpi/scene_small.png         168 x 54 dp at 3x
      drawable-nodpi/scene_wide.png          140 x 170 dp at 3x
      drawable-night-nodpi/scene_*.png       the same at 62% brightness, 85% saturation

  Poses (W5 Assets): waking, walking, goal, sleeping, resting, encouraging; caramel tone, no outfit.
  These are interim renders of the vector Bara. Final art: replace the PNGs with the
  illustrator's WebP renders at the same names and sizes (budget 1.2 MB for the extension).
#>
param(
  [string]$Browser = ''
)
$ErrorActionPreference = 'Stop'
$root = (Get-Location).Path
if (-not (Test-Path (Join-Path $root 'design/tokens.json'))) { throw 'Run from the repo root.' }
if (-not $Browser) {
  foreach ($c in @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
                   "$env:ProgramFiles\Google\Chrome\Application\chrome.exe")) {
    if (Test-Path $c) { $Browser = $c; break }
  }
}
if (-not $Browser) { throw 'Edge or Chrome not found; pass -Browser.' }

$work = Join-Path $env:TEMP ('bara-art-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force $work | Out-Null
$xc = Join-Path $root 'app/ios/BaraWidgets/Assets.xcassets'
$res = Join-Path $root 'app/android/app/src/main/res'

function WriteText([string]$path, [string]$text) { [IO.File]::WriteAllText($path, $text + "`n") }

function Render([string]$name, [string]$body, [int]$w, [int]$h, [double]$scale, [string]$out) {
  $html = Join-Path $work "$name.html"
  WriteText $html "<!doctype html><html><head><style>html,body{margin:0;background:transparent;overflow:hidden}</style></head><body>$body</body></html>"
  $png = Join-Path $work "$name.png"
  if (Test-Path $png) { Remove-Item $png }
  $url = 'file:///' + ($html -replace '\\', '/')
  $p = Start-Process -FilePath $Browser -PassThru -WindowStyle Hidden -ArgumentList @(
    '--headless', '--disable-gpu', '--hide-scrollbars', "--force-device-scale-factor=$scale",
    '--default-background-color=00000000', "--window-size=$w,$h", "--screenshot=$png", $url)
  $p.WaitForExit(30000) | Out-Null
  for ($i = 0; $i -lt 50 -and -not (Test-Path $png); $i++) { Start-Sleep -Milliseconds 200 }
  if (-not (Test-Path $png)) { throw "render failed: $name" }
  New-Item -ItemType Directory -Force (Split-Path $out) | Out-Null
  Copy-Item $png $out -Force
}

function ImageSet([string]$name, [hashtable]$files, [string]$extra = '') {
  $dir = Join-Path $xc "$name.imageset"
  New-Item -ItemType Directory -Force $dir | Out-Null
  $images = @()
  foreach ($k in ($files.Keys | Sort-Object)) {
    $images += "    { `"idiom`" : `"universal`", `"filename`" : `"$($files[$k])`", `"scale`" : `"$k`" }"
  }
  $props = if ($extra) { ",`n  `"properties`" : {`n$extra`n  }" } else { '' }
  WriteText (Join-Path $dir 'Contents.json') "{`n  `"images`" : [`n$($images -join ",`n")`n  ],`n  `"info`" : { `"author`" : `"xcode`", `"version`" : 1 }$props`n}"
}

# Bara poses (pose -> canvas pose file)
$poses = [ordered]@{ waking = 'waking'; walking = 'walking'; goal = 'goal'; sleeping = 'sleeping'; resting = 'resting'; encouraging = 'encouraging' }
foreach ($pose in $poses.Keys) {
  $svg = Join-Path $root "app/assets/bara/bara_$($poses[$pose])_caramel_none.svg"
  Copy-Item $svg (Join-Path $work "$pose.svg") -Force
  $img = "<img src=`"$pose.svg`" style=`"display:block;width:116px;height:116px`">"
  foreach ($s in 2, 3) {
    Render "bara_$pose`_$s" $img 116 116 $s (Join-Path $xc "bara_$pose.imageset/bara_$pose@${s}x.png")
  }
  ImageSet "bara_$pose" @{ '2x' = "bara_$pose@2x.png"; '3x' = "bara_$pose@3x.png" }
  $imgA = "<img src=`"$pose.svg`" style=`"display:block;width:104px;height:104px`">"
  Render "bara_$pose`_a" $imgA 104 104 3 (Join-Path $res "drawable-nodpi/bara_$pose.png")
}

# Scenes, left edge faded as in Widget.dc.html
Copy-Item (Join-Path $root 'app/assets/scenes/hotspring.svg') (Join-Path $work 'hotspring.svg') -Force
Copy-Item (Join-Path $root 'app/assets/scenes/meadow.svg') (Join-Path $work 'meadow.svg') -Force
function Scene([string]$svg, [int]$w, [int]$h, [int]$fade, [string]$filter) {
  "<div style=`"width:${w}px;height:${h}px;-webkit-mask-image:linear-gradient(90deg,transparent 0,#000 $fade%);filter:$filter`"><img src=`"$svg`" style=`"display:block;width:${w}px;height:${h}px`"></div>"
}
foreach ($s in 2, 3) {
  Render "scene_small_$s" (Scene 'hotspring.svg' 170 54 55 'none') 170 54 $s (Join-Path $xc "scene_small.imageset/scene_small@${s}x.png")
  Render "scene_wide_$s" (Scene 'meadow.svg' 156 170 46 'none') 156 170 $s (Join-Path $xc "scene_wide.imageset/scene_wide@${s}x.png")
}
ImageSet 'scene_small' @{ '2x' = 'scene_small@2x.png'; '3x' = 'scene_small@3x.png' }
ImageSet 'scene_wide' @{ '2x' = 'scene_wide@2x.png'; '3x' = 'scene_wide@3x.png' }
$dark = 'brightness(.62) saturate(.85)'
Render 'a_scene_small' (Scene 'hotspring.svg' 168 54 55 'none') 168 54 3 (Join-Path $res 'drawable-nodpi/scene_small.png')
Render 'a_scene_wide' (Scene 'meadow.svg' 140 170 46 'none') 140 170 3 (Join-Path $res 'drawable-nodpi/scene_wide.png')
Render 'a_scene_small_n' (Scene 'hotspring.svg' 168 54 55 $dark) 168 54 3 (Join-Path $res 'drawable-night-nodpi/scene_small.png')
Render 'a_scene_wide_n' (Scene 'meadow.svg' 140 170 46 $dark) 140 170 3 (Join-Path $res 'drawable-night-nodpi/scene_wide.png')

# One-colour templates (vector, template rendering)
$template = "    `"template-rendering-intent`" : `"template`",`n    `"preserves-vector-representation`" : true"
foreach ($n in 'bara_glyph', 'bara_glyph_sleepy', 'paw') {
  $dir = Join-Path $xc "$n.imageset"
  New-Item -ItemType Directory -Force $dir | Out-Null
  Copy-Item (Join-Path $root "design/art/$n.svg") (Join-Path $dir "$n.svg") -Force
  WriteText (Join-Path $dir 'Contents.json') "{`n  `"images`" : [`n    { `"idiom`" : `"universal`", `"filename`" : `"$n.svg`" }`n  ],`n  `"info`" : { `"author`" : `"xcode`", `"version`" : 1 },`n  `"properties`" : {`n$template`n  }`n}"
}

Remove-Item -Recurse -Force $work
$total = (Get-ChildItem -Recurse $xc -File | Measure-Object Length -Sum).Sum
Write-Host ("Asset catalog: {0:N0} KB (budget 1,200 KB)" -f ($total / 1KB))
