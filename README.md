![Waypoint Browser 0.6.0 · Desktop preview · 12 components · Built with Rust](https://raw.githubusercontent.com/pramit-maity/waypoint-browser/0.6.0/media/route.svg)

# Waypoint Browser 0.6.0

Waypoint is an experimental desktop browser for **Windows and Linux**. Its GPUI interface brings together twelve Rust components, with [Rustium 0.5.0](https://github.com/pramit-maity/Rustium) as the default engine.

**[Release notes](https://github.com/pramit-maity/waypoint-browser/releases/tag/0.6.0)** · [Browse 0.6.0 source](https://github.com/pramit-maity/waypoint-browser/tree/0.6.0) · [Test results](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/validation/GPUI.md) · [Why Rust](#why-rust) · [Components](#components) · [Contribute](#contributing) · [License](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/LICENSE)

| Platform | Installer | Portable |
| --- | --- | --- |
| Windows 11 x64 | [Download setup (.exe)](https://github.com/pramit-maity/waypoint-browser/releases/download/0.6.0/Waypoint-GPUI-Setup-0.6.0-x64.exe) | [Windows ZIP](https://github.com/pramit-maity/waypoint-browser/releases/download/0.6.0/Waypoint-0.6.0-Windows-x64.zip) |
| Debian / Ubuntu x86-64 | [Download package (.deb)](https://github.com/pramit-maity/waypoint-browser/releases/download/0.6.0/Waypoint-GPUI-0.6.0-amd64.deb) | [Linux archive (.tar.xz)](https://github.com/pramit-maity/waypoint-browser/releases/download/0.6.0/Waypoint-0.6.0-Linux-x86_64.tar.xz) |

[Install or uninstall](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/RELEASE-0.6.0.md#install-or-run) · [Full browser source ZIP](https://github.com/pramit-maity/waypoint-browser/releases/download/0.6.0/Waypoint-0.6.0-source.zip) · [SHA-256 checksums](https://github.com/pramit-maity/waypoint-browser/releases/download/0.6.0/SHA256SUMS.txt)

> **Building 0.6.0?** Use the [0.6.0 tag](https://github.com/pramit-maity/waypoint-browser/tree/0.6.0) or the source ZIP above. The code on `main` is still at 0.5.0.

![Alpine glow new tab with YouTube, Facebook and Instagram pinned, homepage shortcuts and technology headlines](media/waypoint-0.6.0-home.png)

*Waypoint 0.6.0 on Linux with the Alpine glow background. The three pinned tabs show their site icons on the left.*

## What changed in 0.6.0

- **Daily photos.** Choose **Customize → Bing daily photograph** to load a new photo and its credit each day. Waypoint keeps the last successful download for offline use.
- **One tab row.** Drag the space next to the tabs to move the window. Minimize, maximize and close are on the same row.
- **Pinned tabs.** Right-click a tab or press **Ctrl+Shift+P** to pin it. The site icon appears on the tab, with a letter as the fallback.
- **Site compatibility.** YouTube, Facebook and Instagram open in the current tab through WebView2 on Windows or WebKitGTK 4.1 on Linux. Keep JavaScript and **Settings → Site compatibility** enabled.

| Settings · Polar night | Customize homepage · Bing daily photo |
| --- | --- |
| ![Waypoint settings over Polar night with glass, ad filtering and site compatibility controls](media/waypoint-0.6.0-settings.png) | ![Customize homepage panel with Bing daily photograph enabled and pinned shortcuts](media/waypoint-0.6.0-customize.png) |

[GPUI guide](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/GPUI.md) · [Embedding Rustium](https://github.com/pramit-maity/Rustium/blob/main/EMBEDDING.md)

> **Development preview.** Use public test pages. Keep passwords, payments and personal data out of this build. The sandbox is incomplete and the Windows package is unsigned.

## Waypoint and Rustium

Waypoint supplies the tabs, address bar, profiles and downloads. [Rustium](https://github.com/pramit-maity/Rustium) is the reusable engine extracted from this browser. It exposes the page pipeline to developers who want to build their own interface.

The [desktop](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/components/browser-shell/src/desktop.rs) calls Rustium when navigation completes. It checks that the response still belongs to this tab, renders the page and restores the correct history position. The [snapshot and inspection commands](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/components/browser-shell/src/main.rs) use the same rendering entry point. Waypoint keeps a [local copy of the engine module](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/components/browser-shell/src/rustium.rs) alongside its twelve components. Changes upstream need to be synced explicitly.

**Site compatibility** uses WebView2 on Windows or WebKitGTK on Linux to display YouTube, Instagram and Facebook. These views have separate storage and network controls. Rustium handles the remaining pages by default. The [Rust helper](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/components/browser-shell/site-view/src/main.rs) receives navigation commands from the desktop over private pipes.

## Why Rust

The hardest part of a browser is often deciding **who can change what, and when**. In safe Rust, the compiler checks that borrowed data stays alive and that an exclusive borrow cannot overlap other uses. Waypoint uses those rules to keep the page, the UI and background work separate.

| When you… | What Waypoint does | Why it matters |
| --- | --- | --- |
| Open a second page before the first loads | [Navigation tickets](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/components/browser-shell/src/nav.rs) track the active request. Dropping a tab cancels pending work. | A late response cannot replace a newer page through this path. |
| Look at an image | The [decoder](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/components/browser-image/src/worker.rs) sends a bounded result to the host, which owns the returned pixels. | The image can stay on screen after the worker exits. |
| Scroll a page | The [compositor](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/components/browser-compositor/src/tile.rs) keeps its previous frame and borrows the next drawing plan. | It can reuse unchanged tiles and report how much it redrew. |
| Work on the storage engine | [Transaction methods](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/components/browser-storage/src/scheduler.rs) take ownership of a transaction when it ends. | The compiler rejects a second commit of that same transaction. |

**For contributors**, Cargo lets you reproduce one behavior with a fixture and a small test. For example, [the loader’s address tests](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/components/browser-loader-hybrid/tests/addresses.rs) run without launching a desktop window. Each component README explains a design decision and suggests one small contribution.

**Trade-offs.** Rust catches many memory and concurrency mistakes during compilation. It cannot decide whether a page should be trusted. Sandboxing, protocol checks and compatibility testing still require separate work. Cargo builds two dependency graphs, uses native tools on Windows and includes C and assembly through AWS-LC. We have no cross-browser benchmark showing a general speed or memory advantage.

## Try the browser

Close Waypoint before running the Windows installer. To use the portable build, extract the whole folder and run `waypoint.exe` on Windows or `./waypoint` on Linux. Keep the helpers alongside it.

On Linux, install the Debian package with `sudo apt install ./Waypoint-GPUI-0.6.0-amd64.deb` and launch `waypoint-gpui-preview`. The build needs glibc 2.39 or newer, X11 or XWayland, Vulkan, GTK 3 and WebKitGTK 4.1. Windows compatibility tabs need the Microsoft Edge WebView2 Runtime.

To build the same version from source, follow the [Windows and Linux build guide](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/BUILD.md#source-build) from the tagged checkout.

[Keyboard shortcuts](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/installer/Welcome.txt) · Try **Ctrl+L** to visit a public page, **Ctrl+D** to bookmark it and **Ctrl+H** to see your history. Right-click a link to prepare a download, then press **Ctrl+J** to inspect the queue.

## How Rustium renders a page

1. **Load.** The shell hands an address to the loader. The HTML parser returns a document tree. Inline styles help determine the initial background.
2. **Measure and paint.** Layout resolves styles and places text and boxes. The image worker returns first frames. Paint rasterizes the page and the compositor blends it over the canvas.
3. **Respond.** For eligible pages, a separate runtime runs JavaScript and returns document snapshots. The shell updates the page and saves bookmarks and preferences through the profile service.

## Components

All twelve source folders live here so one checkout can build the browser. The component names link to separate repositories. The shell is 0.6.0 and the remaining components are 0.5.0. The source links point to the 0.6.0 tag.

| No. | Repository | Role in Waypoint | Tagged source |
| --- | --- | --- | --- |
| 01 | [Network loader](https://github.com/pramit-maity/waypoint-loader) | Fetch pages, assets and downloads. | [Source](https://github.com/pramit-maity/waypoint-browser/tree/0.6.0/components/browser-loader-hybrid) |
| 02 | [HTML and DOM](https://github.com/pramit-maity/waypoint-dom) | Turn HTML into a navigable document tree. | [Source](https://github.com/pramit-maity/waypoint-browser/tree/0.6.0/components/browser-dom-v2) |
| 03 | [CSS engine](https://github.com/pramit-maity/waypoint-css) | Resolve style rules and the page background. | [Source](https://github.com/pramit-maity/waypoint-browser/tree/0.6.0/components/browser-css-v3) |
| 04 | [Text and fonts](https://github.com/pramit-maity/waypoint-text) | Shape and rasterize tab titles. | [Source](https://github.com/pramit-maity/waypoint-browser/tree/0.6.0/components/browser-text) |
| 05 | [Image decoder](https://github.com/pramit-maity/waypoint-image) | Decode images in a separate worker. | [Source](https://github.com/pramit-maity/waypoint-browser/tree/0.6.0/components/browser-image) |
| 06 | [Page layout](https://github.com/pramit-maity/waypoint-layout) | Position boxes and wrap text for a viewport. | [Source](https://github.com/pramit-maity/waypoint-browser/tree/0.6.0/components/browser-layout) |
| 07 | [Paint engine](https://github.com/pramit-maity/waypoint-paint) | Rasterize the page into a pixel surface. | [Source](https://github.com/pramit-maity/waypoint-browser/tree/0.6.0/components/browser-paint) |
| 08 | [Compositor](https://github.com/pramit-maity/waypoint-compositor) | Combine painted layers and track scrolling. | [Source](https://github.com/pramit-maity/waypoint-browser/tree/0.6.0/components/browser-compositor) |
| 09 | [Desktop shell](https://github.com/pramit-maity/waypoint-shell) | Manage tabs, navigation and downloads. | [Source](https://github.com/pramit-maity/waypoint-browser/tree/0.6.0/components/browser-shell) |
| 10 | [JavaScript engine](https://github.com/pramit-maity/waypoint-js) | Evaluate JavaScript and resolve modules. | [Source](https://github.com/pramit-maity/waypoint-browser/tree/0.6.0/components/browser-js) |
| 11 | [Web runtime](https://github.com/pramit-maity/waypoint-runtime) | Connect scripts to documents and web APIs. | [Source](https://github.com/pramit-maity/waypoint-browser/tree/0.6.0/components/browser-runtime) |
| 12 | [Profile storage](https://github.com/pramit-maity/waypoint-storage) | Keep bookmarks, history and preferences. | [Source](https://github.com/pramit-maity/waypoint-browser/tree/0.6.0/components/browser-storage) |

The [shell](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/components/browser-shell/Cargo.toml) and [runtime](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/components/browser-runtime/Cargo.toml) have separate Cargo dependency graphs. This allows the layout stack and the JavaScript stack to use different ICU versions. The [build script](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/Build.ps1) assembles the executables.

## Desktop checks

The [0.6.0 verification record](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/validation/GPUI.md) lists two successful runs of 85 offline tests. The Linux desktop displayed YouTube search and the Facebook and Instagram sign-in pages. Both Linux packages passed their self-tests. Windows checks covered the build, installer contents and embedded uninstaller. Account sign-in, video playback and DRM remain unverified.

![Waypoint Field Guide with keyboard shortcuts and the three pinned site icons on the tab strip](media/waypoint-0.6.0-guide.png)

*The built-in Field Guide at `waypoint://start/guide`, captured in the Linux desktop build.*

[Earlier 0.5.0 checks](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/validation/RESULTS.md)

## Known limits

- The Compatibility badge identifies platform-rendered pages. The Waypoint request filter and the clear-cookies control apply to Rustium alone. See [the release notes](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/RELEASE-0.6.0.md) for runtime requirements and the scope of testing.
- The renderer has partial isolation. Layout and the UI share a process. Networking starts enabled and a page can send requests.
- Timers and event delivery are limited. Complex forms, media, extensions and many web APIs remain incomplete. Profile storage exposes only part of the standalone storage functionality.
- Documents use CPU painting and SDR. Animated images show a first frame. Standalone GPU, HDR and 3D examples are available in the component repositories.
- Downloads are manual, capped at 256 MiB and lack integrated malware scanning. The installer leaves the current default browser unchanged.

## Contributing

Start with the [contribution guide](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/CONTRIBUTING.md). Bug reports, reduced test pages, documentation improvements and pull requests are welcome. Choose the component that owns a behavior, or use this repository for changes spanning multiple components.

## License and credits

**[Waypoint Community License 1.0](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/LICENSE)** · You can build, modify, contribute and share original Waypoint code for free with credit. Identify your changes and keep the license. Selling copies or including them in a paid product requires separate written permission. You may only claim authorship of your own work. This is a source-available license. Separate licenses continue to govern third-party material.

**Rustium exception.** The new [Rustium module](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/components/browser-shell/src/rustium.rs) has a [separate permission license](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/components/browser-shell/src/RUSTIUM-LICENSE.txt). Inspection, local evaluation, testing and contributions are free. [Request written permission from Pramit Maity](https://github.com/pramit-maity/Rustium/issues/new?title=Permission%20request) for other uses of that code, including redistribution of builds containing it. He may grant permission for free, offer paid terms or decline. Earlier Waypoint releases retain their original terms.

**Storage exception.** The [Storage component](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/components/browser-storage/LICENSE) retains its existing MIT license, which permits sale subject to its notice requirements.

[License](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/LICENSE) · [Third-party notices](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/installer/THIRD-PARTY.txt) · [Original archive inventory](https://github.com/pramit-maity/waypoint-browser/blob/0.6.0/validation/INPUTS.sha256)

Pramit Maity maintains Waypoint. Waypoint builds on Boa, Blitz, Stylo, Taffy, Parley, Vello and other projects credited in the component directories. Bundled code, fonts, fixtures and other separately licensed material retain their own terms.
