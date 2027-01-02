# Waypoint Browser 0.8.0

## Waypoint Browser 0.8.0

Play short direct H.264 MP4 files and supported audio in a tab, with seeking, mute, speed and fullscreen controls. Settings add playback permissions, site mute, image loading, HTTPS upgrades and cache clearing. The tab menu adds duplication.

**Matched versions** · [Waypoint 0.8.0 · Rustium 0.7.0](https://github.com/pramit-maity/waypoint-browser/tree/0.8.0/COMPONENTS.json)

### Install

- **Windows x64** · [Download the per-user installer](https://github.com/pramit-maity/waypoint-browser/releases/download/0.8.0/Waypoint-0.8.0-Setup-x64.exe). Close the previous version first. Open **Waypoint Browser** from Start. Remove it in Settings → Apps → Installed apps.
- **Debian / Ubuntu amd64** · [Download the Debian package](https://github.com/pramit-maity/waypoint-browser/releases/download/0.8.0/Waypoint-0.8.0-amd64.deb), run `sudo apt install ./Waypoint-0.8.0-amd64.deb` in the download folder, then run `waypoint-gpui-preview`.
- **Portable** · Extract the Windows ZIP or Linux tar.xz and keep the files together. The [source ZIP](https://github.com/pramit-maity/waypoint-browser/releases/download/0.8.0/Waypoint-0.8.0-source.zip) and SHA256SUMS.txt are attached below.

### Limits

A file must be directly accessible, at most 48 MiB and ten minutes. Adaptive streaming, DRM and YouTube watch playback remain unsupported. Google Search and Reddit can stop at verification. A public login page or a list of links does not establish full social app support.

Development preview for public test data. The Windows binaries are unsigned. Avoid private accounts and sensitive data. Review the [source and license](https://github.com/pramit-maity/waypoint-browser/tree/0.8.0) before using or distributing the code.

Both desktop repositories provide the same installer. It uses the existing Waypoint profile. Back up your profile before upgrading. Linux requires an X11 or XWayland session and Vulkan.

[Detailed compatibility results](LOCAL-PREVIEW.md) · [Build instructions](BUILD.md)
