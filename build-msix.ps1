param(
    # Microsoft Partner Center で発行されたパッケージ ID 名
    [string]$IdentityName = "57742TomokazuKizawa.WoodStreamTimeMachine",
    # Microsoft Partner Center で発行された Publisher
    [string]$Publisher = "CN=963B8572-7B10-48CC-9F90-46F0022D6A68",
    # Microsoft Partner Center に表示される発行元名
    [string]$PublisherDisplayName = "Tomokazu Kizawa",
    # ビルド対象アーキテクチャ（グローバルルールに従い x64 と arm64 の両方）
    [string[]]$Architectures = @("x64", "arm64"),
    # ビルド構成
    [string]$Configuration = "Release"
)

$ErrorActionPreference = "Stop"

# csproj からバージョンを取得（4要素 a.b.c.d）
[xml]$csproj = Get-Content ".\WoodStreamTimeMachine.csproj" -Encoding UTF8
$version = ($csproj.Project.PropertyGroup.Version | Select-Object -First 1)
if ([string]::IsNullOrWhiteSpace($version)) {
    throw "WoodStreamTimeMachine.csproj から Version を取得できませんでした。"
}

# Windows SDK の makeappx.exe を検出（x64 優先）
$makeAppx = Get-ChildItem "C:\Program Files (x86)\Windows Kits\10\bin" -Recurse -Filter "makeappx.exe" -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -match "\\x64\\makeappx\.exe$" } |
    Sort-Object FullName -Descending |
    Select-Object -First 1 -ExpandProperty FullName

if ([string]::IsNullOrWhiteSpace($makeAppx)) {
    throw "makeappx.exe が見つかりません。Windows 10/11 SDK をインストールしてください。"
}

$outputDir = Join-Path (Get-Location) "MSIX"
New-Item -ItemType Directory -Force -Path $outputDir | Out-Null

$template = Get-Content ".\Package.appxmanifest.template" -Raw -Encoding UTF8

foreach ($arch in $Architectures) {
    if ($arch -notin @("x64", "arm64")) {
        throw "未対応のアーキテクチャです: $arch（x64 または arm64 を指定してください）"
    }

    Write-Host "=== [$arch] dotnet publish (v$version) ===" -ForegroundColor Cyan
    $publishDir = Join-Path (Get-Location) "publish\msix-$arch"
    if (Test-Path $publishDir) {
        Remove-Item $publishDir -Recurse -Force
    }

    dotnet publish ".\WoodStreamTimeMachine.csproj" `
        -c $Configuration `
        -r "win-$arch" `
        --self-contained true `
        -p:PublishSingleFile=false `
        -o $publishDir
    if ($LASTEXITCODE -ne 0) {
        throw "dotnet publish に失敗しました: $arch"
    }

    # MSIX 用ビジュアルアセットをステージング
    $msixAssetsDir = Join-Path $publishDir "Assets\msix"
    New-Item -ItemType Directory -Force -Path $msixAssetsDir | Out-Null
    Copy-Item ".\Assets\msix\*.png" -Destination $msixAssetsDir -Force

    # マニフェスト生成（UTF-8）
    $manifestContent = $template `
        -replace "__PACKAGE_IDENTITY_NAME__", $IdentityName `
        -replace "__PACKAGE_PUBLISHER__", $Publisher `
        -replace "__PACKAGE_VERSION__", $version `
        -replace "__PROCESSOR_ARCH__", $arch `
        -replace "__PUBLISHER_DISPLAY_NAME__", $PublisherDisplayName

    $manifestPath = Join-Path $publishDir "AppxManifest.xml"
    [System.IO.File]::WriteAllText($manifestPath, $manifestContent, [System.Text.UTF8Encoding]::new($false))

    # .msix パッケージ作成
    $msixFileName = "WoodStreamTimeMachine-$version-$arch.msix"
    $msixPath = Join-Path $outputDir $msixFileName
    if (Test-Path $msixPath) {
        Remove-Item $msixPath -Force
    }

    Write-Host "=== [$arch] makeappx pack -> $msixFileName ===" -ForegroundColor Cyan
    & $makeAppx pack /d $publishDir /p $msixPath /o
    if ($LASTEXITCODE -ne 0) {
        throw "makeappx pack に失敗しました: $arch"
    }

    Write-Host "作成完了: $msixPath" -ForegroundColor Green
}

Write-Host "`nすべての MSIX パッケージの作成が完了しました。" -ForegroundColor Green
Write-Host "注意: Microsoft Store 提出時は、Partner Center 発行の IdentityName / Publisher / PublisherDisplayName を指定して再作成してください。" -ForegroundColor Yellow
