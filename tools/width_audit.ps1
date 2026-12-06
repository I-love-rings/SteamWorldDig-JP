# Compare rendered width of Japanese vs English strings using the patched font metrics
param([string]$Font = "D:\SteamWorld Dig日本語化\testgame\BundlePC\Fonts\mainmenu.fnt",
      [double]$Ratio = 1.15, [int]$MaxEnLen = 40)
. (Join-Path $PSScriptRoot 'Load-Bfnt.ps1')
$f = [SwdJp.Bfnt]::Load($Font)
$adv = @{}; foreach ($g in $f.Glyphs) { $adv[[int]$g.Code] = [int]$g.Advance }
function Get-Width([string]$s) { $w = 0; foreach ($ch in $s.ToCharArray()) { if ($adv.ContainsKey([int]$ch)) { $w += $adv[[int]$ch] } else { $w += $adv[32] } }; $w }
$en = @{}; foreach ($l in [IO.File]::ReadAllLines("C:\Program Files (x86)\Steam\steamapps\common\SteamWorld Dig\BundlePC\Language\en.csv")) { if ($l -match '^"([^"]+)"\t"(.*?)"') { $en[$Matches[1]] = $Matches[2] } }
$rows = foreach ($l in [IO.File]::ReadAllLines("D:\SteamWorld Dig日本語化\build\ja.csv")) {
  if ($l -match '^"([^"]+)"\t"(.*?)"') {
    $k = $Matches[1]; $j = $Matches[2]; $e = $en[$k]
    if ($e.Length -gt $MaxEnLen -or $e.Contains('\n')) { continue }
    $we = Get-Width $e; $wj = Get-Width $j
    if ($we -gt 0 -and $wj / $we -gt $Ratio) { [pscustomobject]@{ Key = $k; Ratio = [math]::Round($wj / $we, 2); En = $e; Ja = $j } }
  }
}
$rows | Sort-Object Ratio -Descending | Format-Table -AutoSize | Out-String -Width 220
