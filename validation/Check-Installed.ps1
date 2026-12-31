# Non-destructive test. Run in 64-bit PowerShell after installing Waypoint.
$ErrorActionPreference = 'Stop'
$base = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\WaypointBrowser'
$dir = (Get-ItemProperty -LiteralPath $base).InstallLocation
if (![Environment]::Is64BitProcess -or !$dir) { throw "Open 64-bit PowerShell in the account that installed Waypoint" }
foreach ($name in @("waypoint.exe","waypoint-image.exe","waypoint-runtime.exe","Uninstall.exe","waypoint-web.exe","WebView2Loader.dll","COMPATIBILITY-NOTICES.txt","Welcome.txt","THIRD-PARTY.txt","Waypoint-LICENSE.txt","GPUI-NOTICES.txt","GPUI-LICENSE.txt","RUSTIUM-LICENSE.txt")) {
    if (!(Test-Path -LiteralPath (Join-Path $dir $name) -PathType Leaf)) { throw "Missing $name" }
}
$handler = (Get-Item -LiteralPath 'HKCU:\Software\Classes\WaypointBrowser.URL\shell\open\command').GetValue('')
if ($handler -ne ('"' + (Join-Path $dir 'waypoint.exe') + '" --url "%1"')) { throw 'URL handler mismatch' }
$start = Join-Path ([Environment]::GetFolderPath('Programs')) 'Waypoint Browser.lnk'
if (!(Test-Path -LiteralPath $start)) { throw 'Start menu shortcut missing' }
$test = Start-Process -FilePath (Join-Path $dir "waypoint.exe") -ArgumentList "--self-test" -Wait -PassThru
if ($test.ExitCode -ne 0) { throw "Waypoint self-test returned $($test.ExitCode)" }
Write-Output "PASS installed files, Start shortcut, HTTP handler and browser self-test"
