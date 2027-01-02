# Waypoint desktop 0.6.0 verification

The Linux x86-64 test host used a virtual X11 display with software Vulkan. HTTPS in the test environment used the host's trusted certificate bundle. The distributed application contains no test certificate, proxy setting or TLS exception.

| Check | Observed result |
| --- | --- |
| Rust browser tests | Two runs of 85 offline checks each passed. The final run includes the Linux shutdown fix. |
| Live artwork and feed checks | Bing returned a 1920 × 1080 photo with its credit. The browser decoded all three website icons and loaded the BBC topics. |
| Helper navigation policy | Web URLs were accepted. Local files, embedded credentials, data URLs and JavaScript URLs were rejected by the navigation test. |
| Desktop session | The window opened with a single tab row and the Bing photograph. Right-clicking the YouTube tab displayed the real red favicon. The tab and icon returned after relaunch. |
| Public websites | The Linux compatibility view displayed YouTube's search page and the Facebook and Instagram sign-in pages. |
| Closing | Closing a window with multiple embedded views completed without GTK critical diagnostics after the cleanup change. |
| Linux packaging | The browser self-test passed from both the extracted Debian package and the portable archive. All four executables were present. |
| Windows x64 | Cross-built the Rust GUI, image worker and WebView2 helper. Verified the loader against the Microsoft SDK and checked the PowerShell scripts for syntax. Extracted Setup, verified every application file and checked the installer and embedded uninstaller CRCs. |

The web checks cover visual rendering of public pages. They do not measure media playback, account sign-in, DRM, extensions or comprehensive web compatibility. Expect the appearance to differ by location, network conditions, device and day. Earlier results in this folder are historical.

[Homepage and restored tab](gpui.png) · [Pinned YouTube tab](waypoint-youtube.png)
