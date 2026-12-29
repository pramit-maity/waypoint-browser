# Waypoint 0.5.0 verification

29 December 2026. Linux x86-64 hosted the builds and runtime checks. The package targets Windows 11 x64. Rust and Cargo 1.100.1 were used with the GNU Windows target, MinGW-w64 and NSIS 3.11. The installer and programs are unsigned.

## What passed

| Check | First run | Second run |
|---|---|---|
| Merged shell test suite | 69 passed, 0 failed | 69 passed, 0 failed |
| Self-test with the two real worker programs | Passed | Passed |
| Runtime DOM, fetch, timers and sandbox checks | Passed | Passed |
| Example Domain | HTTP 200, no reported script errors | Same |
| IANA home | HTTP 200, all 8 requested assets delivered | Same |
| Rust home | HTTP 200, all 13 requested assets delivered | Same |

The test runs used one and four test threads. The 69 tests per run comprise one budget test, two profile tests, ten desktop integration checks, 44 regression tests and twelve asset tests. Each live URL returned identical screenshot hashes across both runs. IANA scripts were skipped under the conservative policy check. Asset counts are the renderer's own requests. Document script preloads have a separate path. These results do not measure general web compatibility. Full standalone component test suites were outside the merged test count.

The Linux graphical window was exercised in a fresh virtual display. The start illustration rendered, Ctrl+D changed the bookmark indicator, Ctrl+H and Ctrl+J opened their panels and Ctrl+T and Ctrl+W opened and closed a tab. In a separate loopback fixture, two real pointer clicks changed the window title from Initial to Count1 and Count2. No personal browser profile was used.

The Windows GUI, decoder, broker and shell test targets all cross-compiled. The installer compiled with warnings treated as errors. Its compressed archive passed 7-Zip integrity testing. That extractor also printed a BadCmd=13 subtype diagnostic while identifying the NSIS instruction stream, so the container was checked independently. Direct decompression verified both installer and reconstructed uninstaller CRCs, the expected setup and removal strings, and the three executables and two text files byte-for-byte against staging. This verifies packaging only. A runtime check under Wine failed during Wine initialization. No native Windows desktop, shortcut creation, file picker, registration, DPAPI, removal or upgrade was tested. The optional Check-Installed.ps1 script checks an installed copy on Windows without removing it.

## Scope and remaining work

- This is a development preview for public test pages. Avoid credentials, sensitive data and transactions. The restricted JS worker and separate decoder have limited isolation. Layout, CSS and UI share a process. There is no full browser sandbox, site isolation, comprehensive permissions system or independent security audit.
- A per-document JS process sends snapshots to the layout engine. Timers run for a bounded number of ticks. Click delivery covers simple IDs and a single button, with normal link navigation handled by the shell. DOM changes can cause a relayout and resource reload. Full keyboard editing, forms, complex pointer events, navigation lifecycles, media, extensions and many Web APIs remain incomplete.
- JavaScript is enabled for eligible new HTML documents. Detected content-security policies conservatively disable automatic script execution. This is not full CSP or integrity enforcement. Up to 12 same-origin script entries can be preloaded. The runtime retains its own broker for fetch, sockets and further imports. Network state and caches are not fully shared across brokers. Site login and storage behavior can differ substantially from other browsers.
- The encrypted desktop profile saves bookmarks, recent addresses and settings. It does not expose the whole IndexedDB, storage, worker or filesystem API suite to loaded sites. The profile uses DPAPI for the device key on Windows. The Linux development build uses a file with restricted permissions. If the profile is locked by another instance or unavailable, a temporary window displays a notice.
- The window uses CPU document painting and an SDR path. Animated images are displayed as a first frame. Standalone HDR, advanced animation and full GPU/3D pipelines are not exposed as complete web features. The client uses an English UI. Downloads are manual, limited to 256 MiB and do not provide malware scanning or full Windows download reputation integration.
- The per-user installer registers HTTP and HTTPS support. It does not change existing user defaults, install a background service or include an auto-updater.

The original projects' individual notices and demos are included for review. The combined desktop project is the integration target. Build commands and directory layout are in the root README.
