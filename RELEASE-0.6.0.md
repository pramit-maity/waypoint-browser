## Waypoint 0.6.0 · Desktop preview

**Waypoint Browser and component 09, Waypoint Shell, now ship together at 0.6.0.** The remaining eleven components and Rustium stay at 0.5.0. Both releases provide the same integrated desktop application.

### What changed

- **A real daily photograph.** Choose **Customize → Bing daily photograph**. Waypoint fetches the current Bing image and its credit, checks again when the day changes, and keeps the last good download for offline use. A static selection remains yours until you turn daily photos on. A fresh normal profile starts with daily photos on. Private windows start with the feature off.
- **YouTube, Facebook and Instagram.** Waypoint opens these sites inside the current tab using a Rust helper with WebView2 on Windows and WebKitGTK on Linux. The toolbar marks the tab **Compatibility**. Back, forward, reload, zoom and the address field are connected to that view. Other ordinary tabs use Rustium. Turn off **Settings → Site compatibility** to use Rustium for all new pages.
- **One tab row.** The extra system title strip is gone. Drag the empty space next to the tabs to move the window. Window controls are on the right.
- **Website icons.** Right-click a tab or press **Ctrl+Shift+P**. Waypoint requests the site's own favicon. A letter appears if the origin supplies no usable icon.

### Install or run

| Platform | Package | Instructions |
| --- | --- | --- |
| Windows 11 x64 | Waypoint-GPUI-Setup-0.6.0-x64.exe | Close Waypoint, run Setup, then launch Waypoint Browser from Start. Remove it under Settings → Apps → Installed apps. The default browser stays unchanged. |
| Windows x64 portable | Waypoint-0.6.0-Windows-x64.zip | Extract the entire folder and open waypoint.exe. Keep the helpers and DLL alongside it. |
| Debian or Ubuntu x86-64 | Waypoint-GPUI-0.6.0-amd64.deb | Run `sudo apt install ./Waypoint-GPUI-0.6.0-amd64.deb` and launch Waypoint Browser or `waypoint-gpui-preview`. Remove with `sudo apt remove waypoint-gpui-preview`. |
| Linux x86-64 portable | Waypoint-0.6.0-Linux-x86_64.tar.xz | Extract the archive and run `./waypoint` in its folder. System dependencies are still needed. |

The Windows helper needs the [Microsoft Edge WebView2 Runtime](https://developer.microsoft.com/microsoft-edge/webview2/). The Linux build needs X11 or XWayland, Vulkan, GTK 3 and WebKitGTK 4.1. The source ZIP contains the full project with build instructions. SHA256SUMS.txt lists the file hashes.

### Verification

The browser passed 85 offline checks twice. The online tests fetched and decoded the Bing photo and the three favicons, and checked the news feeds. The Linux desktop displayed the three public pages. The pinned YouTube icon returned after a restart. The Linux portable and Debian builds both passed the packaged self-test.

### What to expect

This preview is for public pages. The Windows packages are unsigned. Avoid entering sensitive information. Sign-in, protected video, playback, extension support and full browser sandboxing are outside the verified scope. Websites may request consent or display different content by region. Keyboard shortcuts can be handled by the embedded page while it has focus.

Compatibility tabs have their own site data, networking and content policies. The Rustium ad filter and clear-cookies command do not manage those tabs. A link followed inside a compatibility tab can remain there, including a redirect to another domain. The address bar shows the current URL. Command-line snapshots still use Rustium.
