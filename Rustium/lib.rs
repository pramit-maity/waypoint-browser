//! Public Rustium 0.7.0 host API. Both hosts link the same engine implementation.
#![forbid(unsafe_code)]
pub use browser_shell::{
    Result, bridge, checks, demo, filter, live, media, nav, net, page, playback, reader,
    rustium::*,
};
pub use url::Url;
pub use waypoint_storage as storage;
pub const VERSION: &str = env!("CARGO_PKG_VERSION");
