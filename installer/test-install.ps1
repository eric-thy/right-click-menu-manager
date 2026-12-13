# Exercise only the disposable Windows runners. Never install over a user's copy.
param([Parameter(Mandatory)][ValidateSet('x64','arm64')][string]$Arch)
$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true' -or $env:RUNNER_ENVIRONMENT -ne 'github-hosted') {
    throw 'Use a GitHub-hosted Windows runner'
}
$setup = @(Get-ChildItem "$PSScriptRoot/../dist/*-$Arch-Setup.exe")
if ($setup.Count -ne 1) { throw 'Expected exactly one installer' }
$dir = Join-Path $env:RUNNER_TEMP ("CMM Test " + [guid]::NewGuid())
$log = Join-Path $env:RUNNER_TEMP 'setup-test.log'
$flags = "/VERYSILENT /SUPPRESSMSGBOXES /SP- /NORESTART /NOICONS /DIR=""$dir"" /LOG=""$log"""
foreach ($lang in 'zh','en') {
    $install = Start-Process $setup[0].FullName -ArgumentList "$flags /LANG=$lang" -PassThru -Wait -WindowStyle Hidden
    if ($install.ExitCode) {
        Get-Content $log -Tail 30
        throw "Setup failed with exit code $($install.ExitCode)"
    }
    $bundle = "$PSScriptRoot/../flutter_app/build/windows/$Arch/runner/Release"
    foreach ($file in 'right_click_menu_manager.exe','cmm_helper.exe','data/app.so','data/icudtl.dat','flutter_windows.dll','cnativeapi.dll','data/flutter_assets/assets/app.png') {
        if ((Get-FileHash -LiteralPath "$dir/$file").Hash -ne (Get-FileHash -LiteralPath "$bundle/$file").Hash) {
            throw "Installed file differs: $file"
        }
    }
}
$uninstall = Start-Process -FilePath "$dir/unins000.exe" -ArgumentList '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -WindowStyle Hidden -Wait -PassThru
if ($uninstall.ExitCode -or (Test-Path -LiteralPath "$dir/right_click_menu_manager.exe")) { throw 'Uninstall failed' }
