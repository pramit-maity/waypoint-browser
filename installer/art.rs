//! Generate the multi-resolution application icon and the setup artwork.
use std::fs::write;
type Color = [u8; 4];
fn mix(a: Color, b: Color, t: f64) -> Color {
    std::array::from_fn(|i| (a[i] as f64 * (1. - t) + b[i] as f64 * t).round() as u8)
}
const DARK: Color = [12, 47, 54, 255];
const MINT: Color = [137, 238, 201, 255];
fn mark(x: f64, y: f64, icon: bool) -> Color {
    let r = x.hypot(y);
    if icon && (x.abs() - 0.52).max(0.).hypot((y.abs() - 0.52).max(0.)) > 0.47 {
        return [0; 4];
    }
    if (r - 0.727).abs() < 0.059 {
        return MINT;
    }
    let (u, v) = ((x - y) * 0.707, (x + y) * 0.707);
    if u.abs() / 0.55 + v.abs() / 0.183 < 1.0 {
        return if u > 0. { [255, 240, 180, 255] } else { MINT };
    }
    mix(DARK, [15, 93, 88, 255], 0.42 - 0.3 * y)
}
fn sample(x: usize, y: usize, sz: usize) -> Color {
    let mut sums = [0u32; 4];
    for i in 0..4 {
        for j in 0..4 {
            let pos = |a: usize, b: usize| ((4 * a + b) as f64 + 0.5) / (2 * sz) as f64 - 1.;
            let c = mark(pos(x, i), pos(y, j), true);
            for k in 0..4 {
                sums[k] += c[k] as u32
            }
        }
    }
    let mut rgb = sums.map(|v| (v / 16) as u8);
    if sums[3] > 0 {
        for k in 0..3 {
            rgb[k] = (sums[k] * 255 / sums[3]) as u8
        }
    }
    rgb
}
fn wizard(x: usize, y: usize) -> Color {
    let (u, v) = (x as f64, y as f64);
    let mut c = mix(DARK, [122, 212, 186, 255], (v / 245.).powf(1.8).min(1.));
    if (u - 119.).hypot(v - 200.) < 25. {
        c = [255, 241, 181, 255]
    }
    for (i, (base, color)) in [
        (230., [64, 140, 139, 255]),
        (252., [30, 99, 104, 255]),
        (281., [14, 70, 76, 255]),
        (303., DARK),
    ]
    .into_iter()
    .enumerate()
    {
        let f = u * 0.036 + i as f64 * 1.93;
        if v > base + 21. * f.sin() + 9. * (f * 2.6 + 3.5).cos() {
            c = color
        }
    }
    if (u - 82.).hypot(v - 74.) < 47. {
        c = mark((u - 82.) / 47., (v - 74.) / 47., false)
    }
    c
}
fn n(b: &mut Vec<u8>, v: usize) {
    b.extend((v as u32).to_le_bytes())
}
fn header(b: &mut Vec<u8>, w: usize, h: usize, d: u8, len: usize) {
    n(b, 40);
    n(b, w);
    n(b, h);
    b.extend([1, 0, d, 0]);
    n(b, 0);
    n(b, len);
    b.extend([0; 16]);
}
fn main() {
    let sizes = [16usize, 24, 32, 48, 64, 128, 256];
    let mut ico = vec![0, 0, 1, 0, sizes.len() as u8, 0];
    let mut blocks = vec![];
    for s in sizes {
        let mut pix = vec![];
        let mut rgba = vec![];
        let mask = s * s.div_ceil(32) * 4;
        header(&mut pix, s, s * 2, 32, s * s * 4 + mask);
        for y in 0..s {
            for x in 0..s {
                rgba.extend(sample(x, y, s));
                let [r, g, b, a] = sample(x, s - 1 - y, s);
                pix.extend([b, g, r, a]);
            }
        }
        if s == 64 {
            write("icon.rgba", rgba).unwrap()
        }
        pix.resize(pix.len() + mask, 0);
        ico.extend([s as u8, s as u8, 0, 0, 1, 0, 32, 0]);
        n(&mut ico, pix.len());
        n(&mut ico, 6 + sizes.len() * 16 + blocks.len());
        blocks.extend(pix)
    }
    ico.extend(blocks);
    write("waypoint.ico", ico).unwrap();
    let mut bmp = vec![66, 77];
    let stride = 492;
    n(&mut bmp, 54 + stride * 314);
    n(&mut bmp, 0);
    n(&mut bmp, 54);
    header(&mut bmp, 164, 314, 24, stride * 314);
    for y in (0..314).rev() {
        for x in 0..164 {
            let [r, g, b, _] = wizard(x, y);
            bmp.extend([b, g, r])
        }
    }
    write("welcome.bmp", bmp).unwrap();
}
