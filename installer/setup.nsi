Unicode true
!include "MUI2.nsh"
!include "x64.nsh"
!include "FileFunc.nsh"
!include "LogicLib.nsh"
!ifndef PAYLOAD
!define PAYLOAD "..\dist"
!endif
!ifndef OUTPUT
!define OUTPUT "..\Waypoint-Setup-x64.exe"
!endif
!define APP "Waypoint Browser"
!define VERSION "0.8.0"
!define KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\WaypointBrowser"
!define CLIENT "Software\Clients\StartMenuInternet\WaypointBrowser"
!define PROGID "Software\Classes\WaypointBrowser.URL"
Name "${APP}"
OutFile "${OUTPUT}"
InstallDir "$LOCALAPPDATA\Programs\Waypoint"
RequestExecutionLevel user
ManifestDPIAware true
BrandingText "Waypoint Rustium   /   Development preview     •     Windows x64"
SetCompressor /SOLID lzma
SetCompressorDictSize 12
CRCCheck force
VIProductVersion "0.8.0.0"
VIAddVersionKey "FileDescription" "Waypoint Browser Setup"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "ProductName" "${APP}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" "Waypoint contributors. Third-party notices included."
!define MUI_ICON "waypoint.ico"
!define MUI_UNICON "waypoint.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP "welcome.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "welcome.bmp"
!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "Welcome to Waypoint Browser"
!define MUI_WELCOMEPAGE_TEXT "Install the Waypoint 0.8.0 GPUI preview for your Windows account.$\r$\n$\r$\nThis experimental build is for public test pages. Keep passwords, payments and personal information in your regular browser.$\r$\n$\r$\nSetup will leave your default browser unchanged. Close any running Waypoint windows before continuing."
!define MUI_FINISHPAGE_RUN "$INSTDIR\waypoint.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Open Waypoint"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_WELCOME
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_COMPONENTS
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_UNPAGE_FINISH
!insertmacro MUI_LANGUAGE "English"

Function .onInit
  SetShellVarContext current
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "This build needs 64-bit Windows."
    Abort
  ${EndIf}
  SetRegView 64
  ReadRegStr $0 HKCU "${KEY}" "InstallLocation"
  StrCmp $0 "" +2
    StrCpy $INSTDIR "$0"
FunctionEnd

Function un.onInit
  SetShellVarContext current
  SetRegView 64
  ReadRegStr $0 HKCU "${KEY}" "InstallLocation"
  StrCmp $0 "$INSTDIR" +3
    MessageBox MB_ICONSTOP "This copy does not match the registered installation for this account."
    Abort
FunctionEnd

Function .onVerifyInstDir
  ReadRegStr $0 HKCU "${KEY}" "InstallLocation"
  ${If} $0 != ""
  ${AndIf} $0 != "$INSTDIR"
    Abort
  ${EndIf}
  StrLen $1 "$INSTDIR"
  ${If} $1 > 185
  ${OrIf} $1 < 5
    Abort
  ${EndIf}
FunctionEnd

Section "Waypoint Browser" SecApp
  SectionIn RO
  SetRegView 64
  Call .onVerifyInstDir
  ReadRegStr $0 HKCU "${KEY}" "InstallLocation"
  ${If} $0 != "$INSTDIR"
    IfFileExists "$INSTDIR\*.*" 0 Empty
      FindFirst $1 $2 "$INSTDIR\*.*"
      scan:
        StrCmp $2 "" endscan
        StrCmp $2 "." next
        StrCmp $2 ".." next
        FindClose $1
        MessageBox MB_ICONSTOP "Choose an empty folder for Waypoint." /SD IDOK
        Abort
      next:
        FindNext $1 $2
        Goto scan
      endscan:
        FindClose $1
    Empty:
  ${EndIf}
  SetOutPath "$INSTDIR"
  SetOverwrite on
  ClearErrors
  File "${PAYLOAD}\waypoint.exe"
  File "${PAYLOAD}\waypoint-runtime.exe"
  File "${PAYLOAD}\waypoint-image.exe"
  File "${PAYLOAD}\waypoint-media.exe"
  File "${PAYLOAD}\COMPATIBILITY-NOTICES.txt"
  File "${PAYLOAD}\THIRD-PARTY.txt"
  File "${PAYLOAD}\GPUI-NOTICES.txt"
  File "${PAYLOAD}\GPUI-LICENSE.txt"
  File "${PAYLOAD}\RUSTIUM-LICENSE.txt"
  File "${PAYLOAD}\Waypoint-LICENSE.txt"
  File "${PAYLOAD}\Welcome.txt"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  IfErrors 0 filesok
    MessageBox MB_ICONSTOP "Could not finish writing the application. Close Waypoint and run setup again." /SD IDOK
    Abort
  filesok:
  WriteRegStr HKCU "${KEY}" "DisplayName" "${APP}"
  WriteRegStr HKCU "${KEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${KEY}" "Publisher" "Waypoint contributors"
  WriteRegStr HKCU "${KEY}" "Comments" "GPUI desktop preview with Rustium"
  WriteRegStr HKCU "${KEY}" "DisplayIcon" "$INSTDIR\waypoint.exe,0"
  WriteRegStr HKCU "${KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "${KEY}" "QuietUninstallString" '"$INSTDIR\Uninstall.exe" /S'
  WriteRegDWORD HKCU "${KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${KEY}" "NoRepair" 1
  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  WriteRegDWORD HKCU "${KEY}" "EstimatedSize" $0
  WriteRegStr HKCU "${PROGID}" "" "Waypoint web link"
  WriteRegStr HKCU "${PROGID}" "URL Protocol" ""
  WriteRegStr HKCU "${PROGID}\DefaultIcon" "" "$INSTDIR\waypoint.exe,0"
  WriteRegStr HKCU "${PROGID}\shell\open\command" "" '"$INSTDIR\waypoint.exe" --url "%1"'
  WriteRegStr HKCU "${CLIENT}" "" "${APP}"
  WriteRegStr HKCU "${CLIENT}\DefaultIcon" "" "$INSTDIR\waypoint.exe,0"
  WriteRegStr HKCU "${CLIENT}\shell\open\command" "" '"$INSTDIR\waypoint.exe"'
  WriteRegStr HKCU "${CLIENT}\Capabilities" "ApplicationName" "${APP}"
  WriteRegStr HKCU "${CLIENT}\Capabilities" "ApplicationIcon" "$INSTDIR\waypoint.exe,0"
  WriteRegStr HKCU "${CLIENT}\Capabilities" "ApplicationDescription" "Experimental browser built with Rust"
  WriteRegStr HKCU "${CLIENT}\Capabilities\URLAssociations" "http" "WaypointBrowser.URL"
  WriteRegStr HKCU "${CLIENT}\Capabilities\URLAssociations" "https" "WaypointBrowser.URL"
  WriteRegStr HKCU "Software\RegisteredApplications" "Waypoint Browser" "${CLIENT}\Capabilities"
  CreateShortcut "$SMPROGRAMS\Waypoint Browser.lnk" "$INSTDIR\waypoint.exe"
