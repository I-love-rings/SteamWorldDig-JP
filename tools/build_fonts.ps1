# Build Japanese-augmented fonts from the user's original game fonts.
#   -FontsDir: folder with the original .fnt/.png (only read)
#   -OutDir  : where to write the new .fnt/.png files
#   -Charset : UTF-8 text file listing the characters to add
param([string]$FontsDir = "C:\Program Files (x86)\Steam\steamapps\common\SteamWorld Dig\BundlePC\Fonts",
      [string]$OutDir = "D:\SteamWorld Dig日本語化\build\Fonts",
      [string]$Charset = "D:\SteamWorld Dig日本語化\build\charset.txt",
      [string]$FontFamily = 'BIZ UDPGothic',
      [string[]]$Names = @('ingame','large','mainmenu','medium','mediumdark','smalldark','smallight','smalllight','speak','tinylight','upgrade'))
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Load-Bfnt.ps1')

$text = [IO.File]::ReadAllText($Charset)
# always include full-width punctuation used by the game UI
$text += '：（）、。！？「」『』～…＊／＋－％'
$codes = [uint32[]]($text.ToCharArray() | Where-Object { [int]$_ -gt 0x7E } | ForEach-Object { [int]$_ } | Sort-Object -Unique)
New-Item -ItemType Directory -Force $OutDir | Out-Null
foreach ($name in $Names) {
  $f = [SwdJp.Bfnt]::Load("$FontsDir\$name.fnt")
  # do not replace glyphs the original font already has (Latin, punctuation)
  $todo = [uint32[]]($codes | Where-Object { -not $f.Find($_) })
  $png = [System.Drawing.Bitmap]::new("$FontsDir\$($f.Texture)")
  $dark = $false
  $fill = [SwdJp.Builder]::GuessFill($png, $f, 'HEOMNAabdeo', [ref]$dark)
  $H = $f.Find(72)
  $baseline = $H.YOff + $H.H - 2
  $em = ($H.H - 2) * 1.05
  $st = [SwdJp.Style]::new()
  $st.Fill = $fill
  if (-not $dark) { $st.Shadow = [System.Drawing.Color]::FromArgb(255, 40, 20, 10); $st.ShadowDX = 1; $st.ShadowDY = 2; $st.OutlineWidth = 1 }
  $st.Bold = $true
  $r = [SwdJp.Builder]::Render($FontFamily, [single]$em, $st, $todo)
  $outPng = Join-Path $OutDir $f.Texture
  [SwdJp.Builder]::Merge($f, $png, $r, [single]$baseline, 0, $outPng)
  $png.Dispose()
  foreach ($x in $r) { if ($x.Bmp) { $x.Bmp.Dispose() } }
  $f.Save((Join-Path $OutDir "$name.fnt"))
  $img = [System.Drawing.Image]::FromFile($outPng); "$name : +$($todo.Count) glyphs -> $($img.Width)x$($img.Height)"; $img.Dispose()
}

