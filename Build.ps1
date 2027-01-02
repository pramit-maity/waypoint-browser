# Rebuild Waypoint and its installer from a Windows x64 Developer PowerShell.
[CmdletBinding()]
param([string]$MakeNSIS = "", [switch]$SkipTests, [switch]$AppOnly)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
function Invoke-CheckedTool {
    param([string]$Program, [string[]]$Parameters)
    & $Program @Parameters
    if ($LASTEXITCODE -ne 0) { throw "$Program returned $LASTEXITCODE" }
}
$root = $PSScriptRoot
$oldTarget = $env:CARGO_TARGET_DIR
$oldOpt = $env:CARGO_PROFILE_RELEASE_OPT_LEVEL
$oldUnits = $env:CARGO_PROFILE_RELEASE_CODEGEN_UNITS
Push-Location $root
try {
    $env:CARGO_PROFILE_RELEASE_OPT_LEVEL = "1"
    $env:CARGO_PROFILE_RELEASE_CODEGEN_UNITS = "128"
    foreach ($component in @("browser-runtime","browser-shell")) {
        $env:CARGO_TARGET_DIR = Join-Path $root "build\$component"
        $manifest = Join-Path $root "components\$component\Cargo.toml"
        Invoke-CheckedTool 'cargo' @('build','--locked','--release','-j','4','--manifest-path',$manifest)
    }
    $release = Join-Path $root "build\browser-shell\release"
    $runtime = Join-Path $root "build\browser-runtime\release\waypoint-runtime.exe"
    Copy-Item -LiteralPath $runtime -Destination $release -Force
    if (!$SkipTests) {
        Invoke-CheckedTool 'cargo' @('test','--release','--locked','-j','4','--manifest-path',$manifest)
        $test = Start-Process -FilePath (Join-Path $release "waypoint.exe") -ArgumentList "--self-test" -Wait -PassThru
        if ($test.ExitCode -ne 0) { throw "Desktop integration test failed" }
    }
    $dist = New-Item -ItemType Directory -Force -Path (Join-Path $root "dist")
    foreach ($file in @("waypoint.exe","waypoint-image.exe","waypoint-media.exe","waypoint-runtime.exe")) {
        Copy-Item -LiteralPath (Join-Path $release $file) -Destination $dist.FullName -Force
    }
    foreach ($file in @("THIRD-PARTY.txt","Welcome.txt","GPUI-NOTICES.txt","COMPATIBILITY-NOTICES.txt")) {
        Copy-Item -LiteralPath (Join-Path "$root\installer" $file) -Destination $dist.FullName -Force
    }
    Copy-Item -LiteralPath (Join-Path $root "LICENSE") -Destination (Join-Path $dist.FullName "Waypoint-LICENSE.txt") -Force
    foreach ($file in @("RUSTIUM-LICENSE.txt","GPUI-LICENSE.txt")) {
        Copy-Item -LiteralPath (Join-Path "$root\components\browser-shell\src" $file) -Destination $dist.FullName -Force
    }
    if (!$AppOnly) {
        if (!$MakeNSIS) {
            $cmd = Get-Command makensis.exe -ErrorAction SilentlyContinue
            if ($cmd) { $MakeNSIS = $cmd.Source }
            else { $MakeNSIS = Join-Path ${env:ProgramFiles(x86)} "NSIS\makensis.exe" }
        }
        Invoke-CheckedTool $MakeNSIS @('/WX','/INPUTCHARSET','UTF8','installer\setup.nsi')
        Get-FileHash -Algorithm SHA256 -LiteralPath "$root\Waypoint-Setup-x64.exe"
    }
}
finally {
    Pop-Location
    $env:CARGO_TARGET_DIR = $oldTarget
    $env:CARGO_PROFILE_RELEASE_OPT_LEVEL = $oldOpt
    $env:CARGO_PROFILE_RELEASE_CODEGEN_UNITS = $oldUnits
}
