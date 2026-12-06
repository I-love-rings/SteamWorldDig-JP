# Assemble the distributable patch folder (no original game files are included)
param([string]$Version = '0.1.0')
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$dist = Join-Path $root "patch\dist\SWDig-JP-$Version"
$global:LASTEXITCODE = 0
& (Join-Path $PSScriptRoot 'build_csv.ps1') | Out-Host
if ($LASTEXITCODE) { throw 'translation check failed' }
if (Test-Path $dist) { Remove-Item $dist -Recurse -Force }
New-Item -ItemType Directory -Force "$dist\tools","$dist\data","$dist\font" | Out-Null

$bom = New-Object Text.UTF8Encoding $true
function Copy-WithBom($src, $dst) { [IO.File]::WriteAllText($dst, [IO.File]::ReadAllText($src), $bom) }
Copy-WithBom "$root\patch\src\install.ps1" "$dist\install.ps1"
Copy-Item "$root\patch\src\install.bat","$root\patch\src\uninstall.bat" $dist
Copy-WithBom "$PSScriptRoot\build_fonts.ps1" "$dist\tools\build_fonts.ps1"
Copy-WithBom "$PSScriptRoot\Load-Bfnt.ps1" "$dist\tools\Load-Bfnt.ps1"
Copy-Item "$PSScriptRoot\Bfnt.cs" "$dist\tools\"
Copy-Item "$root\build\ja.csv","$root\build\charset.txt" "$dist\data\"
if (Test-Path "$root\patch\font") { Copy-Item "$root\patch\font\*" "$dist\font\" }
Copy-WithBom "$root\patch\src\README.txt" "$dist\README.txt"

# safety: make sure no original game asset slipped in
$bad = Get-ChildItem $dist -Recurse -Include *.png,*.fnt,*.dat,*.exe,*.ogg,*.wav
if ($bad) { throw "game-like files in dist: $($bad.FullName -join ', ')" }
Compress-Archive -Path "$dist\*" -DestinationPath "$dist.zip" -Force
"built $dist.zip"

