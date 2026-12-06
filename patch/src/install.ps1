# SteamWorld Dig 日本語化パッチ インストーラー / アンインストーラー
# Windows PowerShell 5.1 / PowerShell 7 対応
param(
  [string]$GameDir = '',
  [switch]$Uninstall,
  [switch]$Elevated
)
$ErrorActionPreference = 'Stop'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$ScriptPath = $MyInvocation.MyCommand.Path
$PatchId = 'SWDig-JP'
$Slot = 'it'   # 日本語を入れる言語枠（国旗のある言語枠を使う。国旗の無い枠は言語画面で落ちる）
$FontNames = 'ingame','large','mainmenu','medium','mediumdark','smalldark','smallight','smalllight','speak','tinylight','upgrade'
$UiAtlas = 'Sprites\ui\ui_2[8888].png'
# Steam版 v1.10b のオリジナルファイルの SHA256（BundlePC からの相対パス）
$Expected = [ordered]@{
  'Fonts\ingame.fnt'='F45636BD95C3C0947CC163C93C5E64EEA23CE851E2AB31B88F1D7133C838B983'; 'Fonts\ingame.png'='AE6497F4512CDBC9F87C049BE3E9BC7B9A679F14D00419593A362B8F8B891E1C'
  'Fonts\large.fnt'='9928A49359FE1A55A3A963163F8202E184BE768CE62A6D9947B2FE9CF30B09C1'; 'Fonts\large.png'='6B372A81E78CD5D1E2E1E1EA5A21630D3B63FD73AF13068CBE924D2803D9C379'
  'Fonts\mainmenu.fnt'='AEF4FD955FAF2C022B4D1FED3FAEC772C3852E051C15129A0CF8EBEBBD5E4B82'; 'Fonts\mainmenu.png'='62B37807432A76B017762E1F3218F12246D4F330C30E5377EC393FB8A6B61CE0'
  'Fonts\medium.fnt'='F7327768E528B62A56F2286302313BFA98B82EDC2D42F10A068BBAA43F6B64AC'; 'Fonts\medium.png'='D012EA9ACBC9CC066C3FE69222907CD1442689ECDCB9543D8518BCD1E48A7EE4'
  'Fonts\mediumdark.fnt'='8C3C7949535C4A20C1EAB53AF85D7D45A107F27C28A42BAC2620FAF5790981CF'; 'Fonts\mediumdark.png'='C00CCC5D121A51FBFAD7260F9C0152D28008DC82140926B51F6185198FAB9E85'
  'Fonts\smalldark.fnt'='5AC6D76235894DED1F2B0C09258AAA5788CBD3C928B7FC82E91AF79F8F7D9B50'; 'Fonts\smalldark.png'='5BA916FAE687C0781081658829BAD168BC56B8CDBCC7FBBC9E3213A587A64E97'
  'Fonts\smallight.fnt'='4CFF75C4DB2FA7C3F0B89387BE34FA875AA83373590E58BC9FF4B189B78FC1D7'; 'Fonts\smallight.png'='FD6C736E1DE9A201B5C397764CDA2F76DF322F92E70606F027956B53124D7199'
  'Fonts\smalllight.fnt'='357136B40533CAACE57FD2F5276115FDB681DDECB49962412CD5894E233484E1'; 'Fonts\smalllight.png'='9238A43CDBBBEC562C89C85FE3B878436484B6498FF35B921971E879A3182054'
  'Fonts\speak.fnt'='3E577B9B91D7A2AD7931A1446647D5759F65A22FC6238DABC0E5F55B08AC3A09'; 'Fonts\speak.png'='284C4007A20BE619C1D97F0E6C5BC2F1DBE30EC4CCAF264F4660663DB62514FB'
  'Fonts\tinylight.fnt'='C8A64A87A4815E160931C860601E50551A269A8962ADD04CED543C2EF3F25858'; 'Fonts\tinylight.png'='88F790D7BE1F11E694C8617E66A2B5E3AEBBE22EFBED6950D7E81344C93ED2F3'
  'Fonts\upgrade.fnt'='C5214816A28593981F9B2CF36ACB443EEE4521476E2F2C29051CD028E754DEC6'; 'Fonts\upgrade.png'='7660286FB5F24DA1EFC8881844636D5772557F2D828FB2FFD505521DC9BEF921'
  'Language\it.csv'='5571381662075929EA36C7952370679E661F30FF0D40C466FA63C3C90A0EA6A1'
  'Sprites\ui\ui_2[8888].png'='FD672E217E30013A351E6CAB42C7A4FA7C13441C442C94818C024001893E9266'
}

