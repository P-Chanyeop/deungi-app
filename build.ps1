<#
  등기클라우드 데스크톱 앱 빌드 스크립트 (Pake / Tauri)
  사용법 : ./build.ps1
  결과물 : dist/등기클라우드.msi

  사전 요구: Node.js 18+, Rust(stable MSVC), VS C++ Build Tools, `npm i -g pake-cli`
#>
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot

$AppName    = '등기클라우드'
$Url        = 'https://deungi.cloud'
$Identifier = 'cloud.deungi.desktop'
$Icon       = Join-Path $root 'assets\logo.png'

Write-Host "== 등기클라우드 빌드 시작 ==" -ForegroundColor Cyan

# 1) pake-cli 위치 확인 (cmd 셸을 거치지 않고 node 로 직접 호출 — 한글 인자 보존)
$pakeCli = Join-Path $env:APPDATA 'npm\node_modules\pake-cli\dist\cli.js'
if (-not (Test-Path $pakeCli)) {
    throw "pake-cli 를 찾을 수 없습니다. 먼저 'npm i -g pake-cli' 를 실행하세요.`n  (탐색 경로: $pakeCli)"
}

# 2) 한글 이름 허용 패치 (idempotent) — isValidName 정규식에 Hangul 음절(가-힣) 추가
$enc = New-Object System.Text.UTF8Encoding $false
$cli = [System.IO.File]::ReadAllText($pakeCli, $enc)
if ($cli -notmatch '가-힣') {
    Write-Host "- pake-cli 정규식에 한글 음절 범위 패치 적용" -ForegroundColor Yellow
    $cli = $cli -replace '一-鿿', '一-鿿가-힣'
    [System.IO.File]::WriteAllText($pakeCli, $cli, $enc)
} else {
    Write-Host "- 한글 패치 이미 적용됨" -ForegroundColor DarkGray
}

# 3) 빌드 (Rust + WiX). cargo 네트워크 안정화 옵션 + ko-KR 설치언어(한글 ProductName 인코딩)
$env:Path = "$env:USERPROFILE\.cargo\bin;$env:Path"
$env:CARGO_NET_RETRY                     = '10'
$env:CARGO_HTTP_MULTIPLEXING             = 'false'
$env:CARGO_REGISTRIES_CRATES_IO_PROTOCOL = 'sparse'

Push-Location $root
try {
    node $pakeCli $Url `
        --name $AppName --title $AppName `
        --identifier $Identifier `
        --icon $Icon `
        --width 1280 --height 800 `
        --installer-language ko-KR
    if ($LASTEXITCODE -ne 0) { throw "pake 빌드 실패 (exit $LASTEXITCODE)" }
} finally {
    Pop-Location
}

# 4) 산출물 정리 → dist/
$out = Join-Path $root "$AppName.msi"
if (-not (Test-Path $out)) { throw "빌드 산출물(.msi)을 찾을 수 없습니다: $out" }
$distDir = Join-Path $root 'dist'
New-Item -ItemType Directory -Force -Path $distDir | Out-Null
$final = Join-Path $distDir "$AppName.msi"
Move-Item $out $final -Force

$mb = [math]::Round((Get-Item $final).Length / 1MB, 2)
Write-Host "`n[OK] 빌드 완료: dist\$AppName.msi ($mb MB)" -ForegroundColor Green