SectionEnd
Section "Desktop shortcut" SecDesk
  CreateShortcut "$DESKTOP\Waypoint Browser.lnk" "$INSTDIR\waypoint.exe"
SectionEnd
!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SecApp} "Installs the browser, its two helper programs, Start menu shortcut and uninstaller for this account."
  !insertmacro MUI_DESCRIPTION_TEXT ${SecDesk} "Add a shortcut to your desktop."
!insertmacro MUI_FUNCTION_DESCRIPTION_END

Section "un.Waypoint Browser" UnApp
  SectionIn RO
  SetRegView 64
  retry:
  ClearErrors
  Delete "$INSTDIR\waypoint.exe"
  Delete "$INSTDIR\waypoint-runtime.exe"
  Delete "$INSTDIR\waypoint-image.exe"
  Delete "$INSTDIR\waypoint-media.exe"
  Delete "$INSTDIR\waypoint-web.exe"
  Delete "$INSTDIR\WebView2Loader.dll"
  Delete "$INSTDIR\COMPATIBILITY-NOTICES.txt"
  IfErrors 0 removed
    MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "Close all Waypoint windows and click Retry." /SD IDCANCEL IDRETRY retry
    Abort
  removed:
  Delete "$INSTDIR\THIRD-PARTY.txt"
  Delete "$INSTDIR\GPUI-NOTICES.txt"
  Delete "$INSTDIR\GPUI-LICENSE.txt"
  Delete "$INSTDIR\RUSTIUM-LICENSE.txt"
  Delete "$INSTDIR\Waypoint-LICENSE.txt"
  Delete "$INSTDIR\Welcome.txt"
  Delete "$DESKTOP\Waypoint Browser.lnk"
  Delete "$SMPROGRAMS\Waypoint Browser.lnk"
  DeleteRegValue HKCU "Software\RegisteredApplications" "Waypoint Browser"
  DeleteRegKey HKCU "${CLIENT}"
  DeleteRegKey HKCU "${PROGID}"
  DeleteRegKey HKCU "${KEY}"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
SectionEnd
Section /o "un.Delete bookmarks, history, settings and site data" UnData
  ClearErrors
  Delete "$LOCALAPPDATA\Waypoint\Profile\desktop.redb"
  IfErrors keepkey
  Delete "$LOCALAPPDATA\Waypoint\Profile\device.key"
  Delete "$LOCALAPPDATA\Waypoint\Profile\daily-photo-v1"
  RMDir /r "$LOCALAPPDATA\Waypoint\Profile\WebView2"
  RMDir "$LOCALAPPDATA\Waypoint\Profile"
  RMDir "$LOCALAPPDATA\Waypoint"
  Goto done
  keepkey:
    MessageBox MB_ICONEXCLAMATION "The profile could not be removed. Its key was kept." /SD IDOK
  done:
SectionEnd
!insertmacro MUI_UNFUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${UnApp} "Remove Waypoint, shortcuts and registration. Your downloads will stay on the computer."
  !insertmacro MUI_DESCRIPTION_TEXT ${UnData} "Permanently remove Waypoint browser data for this Windows account. Leave unchecked to keep it."
!insertmacro MUI_UNFUNCTION_DESCRIPTION_END
