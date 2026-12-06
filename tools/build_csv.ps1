# Merge translation/ja_*.tsv, validate against en.csv, and write the game CSV (sv slot)
param([string]$Src = "C:\Program Files (x86)\Steam\steamapps\common\SteamWorld Dig",
      [string]$Out = "D:\SteamWorld Dig日本語化\build\ja.csv")
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$ja = [ordered]@{}
foreach ($f in Get-ChildItem "$root\translation" -Filter 'ja_*.tsv' | Sort-Object Name) {
  $n = 0
  foreach ($l in [IO.File]::ReadAllLines($f.FullName)) {
    $n++
    if (-not $l.Trim()) { continue }
    $p = $l.Split("`t")
    if ($p.Count -ne 2) { throw "$($f.Name):$n bad column count" }
    if ($ja.Contains($p[0])) { Write-Warning "duplicate key $($p[0]) in $($f.Name)" }
    $ja[$p[0]] = $p[1]
  }
}
$en = [ordered]@{}
$lines = [IO.File]::ReadAllLines("$Src\BundlePC\Language\en.csv")
foreach ($l in $lines) { if ($l -match '^"([^"]+)"\t"(.*?)"') { $en[$Matches[1]] = $Matches[2] } }

$errors = 0
foreach ($k in $en.Keys) {
  if (-not $ja.Contains($k)) { Write-Warning "missing: $k"; $errors++; continue }
  $a = ([regex]::Matches($en[$k], '%\d+%|%%|\\n') | ForEach-Object Value | Sort-Object) -join ','
  $b = ([regex]::Matches($ja[$k], '%\d+%|%%|\\n') | ForEach-Object Value | Sort-Object) -join ','
  if ($a -ne $b) { Write-Warning "format mismatch $k : en[$a] ja[$b]"; $errors++ }
  if ($ja[$k].Contains('"')) { Write-Warning "quote in $k"; $errors++ }
}
foreach ($k in $ja.Keys) { if (-not $en.Contains($k)) { Write-Warning "unknown key: $k"; $errors++ } }
"en=$($en.Count) ja=$($ja.Count) errors=$errors"
if ($errors) { exit 1 }

# ASCII space after JP punctuation would become a line-break point; use a full-width space instead
foreach ($k in @($ja.Keys)) { $ja[$k] = [regex]::Replace($ja[$k], '(?<=[！？])  ?(?=[^\x00-\x7F])', [string][char]0x3000) }
$csvLines = foreach ($l in $lines) {
  if ($l -match '^"([^"]+)"\t"(.*?)"') { "`"$($Matches[1])`"`t`"$($ja[$Matches[1]])`"`t`"`"" } else { $l }
}
New-Item -ItemType Directory -Force (Split-Path $Out) | Out-Null
[IO.File]::WriteAllLines($Out, $csvLines, (New-Object Text.UTF8Encoding $false))
$chars = (($ja.Values -join '').ToCharArray() | Where-Object { [int]$_ -gt 0x7E } | Sort-Object -Unique { [int]$_ })
[IO.File]::WriteAllText((Join-Path (Split-Path $Out) 'charset.txt'), (-join $chars), (New-Object Text.UTF8Encoding $false))
"wrote $Out ; unique non-ASCII chars: $($chars.Count)"


