![Waypoint Browser 0.8.0 · Windows and Linux · 12 components · Built with Rust](media/route.svg)

[Build guide](BUILD.md#source-build)  ·  [Why Rust](#why-rust)  ·  [Components](#components)  ·  [Test results](LOCAL-PREVIEW.md#verification)  ·  [Known limits](#known-limits)  ·  [Contribute](CONTRIBUTING.md)  ·  [License](LICENSE)

# Waypoint Browser

**[Release 0.8.0](https://github.com/pramit-maity/waypoint-browser/releases/tag/0.8.0)** · [Windows setup](https://github.com/pramit-maity/waypoint-browser/releases/download/0.8.0/Waypoint-0.8.0-Setup-x64.exe) · [Linux package](https://github.com/pramit-maity/waypoint-browser/releases/download/0.8.0/Waypoint-0.8.0-amd64.deb) · [Source](https://github.com/pramit-maity/waypoint-browser/releases/download/0.8.0/Waypoint-0.8.0-source.zip)

[What changed and what works](LOCAL-PREVIEW.md) · [Build](BUILD.md)

Rustium now plays short MP4 and audio files in Waypoint. [Try the player](LOCAL-PREVIEW.md#play-a-clip) or inspect the [Rust media decoder](components/browser-shell/rustium-media/src/lib.rs). The new tab page includes four Indian publishers. Try **Science**, **India** or a YouTube search such as `yt rust programming`.

**Engine · [Rustium 0.7.0](https://github.com/pramit-maity/Rustium/tree/0.7.0)** · [Embedding guide](Rustium/EMBEDDING.md) · [Engine code](components/browser-shell/src/rustium.rs)

**Waypoint is an experimental desktop browser built around twelve Rust components.** Follow a page from its first network request to its first frame, then change one stage and see the result in the same window.

We chose Rust for the rewrite because a browser has to manage data that changes hands constantly. A tab can close during a download, a script can change a page during layout, and a decoded image can outlive the worker that produced it. Rust lets us make those lifetimes explicit in the code.

![Waypoint with news from India](validation/local-india.png)

**[GPUI preview guide](GPUI.md)** · [Settings](validation/settings-0.7.0.png) · [Polar night](validation/gpui-polar.png)

Choose **Customize** on a new tab to change wallpapers, enable Bing daily photographs, pin shortcuts, or hide the clock and news. Open the gear for search, color and privacy preferences. The shield controls the built-in request filter.

> **Development preview.** Use public test pages. Keep passwords, payments and personal data out of this build. The sandbox is incomplete and the Windows package is unsigned.

## Waypoint and Rustium

Waypoint supplies the tabs, address bar, profiles and downloads. [Rustium](https://github.com/pramit-maity/Rustium) is the reusable engine extracted from this browser. It exposes the page pipeline to developers who want to build their own interface.

The [desktop](components/browser-shell/src/desktop.rs) calls Rustium when navigation completes. It checks that the response still belongs to this tab, renders the page and restores the correct history position. The [snapshot and inspection commands](components/browser-shell/src/main.rs) use the same rendering entry point. Waypoint keeps a [local copy of the engine module](components/browser-shell/src/rustium.rs) alongside its twelve components. Changes upstream need to be synced explicitly.

**Rendering** uses Rustium on Windows and Linux. The browser can show a reading view for public data included in an HTML response. It labels unavailable content separately.

## Why Rust

The hardest part of a browser is often deciding **who can change what, and when**. In safe Rust, the compiler checks that borrowed data stays alive and that an exclusive borrow cannot overlap other uses. Waypoint uses those rules to keep the page, the UI and background work separate.

| When you… | What Waypoint does | Why it matters |
| --- | --- | --- |
| Open a second page before the first loads | [Navigation tickets](components/browser-shell/src/nav.rs) track the active request. Dropping a tab cancels pending work. | A late response cannot replace a newer page through this path. |
| Look at an image | The [decoder](components/browser-image/src/worker.rs) sends a bounded result to the host, which owns the returned pixels. | The image can stay on screen after the worker exits. |
| Scroll a page | The [compositor](components/browser-compositor/src/tile.rs) keeps its previous frame and borrows the next drawing plan. | It can reuse unchanged tiles and report how much it redrew. |
| Work on the storage engine | [Transaction methods](components/browser-storage/src/scheduler.rs) take ownership of a transaction when it ends. | The compiler rejects a second commit of that same transaction. |

**For contributors**, Cargo lets you reproduce one behavior with a fixture and a small test. For example, [the loader’s address tests](components/browser-loader-hybrid/tests/addresses.rs) run without launching a desktop window. Each component README explains a design decision and suggests one small contribution.

**Trade-offs.** Rust catches many memory and concurrency mistakes during compilation. It cannot decide whether a page should be trusted. Sandboxing, protocol checks and compatibility testing still require separate work. Cargo builds two dependency graphs, uses native tools on Windows and includes C and assembly through AWS-LC. We have no cross-browser benchmark showing a general speed or memory advantage.

## Try the browser

On Windows you can also double-click **Build-GPUI.cmd** in the extracted source to build and launch the app with the prerequisites below.

Use a short checkout path on Windows 11 x64. Open Developer PowerShell with Rust 1.100.1, Visual Studio C++ tools, the Windows SDK with rc.exe, CMake and NASM available. Cargo needs registry access on the first build.

```powershell
# From the extracted GPUI source folder
.\Build.ps1 -AppOnly
.\dist\waypoint.exe
```

The build runs tests and puts the desktop app, the script, image and media workers in `dist`. Keep them together. To build the per-user installer and uninstaller, install NSIS 3 and run `.\Build.ps1` without the switch. See [Windows and Linux instructions](BUILD.md) for details.

[Keyboard shortcuts](installer/Welcome.txt) · Try **Ctrl+L** to visit a public page, **Ctrl+D** to bookmark it and **Ctrl+H** to see your history. Right-click a link to prepare a download, then press **Ctrl+J** to inspect the queue.

## How Rustium renders a page

1. **Load.** The shell hands an address to the loader. The HTML parser returns a document tree. Inline styles help determine the initial background.
2. **Measure and paint.** Layout resolves styles and places text and boxes. The image worker returns first frames. Paint rasterizes the page and the compositor blends it over the canvas.
3. **Respond.** For eligible pages, a separate runtime runs JavaScript and returns document snapshots. The shell updates the page and saves bookmarks and preferences through the profile service.

## Components

This checkout contains all twelve components. The desktop shell is 0.8.0. The loader, JavaScript engine and runtime are 0.7.0. The image decoder is 0.6.0. The other components remain at 0.5.0. See [the version list](COMPONENTS.json).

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

## Desktop checks

The [local test record](LOCAL-PREVIEW.md) distinguishes live pages from fixture tests. The [older release test record](validation/GPUI.md) describes the earlier build.

![Rustium playing the MDN flower video](validation/media-0.7.0.png)

## What the original preview passed

| Recorded check | First run | Second run |
| --- | --- | --- |
| Merged shell tests on Linux | 69 passed | 69 passed |
| Self-test with both worker programs | Passed | Passed |
| Example Domain, IANA and Rust homepages | All returned HTTP 200 | All returned HTTP 200 |

The [original verification record](validation/RESULTS.md) covers the supplied build before the split and package version changes. IANA scripts were skipped by policy. These three sites give a small smoke test.

## Known limits

- Google Search and Reddit stopped at JavaScript checks in live tests. YouTube search listings were readable. The tested YouTube watch page offered no directly playable MP4. Signed-in feeds are unsupported.

- The renderer has partial isolation. Layout and the UI share a process. Networking starts enabled and a page can send requests.
- Timers and event delivery are limited. Complex forms, media, extensions and many web APIs remain incomplete. Profile storage exposes only part of the standalone storage functionality.
- Documents use CPU painting and SDR. Animated images show a first frame. Standalone GPU, HDR and 3D examples are available in the component repositories.
- Downloads are manual, capped at 256 MiB and lack integrated malware scanning. The installer leaves the current default browser unchanged.

## Contributing

Start with the [contribution guide](CONTRIBUTING.md). Bug reports, reduced test pages, documentation improvements and pull requests are welcome. Choose the component that owns a behavior, or use this repository for changes spanning multiple components.

## License and credits

**[Waypoint Community License 1.0](LICENSE)** · You can build, modify, contribute and share original Waypoint code for free with credit. Identify your changes and keep the license. Selling copies or including them in a paid product requires separate written permission. You may only claim authorship of your own work. This is a source-available license. Separate licenses continue to govern third-party material.

**Rustium exception.** The new [Rustium module](components/browser-shell/src/rustium.rs) has a [separate permission license](components/browser-shell/src/RUSTIUM-LICENSE.txt). Inspection, local evaluation, testing and contributions are free. [Request written permission from Pramit Maity](https://github.com/pramit-maity/Rustium/issues/new?title=Permission%20request) for other uses of that code, including redistribution of builds containing it. He may grant permission for free, offer paid terms or decline. Earlier Waypoint releases retain their original terms.

**Storage exception.** The [Storage component](components/browser-storage/LICENSE) retains its existing MIT license, which permits sale subject to its notice requirements.

[License](LICENSE) · [Third-party notices](installer/THIRD-PARTY.txt) · [Original archive inventory](validation/INPUTS.sha256)

Pramit Maity maintains Waypoint. Waypoint builds on Boa, Blitz, Stylo, Taffy, Parley, Vello and other projects credited in the component directories. Bundled code, fonts, fixtures and other separately licensed material retain their own terms.
