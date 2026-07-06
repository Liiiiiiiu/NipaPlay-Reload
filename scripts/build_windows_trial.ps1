# NipaPlay Windows 试用版本地构建脚本
# 在 Windows 10/11 上，以管理员或普通 PowerShell 运行：
#   Set-ExecutionPolicy -Scope Process Bypass
#   .\scripts\build_windows_trial.ps1

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $Root

Write-Host "==> NipaPlay Windows 试用版构建" -ForegroundColor Cyan
Write-Host "项目目录: $Root"

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw "未找到 flutter，请先安装 Flutter 并加入 PATH"
}

flutter --version
flutter precache --windows

# 生成 build_info
if (Test-Path ".github/workflows/scripts/generate-build-info-json.py") {
    python .github/workflows/scripts/generate-build-info-json.py assets/build_info.json
}

# 中文字体
if (Test-Path "windows\setup_font.bat") {
    Push-Location windows
    cmd /c setup_font.bat
    Pop-Location
}

# Web 资源（失败不阻断桌面构建）
if (Test-Path "build_and_copy_web.sh") {
    bash ./build_and_copy_web.sh
}

flutter pub get --enforce-lockfile

# 下载 libmpv
$packagePath = "windows\libmpv-package.7z"
$extractDir = "windows\libmpv-package"
Remove-Item $packagePath -Force -ErrorAction SilentlyContinue
Remove-Item $extractDir -Recurse -Force -ErrorAction SilentlyContinue
New-Item -Path $extractDir -ItemType Directory -Force | Out-Null

$release = Invoke-RestMethod -Uri "https://api.github.com/repos/shinchiro/mpv-winbuild-cmake/releases/latest" -Headers @{ "User-Agent" = "NipaPlay-Trial" }
$asset = $release.assets | Where-Object { $_.name -match "mpv-dev-x86_64-v3.*\.7z" } | Select-Object -First 1
if (-not $asset) {
    $asset = $release.assets | Where-Object { $_.name -match "mpv-dev-x86_64.*\.7z" } | Select-Object -First 1
}
if (-not $asset) { throw "未找到 libmpv 下载包" }

Write-Host "下载 libmpv: $($asset.name)"
Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $packagePath -UseBasicParsing

$sevenZip = Join-Path ${env:ProgramFiles} "7-Zip\7z.exe"
if (-not (Test-Path $sevenZip)) {
    Write-Host "安装 7-Zip..."
    winget install --id 7zip.7zip -e --accept-source-agreements --accept-package-agreements
}
& $sevenZip x $packagePath "-o$extractDir" -y | Out-Null
$dll = Get-ChildItem -Path $extractDir -Recurse -Filter "libmpv-2.dll" | Select-Object -First 1
if (-not $dll) { throw "libmpv 包中未找到 libmpv-2.dll" }
Copy-Item -Path $dll.FullName -Destination "windows\libmpv-2.dll" -Force

$env:FVP_DEPS_LATEST = "0"
Write-Host "==> 开始 flutter build windows --release"
flutter build windows --release --no-pub

$version = (Select-String -Path pubspec.yaml -Pattern '^version:\s*(.+)$').Matches[0].Groups[1].Value.Trim()
$srcDir = "build\windows\x64\runner\Release"
$destDir = "build\windows\NipaPlay_${version}_Windows_x64"
$zipPath = "build\windows\NipaPlay_${version}_Windows_x64.zip"

Copy-Item -Path "windows\libmpv-2.dll" -Destination "$srcDir\libmpv-2.dll" -Force
New-Item -Path $destDir -ItemType Directory -Force | Out-Null
Copy-Item -Path "$srcDir\*" -Destination $destDir -Recurse -Force
Copy-Item -Path "windows\*.dll" -Destination $destDir -Force -ErrorAction SilentlyContinue
Compress-Archive -Path $destDir -DestinationPath $zipPath -Force

Write-Host ""
Write-Host "构建完成！" -ForegroundColor Green
Write-Host "绿色版目录: $destDir"
Write-Host "压缩包:     $zipPath"
Write-Host "直接运行:   $destDir\NipaPlay.exe"
