# Waypoint Browser · Rustium 0.7.0 preview

GPUI provides the desktop interface. Rustium handles all navigation and page rendering. See [the local test record](LOCAL-PREVIEW.md) for site limitations and test instructions.

![Science headlines in Waypoint](validation/local-science.png)

## Install on Windows 11 x64

Close Waypoint before running **Waypoint-0.8.0-Setup-x64.exe**. Setup uses the same per-user installation and profile as the previous version. Remove it from Windows Settings → Apps → Installed apps. Leave the optional data removal box unchecked to keep your profile.

## Build from source on Windows 11 x64

1. Extract the entire source archive to a short local path such as `C:\src\Waypoint`. Keep the folders together. Close any installed copy of Waypoint before using the same profile.
2. Have stable Rust for x86_64-pc-windows-msvc, Visual Studio C++ Build Tools, the Windows SDK including `rc.exe`, CMake and NASM available. The initial build downloads dependencies and needs several gigabytes of working space. The Windows host uses GPUI’s Direct3D renderer with the built-in Windows shader compiler. The local renderer adapter keeps GPUI’s original HLSL and caches bytecode per process.
3. Double-click **Build-GPUI.cmd**. It locates the x64 developer environment, runs Build.ps1 with the AppOnly option and launches the built application after its checks pass. The script does not install tools or change the default browser.
4. For subsequent launches open **dist\\waypoint.exe**. Keep waypoint-runtime.exe, waypoint-image.exe and waypoint-media.exe beside it. For a temporary session, run `.\dist\waypoint.exe --private` in PowerShell.

To build manually, open the extracted root in an x64 Developer PowerShell and run the commands below.

```powershell
.\Build.ps1 -AppOnly
.\dist\waypoint.exe
```

To generate **Waypoint-Setup-x64.exe**, install NSIS 3 with Modern UI 2 and run `.\Build.ps1` without the switch. This uses the same installation identity as the previous Waypoint build. The per-user uninstaller appears in Windows Settings under Apps. For side-by-side evaluation, use the portable app in dist. Close all other Waypoint processes first. To avoid changes to an existing profile, run with --private.

## Run on Linux

For a Debian-based x86-64 system with glibc 2.39 or later, use a graphical X11 or XWayland session and a working Vulkan driver. The file picker needs a working desktop portal. From the directory holding the preview package, run the following.

```sh
sudo apt install ./Waypoint-0.8.0-amd64.deb
waypoint-gpui-preview
```

Use `waypoint-gpui-preview --private` for an isolated session. Remove the package with `sudo apt remove waypoint-gpui-preview`. The normal profile stays on disk. This preview ships a development build and the matching runtime worker. An initial load may take a few seconds.

See [the Linux build guide](BUILD.md#linux-x86-64) for the development dependencies and packaging commands.

## Media playback

[Try the player and review its limits](LOCAL-PREVIEW.md). This preview uses WinMM on Windows and a PulseAudio-compatible server on Linux.

## Make it yours

| Control | What it changes |
| --- | --- |
| Right-click a tab or press Ctrl+Shift+P | Pin or unpin. Up to ten pinned tabs reopen at the left of the strip on startup. Closing a pinned tab removes the pin. The overall tab limit is twelve. |
| Menu → Pin to homepage | Name and save the current page. The Add tile also accepts an address. Right-click a shortcut to edit or remove it. |
| Customize → Pinned shortcuts | Move shortcuts earlier with the left arrow, edit the name or URL, or remove a shortcut. Up to twelve fit on the homepage. |
| Customize → Choose background | Select Alpine glow, Amber dunes, Polar night or local photos. Choose up to 24 JPEG, PNG or WebP files, each up to 25 MB. Files stay on your device. |
| Bing daily photograph | Load a daily photo and credit from Bing. Refresh the homepage to check again. The last successful photo is available offline. |
| Customize → On your homepage | Toggle the clock, 24-hour time, shortcuts and headlines independently. |
| Headlines | Switch between World, Technology, Science and India. Refresh to check for updates or use the arrows to browse up to 36 links. |
| Gear or Ctrl+, | Select DuckDuckGo, Google or Bing. Change accent color, glass, zoom, JavaScript and history. Clear session cookies and history separately. |
| Shield | Toggle the built-in ad and tracker filter. Reload an open page after changing the policy. |
| Ctrl+L / Ctrl+T / Ctrl+W / Ctrl+Shift+T | Focus the address bar, open, close or restore a tab. Ctrl+Tab switches tabs. |
| Ctrl+D / Ctrl+H / Ctrl+J | Toggle a bookmark, view history or show downloads. Right-click a web link to choose a new download path or use Ctrl+S for page source. |
| Ctrl+Shift+N | Open a separate private process. Its preferences and pins are temporary. Files intentionally saved to disk remain. |

![Settings and appearance controls](validation/gpui-settings.png)

## What is included

The toolbar and flyouts use the blurred wallpaper. The search field, tiles and news surface use layered translucent colors. Glass can be switched off. The blur is drawn inside the app. The operating system desktop behind the window is never captured.

News is on by default in normal windows. The selected topic requests up to three feeds separately from page cookies. Waypoint checks about every five minutes while the homepage is visible. Manual refresh rechecks the sources. If nothing changed, the next group appears when available. The current list stays in memory during a temporary outage.

Rustium handles every tab. The [request filter](components/browser-shell/src/filter.rs) applies to supported subresources. Use the site search field or type `yt rust programming`, `g rust programming` or `r rust` in the address bar. A JavaScript check can still prevent results.

Rustium still has experimental web compatibility and isolation. Use public test pages and keep credentials, payments and private data out of this preview. Complex forms, media, authenticated applications and some scripts may fail. The GPUI change does not alter those engine limits.

![Earlier 0.5.0 preview of Polar night and a custom shortcut](validation/gpui-polar.png)

## Source map

- [Window, tabs, keyboard input and navigation](components/browser-shell/src/desktop.rs)
- [Homepage and settings panels](components/browser-shell/src/surfaces.rs)
- [Search and wallpaper processing](components/browser-shell/src/start.rs)
- [Stored preferences and migration defaults](components/browser-shell/src/profile.rs)
- [Rustium host adapter](components/browser-shell/src/rustium.rs)
- [Additional dependency notices](installer/GPUI-NOTICES.txt) and [GPUI license](components/browser-shell/src/GPUI-LICENSE.txt)

The Waypoint and Rustium licenses remain separate. See the [project terms](LICENSE) and [Rustium terms](components/browser-shell/src/RUSTIUM-LICENSE.txt).

- [News sources and topic filtering](components/browser-shell/src/news.rs)
- [Public reading views](components/browser-shell/src/reader.rs)
