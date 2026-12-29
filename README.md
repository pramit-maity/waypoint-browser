![Waypoint Browser 0.5.0 · Windows 11 x64 · 12 components · Built with Rust](media/route.svg)

[Build guide](BUILD.md#source-build)  ·  [Components](#components)  ·  [Test results](validation/RESULTS.md)  ·  [Known limits](#known-limits)  ·  [Controls](installer/Welcome.txt)

# Waypoint Browser

Waypoint is an experimental desktop browser built to answer a practical question. What happens between typing an address and seeing the first frame? You can trace that path through twelve Rust components, change one stage and inspect the result in the same window.

![Waypoint running its illustrated start page, with the address bar, tab strip and quick links visible](validation/desktop.png)

*The Waypoint 0.5.0 start page, captured on the Linux test host.* [View the downloads panel](validation/downloads.png)

> **Development preview.** Use public test pages. Keep passwords, payments and personal data out of this build. The sandbox is incomplete and the Windows package is unsigned.

## Try the browser

Use a short checkout path on Windows 11 x64. Open Developer PowerShell with Rust 1.100.1, Visual Studio C++ tools, the Windows SDK, CMake and NASM available. Cargo needs registry access on the first build.

```powershell
git clone --depth 1 --branch v0.5.0 https://github.com/pramit-maity/waypoint-browser.git
cd waypoint-browser
.\Build.ps1 -AppOnly
.\dist\waypoint.exe
```

The build runs tests and puts the desktop app and both workers in `dist`. Keep them together. To build the per-user installer and uninstaller, install NSIS 3 and run `.\Build.ps1` without the switch. See [Windows and Linux instructions](BUILD.md) for details.

Try **Ctrl+L** to visit a public page, **Ctrl+D** to bookmark it and **Ctrl+H** to see your history. Right-click a link to prepare a download, then press **Ctrl+J** to inspect the queue.

## How a page reaches the screen

1. **Load.** The shell hands an address to the loader. The HTML parser returns a document tree. Inline styles help determine the initial background.
2. **Measure and paint.** Layout resolves styles and places text and boxes. The image worker returns first frames. Paint rasterizes the page and the compositor blends it over the canvas.
3. **Respond.** For eligible pages, a separate runtime runs JavaScript and returns document snapshots. The shell updates the page and saves bookmarks and preferences through the profile service.

## Components

All twelve source folders live here so one checkout can build the browser. The component names link to separate repositories cut from the same `v0.5.0` tree. The source links stay in this checkout. Later changes need an explicit sync.

| No. | Repository | Role in Waypoint | Local copy |
| --- | --- | --- | --- |
| 01 | [Network loader](https://github.com/pramit-maity/waypoint-loader) | Fetch pages, assets and downloads. | [Source](components/browser-loader-hybrid/) |
| 02 | [HTML and DOM](https://github.com/pramit-maity/waypoint-dom) | Turn HTML into a navigable document tree. | [Source](components/browser-dom-v2/) |
| 03 | [CSS engine](https://github.com/pramit-maity/waypoint-css) | Resolve style rules and the page background. | [Source](components/browser-css-v3/) |
| 04 | [Text and fonts](https://github.com/pramit-maity/waypoint-text) | Shape and rasterize tab titles. | [Source](components/browser-text/) |
| 05 | [Image decoder](https://github.com/pramit-maity/waypoint-image) | Decode images in a separate worker. | [Source](components/browser-image/) |
| 06 | [Page layout](https://github.com/pramit-maity/waypoint-layout) | Position boxes and wrap text for a viewport. | [Source](components/browser-layout/) |
| 07 | [Paint engine](https://github.com/pramit-maity/waypoint-paint) | Rasterize the page into a pixel surface. | [Source](components/browser-paint/) |
| 08 | [Compositor](https://github.com/pramit-maity/waypoint-compositor) | Combine painted layers and track scrolling. | [Source](components/browser-compositor/) |
| 09 | [Desktop shell](https://github.com/pramit-maity/waypoint-shell) | Manage tabs, navigation and downloads. | [Source](components/browser-shell/) |
| 10 | [JavaScript engine](https://github.com/pramit-maity/waypoint-js) | Evaluate JavaScript and resolve modules. | [Source](components/browser-js/) |
| 11 | [Web runtime](https://github.com/pramit-maity/waypoint-runtime) | Connect scripts to documents and web APIs. | [Source](components/browser-runtime/) |
| 12 | [Profile storage](https://github.com/pramit-maity/waypoint-storage) | Keep bookmarks, history and preferences. | [Source](components/browser-storage/) |

The [shell](components/browser-shell/Cargo.toml) and [runtime](components/browser-runtime/Cargo.toml) have separate Cargo dependency graphs. This allows the layout stack and the JavaScript stack to use different ICU versions. The [build script](Build.ps1) assembles the executables.

## Why Rust

A browser hands network buffers, font data and decoded images from one stage to another. Rust’s ownership rules make these handoffs explicit, and its type system catches many invalid lifetime and thread-sharing mistakes at compile time. Cargo also lets us test a parser, a painter or a storage engine on its own.

That comes with trade-offs. The two dependency graphs take time to build and the Windows toolchain includes native build tools. The browser uses existing projects including Boa, Blitz, Stylo, Taffy, Parley and Vello. Its TLS path includes AWS-LC’s native C and assembly code. Rust alone cannot enforce a browser’s security boundaries.

## What the original preview passed

| Recorded check | First run | Second run |
| --- | --- | --- |
| Merged shell tests on Linux | 69 passed | 69 passed |
| Self-test with both worker programs | Passed | Passed |
| Example Domain, IANA and Rust homepages | All returned HTTP 200 | All returned HTTP 200 |

The [original verification record](validation/RESULTS.md) covers the supplied build before the split and package version changes. IANA scripts were skipped by policy. These three sites give a small smoke test. Windows binaries cross-compiled, but native installation, browsing and removal still need testing.

## Known limits

- The renderer has partial isolation. Layout and the UI share a process. Networking starts enabled and a page can send requests.
- Timers and event delivery are limited. Complex forms, media, extensions and many web APIs remain incomplete. Profile storage exposes only part of the standalone storage functionality.
- Documents use CPU painting and SDR. Animated images show a first frame. Standalone GPU, HDR and 3D examples are available in the component repositories.
- Downloads are manual, capped at 256 MiB and lack integrated malware scanning. The installer leaves the current default browser unchanged.

## Project credits

**AI-assisted development.** Pramit Maity selected the twelve components for Waypoint. AI assisted with implementation, integration, testing and documentation. See the [source archive inventory](validation/INPUTS.sha256) and [third-party notices](installer/THIRD-PARTY.txt) for provenance and dependency credits.
