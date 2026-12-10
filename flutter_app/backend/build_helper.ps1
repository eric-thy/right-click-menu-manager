param(
    [string]$Output = (Join-Path (Split-Path $PSScriptRoot -Parent) 'assets\backend\cmm_helper.exe')
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
$fw = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319'
if (-not (Test-Path -LiteralPath $csc)) {
    throw "The in-box C# compiler was not found at $csc"
}

$sources = @(
    (Join-Path $PSScriptRoot 'HelperMain.cs'),
    (Join-Path $PSScriptRoot 'HelperAssemblyInfo.cs'),
    (Join-Path $PSScriptRoot 'src\Models.cs'),
    (Join-Path $PSScriptRoot 'src\Native.cs'),
    (Join-Path $PSScriptRoot 'src\Scanner.cs'),
    (Join-Path $PSScriptRoot 'src\PackageScanner.cs'),
    (Join-Path $PSScriptRoot 'src\FileTypes.cs'),
    (Join-Path $PSScriptRoot 'src\Manager.cs'),
    (Join-Path $PSScriptRoot 'src\ComProbe.cs')
)

$references = @(
    (Join-Path $fw 'System.dll'),
    (Join-Path $fw 'System.Core.dll'),
    (Join-Path $fw 'System.XML.dll'),
    (Join-Path $fw 'System.Xml.Linq.dll'),
    (Join-Path $fw 'System.Drawing.dll'),
    (Join-Path $fw 'System.Xaml.dll'),
    (Join-Path $fw 'System.Web.Extensions.dll'),
    (Join-Path $fw 'WPF\WindowsBase.dll'),
    (Join-Path $fw 'WPF\PresentationCore.dll'),
    (Join-Path $fw 'WPF\PresentationFramework.dll')
)

$compilerArgs = @(
    '/nologo',
    '/target:winexe',
    '/platform:x64',
    '/codepage:65001',
    "/out:$Output"
) + ($references | ForEach-Object { "/r:$_" }) + $sources

& $csc @compilerArgs
if ($LASTEXITCODE -ne 0) {
    throw "csc failed with exit code $LASTEXITCODE"
}
Write-Host "Built $Output"
