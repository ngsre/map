# OBS フォートナイト録画セットアップスクリプト
# 管理者権限不要。PowerShellで実行してください。

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  OBS フォートナイト録画セットアップ" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# OBS設定フォルダのパス
$obsConfigPath = "$env:APPDATA\obs-studio\basic"
$scenesPath = "$obsConfigPath\scenes"
$profilesPath = "$obsConfigPath\profiles\フォートナイト録画"

# スクリプトのある場所
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# OBSがインストールされているか確認
$obsExe = @(
    "$env:ProgramFiles\obs-studio\bin\64bit\obs64.exe",
    "$env:ProgramFiles(x86)\obs-studio\bin\32bit\obs32.exe"
) | Where-Object { Test-Path $_ } | Select-Object -First 1

if ($obsExe) {
    Write-Host "[OK] OBS Studioが見つかりました: $obsExe" -ForegroundColor Green
} else {
    Write-Host "[注意] OBS Studioが見つかりませんでした。" -ForegroundColor Yellow
    Write-Host "       OBSをインストールしてから再実行してください。" -ForegroundColor Yellow
    Write-Host "       https://obsproject.com/ja" -ForegroundColor Yellow
    Write-Host ""
}

# OBSが起動中でないか確認
$obsRunning = Get-Process -Name "obs64", "obs32" -ErrorAction SilentlyContinue
if ($obsRunning) {
    Write-Host "[警告] OBS Studioが起動中です。OBSを終了してから続けてください。" -ForegroundColor Red
    Read-Host "OBSを終了したらEnterキーを押してください"
}

# フォルダを作成
Write-Host ""
Write-Host "フォルダを確認中..." -ForegroundColor Yellow

New-Item -ItemType Directory -Force -Path $scenesPath | Out-Null
New-Item -ItemType Directory -Force -Path $profilesPath | Out-Null

Write-Host "[OK] OBS設定フォルダの準備完了" -ForegroundColor Green

# シーンコレクションをコピー
$sceneSource = Join-Path $scriptDir "fortnite-scene.json"
$sceneDest = Join-Path $scenesPath "フォートナイト録画.json"

if (Test-Path $sceneSource) {
    Copy-Item -Path $sceneSource -Destination $sceneDest -Force
    Write-Host "[OK] シーンコレクションをコピーしました" -ForegroundColor Green
} else {
    Write-Host "[エラー] fortnite-scene.json が見つかりません。" -ForegroundColor Red
    Write-Host "         スクリプトと同じフォルダに置いてください。" -ForegroundColor Red
    exit 1
}

# プロフィールをコピー
$profileSource = Join-Path $scriptDir "obs-profile\basic.ini"
$profileDest = Join-Path $profilesPath "basic.ini"

if (Test-Path $profileSource) {
    Copy-Item -Path $profileSource -Destination $profileDest -Force
    Write-Host "[OK] プロフィール設定をコピーしました" -ForegroundColor Green
} else {
    Write-Host "[警告] obs-profile\basic.ini が見つかりません。プロフィールはスキップします。" -ForegroundColor Yellow
}

# 録画保存フォルダを作成
$videoPath = "$env:USERPROFILE\Videos\フォートナイト録画"
New-Item -ItemType Directory -Force -Path $videoPath | Out-Null
Write-Host "[OK] 録画保存フォルダ: $videoPath" -ForegroundColor Green

Write-Host ""
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  セットアップ完了！" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "次のステップ:" -ForegroundColor White
Write-Host "  1. OBS Studioを起動してください" -ForegroundColor White
Write-Host "  2. 上メニュー「シーンコレクション」→「フォートナイト録画」を選択" -ForegroundColor White
Write-Host "  3. 上メニュー「プロフィール」→「フォートナイト録画」を選択" -ForegroundColor White
Write-Host "  4. フォートナイトを起動してください" -ForegroundColor White
Write-Host "  5. OBSで「録画開始」ボタンを押してください" -ForegroundColor White
Write-Host ""
Write-Host "  ★ 録画ファイルの保存場所: $videoPath" -ForegroundColor Yellow
Write-Host ""
Write-Host "  画面が真っ黒な場合 → README.md のトラブルシューティングを参照" -ForegroundColor Gray
Write-Host ""

Read-Host "Enterキーを押して終了"
