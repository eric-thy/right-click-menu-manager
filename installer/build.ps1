#requires -Version 7
param(
    [Parameter(Mandatory)][ValidateSet('x64','arm64')][string]$Arch,
    [string]$Bundle,
    [string]$Compiler = "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
    [string]$ChineseMessages = "$env:TEMP\ChineseSimplified.isl",
    [string]$Output = (Join-Path $PSScriptRoot '../dist')
)
$ErrorActionPreference = 'Stop'
$app = Join-Path $PSScriptRoot '../flutter_app'
if (!$Bundle) { $Bundle = "$app/build/windows/$Arch/runner/Release" }
$Bundle = (Resolve-Path -LiteralPath $Bundle).Path
$version = (Select-String -Path "$app/pubspec.yaml" -Pattern '^version: (\d+\.\d+\.\d+)\+').Matches.Groups[1].Value
if (!$version) { throw 'Missing version' }
if ($env:GITHUB_REF_TYPE -eq 'tag' -and $env:GITHUB_REF_NAME -ne "v$version") { throw 'Tag and app versions differ' }
foreach ($file in 'right_click_menu_manager.exe','cmm_helper.exe','cnativeapi.dll','flutter_windows.dll','data/icudtl.dat','data/app.so','data/flutter_assets/AssetManifest.bin') {
    if (!(Test-Path -LiteralPath "$Bundle/$file" -PathType Leaf)) { throw "Missing $file" }
}
$exe = "$Bundle/right_click_menu_manager.exe"
$bytes = [IO.File]::ReadAllBytes($exe)
$machine = [BitConverter]::ToUInt16($bytes, [BitConverter]::ToInt32($bytes,60)+4)
$expected = if ($Arch -eq 'arm64') { 0xAA64 } else { 0x8664 }
if ($machine -ne $expected) { throw 'Incorrect runner architecture' }
if (![Text.Encoding]::UTF8.GetString($bytes).Contains('requireAdministrator')) { throw 'Runner lacks UAC manifest' }
if ((Get-Item "$Bundle/cmm_helper.exe").VersionInfo.FileVersion -ne "$version.0") { throw 'Unexpected helper version' }
if (((Get-Item $exe).VersionInfo.ProductVersion -split '\+')[0] -ne $version) { throw 'Unexpected runner version' }
if (!(Test-Path -LiteralPath $Compiler)) { throw "Missing Inno Setup compiler at $Compiler" }
if (!(Test-Path -LiteralPath $ChineseMessages)) {
    $url = 'https://raw.githubusercontent.com/jrsoftware/issrc/6ef32198ef1f7b7b375cd4b6b90896c2a58eb4c2/Files/Languages/ChineseSimplified.isl'
    Invoke-WebRequest $url -OutFile $ChineseMessages -MaximumRetryCount 3
}
if ((Get-FileHash -LiteralPath $ChineseMessages).Hash -ne 'E0B0B350E2245F3C5E65586DFE43D574F6E7F06F2261149ABA284954B3FC9A8D') { throw 'Translation checksum mismatch' }
$Output = (New-Item -ItemType Directory -Force $Output).FullName
$architecture = if ($Arch -eq 'arm64') { 'arm64' } else { 'x64os' }
& $Compiler /Q "/O$Output" "/DVersion=$version" "/DArch=$Arch" "/DArchitecture=$architecture" "/DBundle=$Bundle" "/DChineseMessages=$ChineseMessages" "$PSScriptRoot\setup.iss"
if ($LASTEXITCODE) { throw 'Installer compilation failed' }
Get-FileHash -LiteralPath "$Output/RightClickMenuManager-$version-$Arch-Setup.exe" | Format-List
