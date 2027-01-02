//! Minimal external host. See EMBEDDING.md for the matching Cargo.toml.
use rustium::{Engine, Result};
use std::time::Duration;

fn run() -> Result<()> {
    let engine = Engine::default();
    let mut view = engine.view([960, 540])?;
    view.navigate("waypoint://start/guide")?;
    view.settle(Duration::from_secs(30))?;
    let frame = view.frame()?;
    assert_eq!(frame.rgba.len(), 960 * 540 * 4);
    println!(
        "{}  {} × {}  {} links",
        view.title().unwrap_or_default(),
        frame.size[0],
        frame.size[1],
        view.page().ok_or("No page")?.links().len()
    );
    Ok(())
}

fn main() -> Result<()> {
    std::thread::Builder::new()
        .stack_size(24 << 20)
        .spawn(run)
        .map_err(|e| e.to_string())?
        .join()
        .map_err(|_| "Host thread failed")?
}
