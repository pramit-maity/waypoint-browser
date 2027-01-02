# Waypoint 0.8.0 and Rustium 0.7.0

The preview is suitable for public test pages. Isolation is incomplete. Keep accounts, passwords and payments in your regular browser.

## Play a clip

1. Close all Waypoint windows. The unsigned Windows setup installs for your account and replaces the previous Waypoint installation. It shares the profile. Back it up before testing. On Debian or Ubuntu, see [the Linux instructions](GPUI.md#run-on-linux).
2. Paste [MDN’s flower MP4](https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4) into the address bar. Press Enter, then choose **Play**. This sample has a silent soundtrack.
3. On a page with several supported sources, use the media bar to choose a file. Check its host before playing it. Closing the player returns to the page. Switching tabs stops playback.

| Control | Action |
| --- | --- |
| Space or K | Pause or resume |
| Click the timeline | Seek to a position |
| Left or right | Move 10 seconds |
| Up or down | Adjust volume |
| M | Toggle mute |
| Rate button | Cycle between 0.5× and 2×. Pitch changes with speed. |
| Loop | Repeat the clip |
| F or F11 | Toggle fullscreen |
| Escape | Close the player |

[Settings](validation/settings-0.7.0.png) include global playback permission, initial mute, site mute and site playback blocks. Site rules apply to the active page origin. Settings also include page image loading, upgrading public HTTP navigations to HTTPS and clearing the in-memory HTTP cache. The menu includes duplicate tab and fullscreen.

## What the player supports

The Rust code recognizes video and audio tags, source children, selected metadata and direct file links. The host checks permitted destinations, downloads a file on user request, and sends bytes to a separate decoder process. The player presents the video in the tab and sends audio to the operating system. It does not load WebKitGTK, WebView2 or an external media player.

| Area | Current behavior |
| --- | --- |
| Video | Progressive H.264 MP4, 8-bit 4:2:0. Input up to 1080p, display frames up to 1280 × 720. |
| Audio | AAC-LC in MP4, MP3, PCM WAV, FLAC and Ogg Vorbis. Mono or stereo, 8 to 48 kHz. |
| Delivery | A complete file, up to 48 MiB and ten minutes. A decoded audio track is buffered in memory. Long clips and seeking can take time. |
| Browser APIs | Media element types, selected reflected properties and basic codec checks. Script-initiated playback is denied. The tab player has its own controls. |
| Unsupported | Full HTML media event integration, in-page playback controlled by script, live streaming, HLS, DASH, Media Source Extensions, encrypted media, WebRTC calls and DRM. |
| Desktop | GPUI and Rust code use Windows audio APIs or PulseAudio on Linux. Linux also needs a working Vulkan driver and X11 or XWayland. The project has platform and native dependencies. |

## Verification

The measurements below describe the original development snapshot before release numbering.

Two consecutive runs of the Linux suite each passed **110 browser tests and 48 runtime tests**. These are project tests, not a measurement of Chromium compatibility. A generated two-second [test clip](components/browser-shell/tests/media/README.md) checks frame order, time seeking, changing pixel buffers and non-silent audio in the built worker. Browser and runtime self-tests also passed.

A separate 14-second H.264/AAC test produced 336 frames. Seeking to ten seconds returned 96 frames. Screenshots in the Linux desktop stayed identical during pause and changed after resume. A recording at a virtual PulseAudio output confirmed a test tone during playback, silence on pause, a returning signal on resume and silence on mute. The live MDN sample decoded 150 frames. The capture below is from the Linux app.

![Rustium playing the MDN flower clip in Waypoint](validation/media-0.7.0.png)

### Public website checks

| Site | Observed behavior on this network |
| --- | --- |
| Google | The homepage rendered. A search for “rust programming” stopped at a JavaScript check. |
| Reddit | The homepage and r/rust stopped at verification. No posts appeared. |
| YouTube | Search yielded public links. The tested watch page had no usable direct MP4. Playback was unavailable. |
| Facebook | The public login page rendered. No authenticated testing. |
| Instagram | No usable public feed appeared. |
| Wikipedia | The Rust programming language article rendered with links. |

The Windows x64 application and workers were cross-compiled. The installer includes a per-user uninstaller under **Settings → Apps → Installed apps**. By default it retains profile data.

### Repeat the checks

See [BUILD.md](BUILD.md) for system prerequisites and the shared target directory. Build all workers first, then run the commands below with the same target directory. Network checks include the homepage feeds, wallpaper and icons.

```sh
cargo test --locked --manifest-path components/browser-shell/Cargo.toml --no-fail-fast -- --include-ignored
cargo test --locked --manifest-path components/browser-runtime/Cargo.toml --no-fail-fast
```

The [media discovery code](components/browser-shell/src/media.rs), [decoder](components/browser-shell/rustium-media/src/lib.rs), [worker protocol](components/browser-shell/src/playback.rs), [player](components/browser-shell/src/player.rs) and [audio output](components/browser-shell/src/audio.rs) are written in Rust. See [dependency notices](installer/COMPATIBILITY-NOTICES.txt) for the third-party packages. The codecs use rust_h264, mp4 and Symphonia. The investigation followed the [REA source and runtime guidance](https://github.com/morluto/rea) using the available project source, public page responses, tests and captures. No binary decompiler was used.
