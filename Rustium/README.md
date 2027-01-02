# Rustium 0.7.0

**[Release 0.7.0](https://github.com/pramit-maity/Rustium/releases/tag/0.7.0)** · [Windows setup](https://github.com/pramit-maity/Rustium/releases/download/0.7.0/Rustium-0.7.0-Setup-x64.exe) · [Linux package](https://github.com/pramit-maity/Rustium/releases/download/0.7.0/Rustium-0.7.0-amd64.deb) · [Source](https://github.com/pramit-maity/Rustium/releases/download/0.7.0/Rustium-0.7.0-source.zip)

The Rustium host API exposes media sources, requests and decoded packets for direct H.264 MP4 and supported audio files. The embedding guide shows how an application can present the frames and audio.

[Embedding guide](EMBEDDING.md) · [Engine API](../components/browser-shell/src/rustium.rs) · [Waypoint 0.8.0](https://github.com/pramit-maity/waypoint-browser/tree/0.8.0) · [License](LICENSE) · [Compatibility](../LOCAL-PREVIEW.md)

## Try the engine

Keep the source tree together. Run the [build and self-test commands](EMBEDDING.md) from its root. With the prebuilt tools, run `rustium-shot --self-test` or `rustium-shot waypoint://start/guide guide.png`. Choose a new PNG filename. Keep the worker programs alongside the host.

## Why Rust

A tab owns its view and pending work. Rust checks when borrowed data can be used, so a host cannot keep borrowing a frame through an invalidated view. Worker boundaries separate decoding and script execution from UI code. These checks complement testing and sandboxing.

A file must be directly accessible, at most 48 MiB and ten minutes. Adaptive streaming, DRM and YouTube watch playback remain unsupported. Google Search and Reddit can stop at verification. A public login page or a list of links does not establish full social app support. This package provides the headless host and library. Waypoint supplies the interactive desktop interface. The earlier reference GUI remains available in 0.5.0.

Inspection, local evaluation, testing and contributions are welcome. [Request permission](https://github.com/pramit-maity/Rustium/issues/new?title=Permission%20request) for other uses under the [Rustium terms](LICENSE). Waypoint material keeps its [own license](../LICENSE). See [third-party notices](../installer/THIRD-PARTY.txt) and [dependency notices](../installer/COMPATIBILITY-NOTICES.txt).
