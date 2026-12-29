# Waypoint Browser 0.5.0

This is a Windows 11 x64 development preview assembled from the twelve supplied projects. The installer is a separate download. For the exact file names and input hashes see [the archive list](validation/INPUTS.sha256). The original uploads remain unchanged. This source tree includes the integrated copies, which supersede earlier standalone build instructions.

![The Waypoint desktop window running on the Linux test host](validation/desktop.png)

## Install and remove

1. Download Waypoint-Setup-x64.exe. The installer and executables are unsigned. Check the setup hash against [the validation record](validation/SHA256SUMS.txt). If you cannot verify the source or Windows blocks installation, stop and review the warning.
2. Run Setup from your Windows account, select the optional desktop shortcut, and choose a dedicated empty folder. The default is `%LOCALAPPDATA%\Programs\Waypoint`. No Rust toolchain or browser engine download is needed for the packaged build.
3. Open Waypoint Browser in Start. Enter a website with Ctrl+L. Right-click a web link to prepare a download. Choose a fresh filename, as the app refuses to overwrite files. See [the controls](installer/Welcome.txt).
4. For removal, close all Waypoint windows and choose **Settings → Apps → Installed apps → Waypoint Browser → Uninstall**. The optional data removal checkbox deletes bookmarks, history, settings and the profile key for this account. Downloads remain. Reinstallation to the existing registered directory is supported by the installer script. To move the app, uninstall while keeping your profile first.

The application registers HTTP and HTTPS as supported protocols. Setup does not force a default change. Keep your normal browser as the default while testing. The current build cannot open local HTML files through Windows Explorer. The uninstall command and browser capabilities are per user. Setup uses a 32-bit NSIS launcher to install the three 64-bit Rust executables.

## How the components connect

| Source project | Role in this build |
|---|---|
| browser-loader-hybrid | Main requests, cookies for top-level loads, asset fetching, first-party script preloads and user-initiated file downloads. The original mixed TLS provider includes AWS-LC. |
| browser-dom-v2 | Parse and serialize the HTML displayed by the shell, extract the title and identify embedded style and script elements. |
| browser-css-v3 | Compute the root and body background from inline style blocks. The layout engine's Stylo integration handles the full tree and linked styles. |
| browser-text | Shape and rasterize tab titles with an embedded subset of the supplied fonts. Page text uses the layout engine's Parley integration. |
| browser-image | A separate image worker decodes images to a bounded first frame. Its results are returned to the page painter as PNG. |
| browser-layout | Use the supplied Blitz, Stylo, Taffy and Parley patches, plus the component's container, anchor and sticky layout passes on the live tab document. |
| browser-paint | Paint the canvas and rasterize the Blitz display list using the desktop Vello CPU adapter. |
| browser-compositor | Composite the premultiplied viewport over its canvas and produce tab-label masks using layer and tile planning. The window itself uses egui and OpenGL. |
| browser-shell | Native desktop UI, tab navigation, history, zoom, shortcuts, bookmarks, settings and download controls. |
| browser-js | Supplied Boa-based JavaScript engine with the runtime's web module provider and parser fix. |
| browser-runtime | A broker and restricted renderer per scripted document. Apply changed HTML snapshots, bounded timer updates and supported clicks without rerunning the page. |
| browser-storage | Host-only encrypted profile for history, bookmarks and preferences. Windows DPAPI protects the profile key. Private windows use memory-only storage. |

The two root builds are `components/browser-shell` and `components/browser-runtime`. The latter directly depends on `components/browser-js`. The runtime's redundant engine directory is omitted. The shell builds the image worker alongside the windowed application. Separating these graphs lets layout use ICU 2.4 and the JS worker use ICU 2.3. The shell disables storage's optional Boa binding. Standalone capabilities such as the complete storage test interface and the standalone GPU demos are not all exposed through the desktop UI.

## Source build

Builds from this checkout include `Waypoint-LICENSE.txt` with the application and its third-party notices. The checksums in `validation` describe the earlier packaged preview. They will differ for a new build.

Open this directory in RSCode. Use a short extraction path such as `C:\src\Waypoint`. The absolute path to a nested vendored crate can otherwise exceed local Windows path limits. There is no need to rebuild to use the provided installer.

For a native source build, use 64-bit Developer PowerShell with a current stable Rust toolchain, Visual Studio C++ build tools, Windows SDK including rc.exe, CMake, NASM and NSIS 3 with Modern UI 2. Cargo requires access to crates.io on the first build. Run `.\Build.ps1` from the source root. Use `.\Build.ps1 -AppOnly` to build the dist folder without setup. The script keeps the two target directories separate and includes the workers when running the desktop tests. Native MSVC and the PowerShell scripts remain unverified. The delivered binaries were cross-compiled for x86_64-pc-windows-gnu. The supplied installer artwork is already generated. Its Rust source is in installer/art.rs.

For a Linux development build with X11, OpenGL and Fontconfig, run the following from the source root.

```sh
export CARGO_TARGET_DIR="$PWD/build/runtime"
cargo build --locked --manifest-path components/browser-runtime/Cargo.toml
export CARGO_TARGET_DIR="$PWD/build/shell"
cargo build --locked --manifest-path components/browser-shell/Cargo.toml
cp build/runtime/debug/waypoint-runtime build/shell/debug/
cargo test --locked --manifest-path components/browser-shell/Cargo.toml
build/shell/debug/waypoint --self-test
build/shell/debug/waypoint
```

See [the checks and limits](validation/RESULTS.md) before using the browser. Third-party license texts and notices are in installer/THIRD-PARTY.txt and the individual component folders. Prior test logs inside component subdirectories refer to the old standalone releases. No old standalone executable is shipped in the installer or this source archive.
