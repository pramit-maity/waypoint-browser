@echo off
setlocal
cd /d "%~dp0"
where cl.exe >nul 2>&1
if not errorlevel 1 goto build
set "FINDER=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%FINDER%" goto missing
for /f "usebackq tokens=*" %%i in (`"%FINDER%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do set "VSDIR=%%i"
if not defined VSDIR goto missing
call "%VSDIR%\Common7\Tools\VsDevCmd.bat" -arch=x64 -host_arch=x64
if errorlevel 1 goto failure
:build
cd /d "%~dp0"
echo Building Waypoint GPUI and running tests. The initial build can take a while.
powershell.exe -NoLogo -NoProfile -File "%~dp0Build.ps1" -AppOnly
if errorlevel 1 goto failure
start "" "%~dp0dist\waypoint.exe"
exit /b 0
:missing
echo The Visual Studio C++ build tools are required. See GPUI.md for setup.
:failure
echo Waypoint could not be built. Review the messages above.
pause
exit /b 1
