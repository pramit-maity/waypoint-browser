# Embedding Rustium 0.7.0

Run these commands in the **extracted source root** on Linux. Use the [build prerequisites](../BUILD.md). The shared target directory puts the workers next to the test host. Use public test pages only.

```sh
export CARGO_TARGET_DIR="$PWD/build/engine"
cargo build --locked --manifest-path components/browser-runtime/Cargo.toml --bin waypoint-runtime
cargo build --locked --manifest-path components/browser-shell/Cargo.toml --bins
cargo build --locked --manifest-path Rustium/Cargo.toml --bin rustium-shot
cargo run --locked --manifest-path Rustium/Cargo.toml --example embed
"$CARGO_TARGET_DIR/debug/rustium-shot" --self-test
"$CARGO_TARGET_DIR/debug/rustium-shot" --with-runtime
"$CARGO_TARGET_DIR/debug/rustium-shot" waypoint://start/guide guide.png
```

For a Windows Developer PowerShell build, set `$env:CARGO_TARGET_DIR = "$PWD\build\engine"` and use the same Cargo commands. Run the resulting `rustium-shot.exe` from the debug folder. The PNG target must be a new file.

## Integrate a view

Start with [example.rs](example.rs). A host app can use the `rustium` path dependency. Cargo reads patches from the top-level manifest, so include the local layout and renderer patches from [Cargo.toml](Cargo.toml) with paths relative to your project. The shared browser crate still includes GPUI build dependencies. The embed example runs without a window.

Create one engine for each session and one view per tab. The default engine has scripting disabled. For scripted pages use `Engine::new(true)` with the matching runtime worker. Call `navigate` and poll `WebView::poll` on the view thread. Use `settle` only in a blocking host. Render the premultiplied RGBA frame from `view.frame()`.

## Play media in a custom host

1. Inspect `view.page().media` after a successful load, using the optional page only when present. Display the host to the user. Keep query parameters private.
2. After the user selects a source, call `view.media_request(index)` on the view thread. Execute its returned closure on a worker thread. Discard results if the active navigation changes.
3. Pass the returned bytes to `rustium::playback::Pipe::open(std::sync::Arc::new(bytes), 0)`. The second argument is the desired position in milliseconds. Keep the matching `waypoint-media` executable beside the host.
4. Read `Packet::Ready` for duration, sample rate and interleaved stereo PCM. Schedule `Packet::Frame` in timestamp order. Its pixels are BGRA8. The host controls presentation and audio output. Handle `Packet::End` and `Packet::Error`. Drop the pipe on close.
5. See the [Waypoint player](../components/browser-shell/src/player.rs) and [audio sink](../components/browser-shell/src/audio.rs) for a complete host implementation. The [playback limits](../LOCAL-PREVIEW.md) apply to other hosts as well.

The Linux reference run passed both self-tests. The embedded host rendered the offline guide at 960 × 540 with four links.
