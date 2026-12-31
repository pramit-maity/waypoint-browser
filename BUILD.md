# Waypoint Browser 0.6.0

[Install or remove the desktop packages](RELEASE-0.6.0.md) · [Use Waypoint](GPUI.md)

## Source build

Use the full project. The desktop crate depends on sibling components. Keep the directory layout and lockfiles. Cargo builds the three original binaries and a separate platform view helper.

### Windows 11 x64

Use a short checkout path such as `C:\src\Waypoint`. Install a current stable Rust MSVC toolchain, Visual Studio C++ Build Tools, Windows SDK, CMake and NASM. Use x64 Developer PowerShell. For the installer, add NSIS 3 with Modern UI 2.

```powershell
.\Build.ps1 -AppOnly
.\dist\waypoint.exe
```

Run `.\Build.ps1` without the switch to create `Waypoint-Setup-x64.exe`. The installed app uses the current account. The WebView2 loader is copied from the locked crate. The runtime is supplied separately by Microsoft. Setup does not change your default browser.

### Linux x86-64

Build on a Debian 13 or comparable x86-64 system with glibc 2.39 or newer, X11 or XWayland and Vulkan drivers. Install a current Rust toolchain, GCC, CMake, NASM, Perl, pkg-config, ImageMagick, dpkg-dev, and the development packages for Fontconfig, libxcb, xkbcommon, xkbcommon-x11, libX11, GTK 3 and WebKitGTK 4.1.

```sh
export CARGO_TARGET_DIR="$PWD/build/linux"
shell=components/browser-shell
cargo build --locked --manifest-path components/browser-runtime/Cargo.toml --release --bin waypoint-runtime
cargo build --locked --manifest-path "$shell/Cargo.toml" --bins -j 3
cargo build --locked --manifest-path "$shell/site-view/Cargo.toml" --release
cp "$CARGO_TARGET_DIR/release/waypoint-runtime" "$CARGO_TARGET_DIR/release/waypoint-web" "$CARGO_TARGET_DIR/debug/"
cargo test --locked --manifest-path "$shell/Cargo.toml" -j 3
cargo test --locked --manifest-path "$shell/site-view/Cargo.toml"
"$CARGO_TARGET_DIR/debug/waypoint" --self-test
bash installer/build-gpui-deb.sh "$CARGO_TARGET_DIR/debug" dist
```

The Linux preview uses the development profile for the shell and image worker with symbols stripped during packaging. The runtime and site helper use release builds. Leave all four executables together.

## How the components connect

The browser shell owns the GPUI window, tabs and private profile. Rustium handles regular page requests, layout and painting. The shell passes work to the image and script workers. For the three supported site families the desktop creates a separate worker connected by inherited pipes. No site receives a native messaging bridge. The CLI inspection and snapshot commands continue to use Rustium.

[Components and versions](COMPONENTS.json) · [Release notes](RELEASE-0.6.0.md) · [Contributions](CONTRIBUTING.md)