function Write-Step($m) { Write-Host "==> $m" -ForegroundColor Cyan }

function Find-GameDir {
  $cands = New-Object System.Collections.Generic.List[string]
  foreach ($k in 'HKCU:\Software\Valve\Steam','HKLM:\SOFTWARE\WOW6432Node\Valve\Steam','HKLM:\SOFTWARE\Valve\Steam') {
    try { $p = (Get-ItemProperty $k -ErrorAction Stop); foreach ($v in 'SteamPath','InstallPath') { if ($p.$v) { $cands.Add(($p.$v -replace '/','\')) } } } catch {}
  }
  $cands.Add("${env:ProgramFiles(x86)}\Steam")
  $libs = New-Object System.Collections.Generic.List[string]
  foreach ($s in $cands | Select-Object -Unique) {
    $libs.Add($s)
    $vdf = Join-Path $s 'steamapps\libraryfolders.vdf'
    if (Test-Path -LiteralPath $vdf) { foreach ($m in [regex]::Matches([IO.File]::ReadAllText($vdf), '"path"\s+"([^"]+)"')) { $libs.Add(($m.Groups[1].Value -replace '\\\\','\')) } }
  }
  foreach ($l in $libs | Select-Object -Unique) {
    $d = Join-Path $l 'steamapps\common\SteamWorld Dig'
    if (Test-Path -LiteralPath (Join-Path $d 'SteamWorldDig.exe')) { return $d }
  }
  return $null
}

function Get-SettingsPath { Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'My Games\SteamWorld Dig\settings.xml' }

function Set-LanguageSetting([string]$value) {
  $s = Get-SettingsPath
  if (-not (Test-Path -LiteralPath $s)) {
    New-Item -ItemType Directory -Force (Split-Path $s) | Out-Null
    $xml = "<?xml version=`"1.0`"?>`r`n<Settings>`r`n`t<Setting Key=`"Language.Custom`" Value=`"$value`" />`r`n</Settings>`r`n"
    [IO.File]::WriteAllText($s, $xml, (New-Object Text.UTF8Encoding $false)); return
  }
  $c = [IO.File]::ReadAllText($s)
  if ($c -match 'Key="Language.Custom"') { $c = [regex]::Replace($c, 'Key="Language.Custom" Value="[^"]*"', "Key=`"Language.Custom`" Value=`"$value`"") }
  else { $c = $c.Replace('</Settings>', "`t<Setting Key=`"Language.Custom`" Value=`"$value`" />`r`n</Settings>") }
  [IO.File]::WriteAllText($s, $c, (New-Object Text.UTF8Encoding $false))
}

function Copy-Literal($from, $to) {
  New-Item -ItemType Directory -Force (Split-Path $to) | Out-Null
  [IO.File]::Copy($from, $to, $true)
}

try {
  if (-not $GameDir) { $GameDir = Find-GameDir }
  if (-not $GameDir -or -not (Test-Path -LiteralPath (Join-Path $GameDir 'SteamWorldDig.exe'))) {
    throw "SteamWorld Dig のインストール先が見つかりません。install.bat にゲームフォルダをドラッグ＆ドロップしてください。"
  }
  $Bundle = Join-Path $GameDir 'BundlePC'
  $Backup = Join-Path $GameDir "$PatchId-backup"
  Write-Host "ゲームフォルダ: $GameDir"

  # 書き込み権限が無ければ管理者として再実行
  $probe = Join-Path $Bundle "$PatchId-write-test.tmp"
  try { [IO.File]::WriteAllText($probe, 'x'); [IO.File]::Delete($probe) }
  catch {
    Write-Host 'ゲームフォルダに書き込めないため、管理者として再実行します。'
    if ($Elevated) { throw '管理者として実行しても、ゲームフォルダに書き込めませんでした。' }
    $argList = @('-NoProfile','-ExecutionPolicy','Bypass','-File',"`"$ScriptPath`"",'-GameDir',"`"$GameDir`"",'-Elevated')
    if ($Uninstall) { $argList += '-Uninstall' }
    Start-Process powershell.exe -Verb RunAs -ArgumentList $argList -Wait
    return
  }

  if ($Uninstall) {
    Write-Step 'アンインストール（元のファイルを復元）'
    if (Test-Path -LiteralPath $Backup) {
      foreach ($rel in $Expected.Keys) {
        $b = Join-Path $Backup $rel
        if (Test-Path -LiteralPath $b) { Copy-Literal $b (Join-Path $Bundle $rel) }
      }
      Remove-Item -LiteralPath $Backup -Recurse -Force
    } else { Write-Warning 'バックアップがありません。Steam の「ゲームファイルの整合性を確認」で元に戻せます。' }
    $sv = Join-Path $Bundle 'Language\sv.csv'   # 試作版の名残
    if (Test-Path -LiteralPath $sv) { Remove-Item -LiteralPath $sv -Force }
    Set-LanguageSetting ''
    Write-Host "`n元に戻しました。" -ForegroundColor Green
    return
  }

  Write-Step '元のファイルを確認'
  foreach ($rel in $Expected.Keys) {
    $b = Join-Path $Backup $rel
    $src = if (Test-Path -LiteralPath $b) { $b } else { Join-Path $Bundle $rel }
    $h = (Get-FileHash -LiteralPath $src -Algorithm SHA256).Hash
    if ($h -ne $Expected[$rel]) { throw "$rel が想定と違います（ゲームのバージョン違いか、別の改造が適用済み）。Steam の「ゲームファイルの整合性を確認」をしてから再実行してください。" }
  }

  Write-Step 'バックアップを作成'
  foreach ($rel in $Expected.Keys) {
    $b = Join-Path $Backup $rel
    if (-not (Test-Path -LiteralPath $b)) { Copy-Literal (Join-Path $Bundle $rel) $b }
  }

  Write-Step '日本語フォントを生成（少し時間がかかります）'
  . (Join-Path $Here 'tools\Load-Bfnt.ps1')
  $fontFile = Join-Path $Here 'font\BIZUDPGothic-Bold.ttf'
  $family = if (Test-Path -LiteralPath $fontFile) { "$fontFile|BIZ UDPGothic" } else { 'BIZ UDPGothic' }
  $tmp = Join-Path ([IO.Path]::GetTempPath()) "$PatchId-fonts"
  if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force }
  # 元ファイルはバックアップから読む（何度実行しても同じ結果になる）
  & (Join-Path $Here 'tools\build_fonts.ps1') -FontsDir (Join-Path $Backup 'Fonts') -OutDir $tmp -Charset (Join-Path $Here 'data\charset.txt') -FontFamily $family -Names $FontNames

  Write-Step '言語画面のイタリア国旗を日の丸に描き換え'
  $atlas = New-Object System.Drawing.Bitmap (Join-Path $Backup $UiAtlas)
  $plain = New-Object System.Drawing.Rectangle 586,716,140,109     # flag_italy
  $toggled = New-Object System.Drawing.Rectangle 732,572,140,109   # flag_italy_toggled
  # 4 つの状態（通常 / 選択中 / カーソル / カーソル＋選択中）すべてを描き換える
  foreach ($r in @($toggled, (New-Object System.Drawing.Rectangle 732,458,140,109), (New-Object System.Drawing.Rectangle 440,828,140,109))) {
    [SwdJp.Builder]::PaintJapanFlag($atlas, $r, $plain)
  }
  [SwdJp.Builder]::PaintJapanFlag($atlas, $plain, $plain)
  $atlasOut = Join-Path $tmp 'ui_2.png'
  $atlas.Save($atlasOut, [System.Drawing.Imaging.ImageFormat]::Png)
  $atlas.Dispose()

  Write-Step 'ファイルを適用'
  foreach ($n in $FontNames) { foreach ($e in 'fnt','png') { Copy-Literal (Join-Path $tmp "$n.$e") (Join-Path $Bundle "Fonts\$n.$e") } }
  Copy-Literal $atlasOut (Join-Path $Bundle $UiAtlas)
  Copy-Literal (Join-Path $Here 'data\ja.csv') (Join-Path $Bundle "Language\$Slot.csv")
  $sv = Join-Path $Bundle 'Language\sv.csv'   # 試作版の名残
  if (Test-Path -LiteralPath $sv) { Remove-Item -LiteralPath $sv -Force }
  Remove-Item -LiteralPath $tmp -Recurse -Force
  Set-LanguageSetting $Slot

  Write-Host "`n日本語化が完了しました。ゲームを起動してください。" -ForegroundColor Green
  Write-Host "（オプションの言語画面では、日の丸の国旗が日本語です）"
}
catch {
  Write-Host "`nエラー: $($_.Exception.Message)" -ForegroundColor Red
  exit 1
}
finally {
  # 管理者として開いた別ウィンドウは、結果を読めるように止めておく
  if ($Elevated) { Read-Host 'Enter キーで閉じます' | Out-Null }
}
