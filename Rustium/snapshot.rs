//! A minimal Rustium host that renders a URL without a window.
#![forbid(unsafe_code)]
use image::{ImageEncoder, codecs::png::PngEncoder};
use rustium::{Engine, Result, nav::HOME};
use std::{fs::File, time::Duration};

fn run() -> Result<()> {
    let args: Vec<_> = std::env::args().skip(1).collect();
    let (address, path) = match args.as_slice() {
        [] => (HOME, "rustium.png"),
        [arg] if arg == "--self-test" => {
            rustium::checks::run()?;
            println!("PASS engine checks");
            return Ok(());
        }
        [arg] if arg == "--with-runtime" => {
            rustium::checks::installed()?;
            println!("PASS engine, runtime and private storage checks");
            return Ok(());
        }
        [address, path] => (address.as_str(), path.as_str()),
        _ => {
            return Err(
                "Usage: rustium-shot [URL OUTPUT.png | --self-test | --with-runtime]".into(),
            );
        }
    };
    let engine = Engine::default();
    let mut view = engine.view([1152, 720])?;
    view.navigate(address)?;
    view.settle(Duration::from_secs(60))?;
    let mut frame = view.frame()?;
    // Flatten premultiplied pixels onto a white background for the PNG.
    for p in frame.rgba.chunks_exact_mut(4) {
        let bg = 255 - p[3];
        for value in &mut p[..3] {
            *value = value.saturating_add(bg);
        }
        p[3] = 255;
    }
    let file = File::create_new(path).map_err(|e| format!("{path}: {e}"))?;
    PngEncoder::new(file)
        .write_image(
            &frame.rgba,
            frame.size[0],
            frame.size[1],
            image::ExtendedColorType::Rgba8,
        )
        .map_err(|e| e.to_string())?;
    println!(
        "{}",
        serde_json::json!({"title":view.title(),"url":view.url().map(|u|u.as_str()),"image":path,"size":frame.size,"failures":view.page().map(|p|p.stats.failed())})
    );
    Ok(())
}
fn main() -> Result<()> {
    std::thread::Builder::new()
        .name("rustium-shot".into())
        .stack_size(24 << 20)
        .spawn(run)
        .map_err(|e| e.to_string())?
        .join()
        .map_err(|_| "Rendering thread failed")?
}
