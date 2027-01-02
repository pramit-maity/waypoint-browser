# Waypoint 0.7.0 and Rustium 0.6.0

Based on [Waypoint 0.6.0](https://github.com/pramit-maity/waypoint-browser/tree/567706081c9addf8e94f2cc36c72ec1e4ecf55b4). Browser isolation is incomplete. Keep passwords, payments and personal data in your regular browser.

## Try the preview

Close all Waypoint windows first. The Windows x64 setup is unsigned and updates the existing per-user installation. It reuses your profile. Back up the profile before testing. Remove the app from **Settings → Apps → Installed apps**. Leave the profile removal option unchecked to keep your data. Linux users can install the amd64 package with the commands in [GPUI.md](GPUI.md). Both packages contain development builds. Performance can vary.

Open a new tab and choose **Science**. Click refresh, then switch to **India**. Click a story to visit its publisher. To test YouTube, press **Ctrl+L**, type `yt rust programming` and press Enter. You can also try `g rust programming` or `r rust` to check how the search providers respond on your network.

## What changed

- [News](components/browser-shell/src/news.rs) mixes independent RSS sources. World and Technology use The Hindu, The Indian Express and BBC. Science uses dedicated feeds from The Hindu, The Times of India and The Indian Express. India uses The Hindu, The Indian Express and NDTV. The mix depends on which feeds return valid, recent stories.
- Science checks the article section and title. The filter may miss relevant stories. The reader rejects duplicates, unexpected destinations and items older than 14 days.
- The active home page checks for updates every five minutes. Manual refresh asks for a fresh response. When publishers have no new stories, it can rotate through the existing set. A changed card alone does not indicate a new publication. A failed refresh indicates that saved stories are being shown.
- GPUI sends navigation to Rustium on both systems. This build drops the WebKitGTK and WebView2 helper. The [runtime](components/browser-runtime/src/policy.rs) and shell check script permissions before running supported startup scripts. The runtime supports a limited set of cookie and same-origin navigation operations. JavaScript, browser APIs and content security policy support remain incomplete.
- [Reading view](components/browser-shell/src/reader.rs) uses the public content in a response, including embedded video listings. An explanatory screen replaces an empty shell when the site requires verification or provides no usable content. The browser does not automatically forward queries to another provider.

## Live checks on Linux

These observations come from anonymous requests on one network. Responses can vary. An HTTP success code alone did not count as a usable page.

| Page | What appeared |
| --- | --- |
| Google homepage | The page rendered with 20 links. |
| Google Search | The JavaScript check blocked results for “rust programming”. |
| Reddit home and r/rust | Verification prevented posts from loading. |
| YouTube search | The “rust programming” query returned 14 links in one reading view check. No playback. The homepage provided no listings. |
| Facebook | Public login page only. No account tests. |
| Instagram | No public posts returned. |

Sample responses exercise Google result links, Reddit post markup and public metadata in automated tests. Those checks do not establish live compatibility. This build cannot run the complete interactive versions of these sites.

### Captures from the running Linux app

[Science](validation/local-science.png) · [After refresh](validation/local-refresh.png) · [India](validation/local-india.png) · [YouTube search](validation/local-youtube.png)

![YouTube search in Rustium reading view](validation/local-youtube.png)

## Verification

The measurements below describe the original development snapshot before release numbering.

The Linux run passed 100 shell tests and 46 runtime tests. The shell run includes network checks for news, wallpaper and icons. The desktop and runtime self-tests also passed. Windows x64 binaries were cross-compiled. The Windows launch, install and uninstall flows remain unconfirmed because Wine failed during initialization.

Run these checks from the extracted source root with Rust and the required system libraries available. The live tests require internet access.

```sh
cargo build --locked --manifest-path components/browser-runtime/Cargo.toml --bin waypoint-runtime
cargo build --locked --manifest-path components/browser-shell/Cargo.toml --bins
cargo test --locked --manifest-path components/browser-shell/Cargo.toml --no-fail-fast -- --include-ignored
cargo test --locked --manifest-path components/browser-runtime/Cargo.toml --no-fail-fast
```

## Implementation references

The investigation compared public responses with the content Rustium rendered. Useful references included [REA](https://github.com/morluto/rea/tree/ec47190da03da0f7022cb23c2f8bcf3c95c120a9), [Mozilla Readability](https://github.com/mozilla/readability), [feed-rs](https://github.com/feed-rs/feed-rs/tree/ac72f22edfb660f042766109be86d7e628a03269) and [Boa](https://github.com/boa-dev/boa). The source includes the project licenses and third-party notices.
