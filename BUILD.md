# Waypoint Browser 0.8.0

[Test the preview](LOCAL-PREVIEW.md) · [Use Waypoint](GPUI.md)

## Source build

Use the full project. The desktop crate depends on sibling components. Keep the directory layout and lockfiles. Cargo builds the browser, script worker, image worker and media worker. Keep these four binaries together.

### Windows 11 x64

Use a short checkout path such as `C:\src\Waypoint`. Install a current stable Rust MSVC toolchain, Visual Studio C++ Build Tools, Windows SDK, CMake and NASM. Use x64 Developer PowerShell. For the installer, add NSIS 3 with Modern UI 2.

```powershell
.\Build.ps1 -AppOnly
.\dist\waypoint.exe
```

Run `.\Build.ps1` without the switch to create `Waypoint-Setup-x64.exe`. The installed app uses the current account. Setup does not change your default browser.

### Linux x86-64

Build on a Debian 13 or comparable x86-64 system with glibc 2.39 or newer, X11 or XWayland and Vulkan drivers. Install a current Rust toolchain, GCC, CMake, NASM, Perl, pkg-config, ImageMagick, dpkg-dev, and the development packages for Fontconfig, libxcb, xkbcommon, xkbcommon-x11, and libX11.

```sh
export CARGO_TARGET_DIR="$PWD/build/linux"
shell=components/browser-shell
cargo build --locked --manifest-path components/browser-runtime/Cargo.toml --release --bin waypoint-runtime
cargo build --locked --manifest-path "$shell/Cargo.toml" --bins -j 3
cp "$CARGO_TARGET_DIR/release/waypoint-runtime" "$CARGO_TARGET_DIR/debug/"
cargo test --locked --manifest-path "$shell/Cargo.toml" -j 3
"$CARGO_TARGET_DIR/debug/waypoint" --self-test
bash installer/build-gpui-deb.sh "$CARGO_TARGET_DIR/debug" dist
```

The downloadable Linux binaries use the development profile with symbols stripped. Windows x64 packages are cross-compiled using the GNU toolchain and reduced optimization. Local release builds can differ in size and speed.

## How the components connect

The browser shell owns the GPUI window, tabs and private profile. Rustium handles regular page requests, layout and painting. The shell passes work to the image, media and script workers. No site receives a native messaging bridge. The CLI inspection and snapshot commands continue to use Rustium.

[Components and versions](COMPONENTS.json) · [Release notes](RELEASE-0.8.0.md) · [Contributions](CONTRIBUTING.md)
