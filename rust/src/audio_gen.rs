use std::f32::consts::PI;
use std::fs::File;
use std::io::{BufWriter, Write};
use std::path::Path;

struct Rng(u64);

impl Rng {
    fn next_u32(&mut self) -> u32 {
        self.0 = self.0.wrapping_mul(6364136223846793005).wrapping_add(1442695040888963407);
        (self.0 >> 32) as u32
    }

    fn next_f32(&mut self) -> f32 {
        (self.next_u32() as f32) / (u32::MAX as f32) * 2.0 - 1.0
    }

    fn next_unit(&mut self) -> f32 {
        (self.next_u32() as f32) / (u32::MAX as f32)
    }
}

fn write_wav(path: &Path, sample_rate: u32, samples: &[f32]) -> std::io::Result<()> {
    let file = File::create(path)?;
    let mut w = BufWriter::new(file);
    let data_bytes = (samples.len() * 2) as u32;
    let riff_size = 36 + data_bytes;

    w.write_all(b"RIFF")?;
    w.write_all(&riff_size.to_le_bytes())?;
    w.write_all(b"WAVE")?;
    w.write_all(b"fmt ")?;
    w.write_all(&16u32.to_le_bytes())?;
    w.write_all(&1u16.to_le_bytes())?;
    w.write_all(&1u16.to_le_bytes())?;
    w.write_all(&sample_rate.to_le_bytes())?;
    w.write_all(&(sample_rate * 2).to_le_bytes())?;
    w.write_all(&2u16.to_le_bytes())?;
    w.write_all(&16u16.to_le_bytes())?;
    w.write_all(b"data")?;
    w.write_all(&data_bytes.to_le_bytes())?;

    for &s in samples {
        let clamped = s.clamp(-0.98, 0.98);
        let pcm = (clamped * 32767.0) as i16;
        w.write_all(&pcm.to_le_bytes())?;
    }
    w.flush()
}

fn make_loop_seamless(buf: &mut [f32], crossfade_samples: usize) {
    let n = buf.len();
    let cf = crossfade_samples.min(n / 4);
    for i in 0..cf {
        let t = (i as f32) / (cf as f32);
        let fade_in = (t * PI * 0.5).sin();
        let fade_out = ((1.0 - t) * PI * 0.5).sin();
        let tail = buf[n - cf + i];
        let head = buf[i];
        buf[i] = head * fade_in + tail * fade_out;
    }
}

fn normalize_rms(buf: &mut [f32], target_rms: f32) {
    if buf.is_empty() {
        return;
    }
    let mean_sq = buf.iter().map(|&s| s * s).sum::<f32>() / (buf.len() as f32);
    let rms = mean_sq.sqrt();
    if rms > 1e-6 {
        let gain = target_rms / rms;
        for s in buf.iter_mut() {
            *s = (*s * gain).clamp(-0.92, 0.92);
        }
    }
}

fn gen_rain(sr: u32, secs: usize) -> Vec<f32> {
    let total = sr as usize * secs;
    let mut rng = Rng(0x9E3779B97F4A7C15);
    let mut buf = vec![0.0f32; total];
    let mut lp1 = 0.0f32;
    let mut lp2 = 0.0f32;
    let mut drop_env = 0.0f32;
    let mut drop_lp = 0.0f32;

    for (i, out) in buf.iter_mut().enumerate() {
        let white = rng.next_f32();
        lp1 = lp1 * 0.84 + white * 0.16;
        lp2 = lp2 * 0.94 + lp1 * 0.06;
        let pattering = (lp1 - lp2) * 1.55 + lp2 * 0.65;

        if drop_env < 0.004 && rng.next_unit() < 0.0022 {
            drop_env = 0.22 + rng.next_unit() * 0.18;
        }
        let drop_sig = if drop_env > 0.002 {
            drop_lp = drop_lp * 0.65 + rng.next_f32() * 0.35;
            drop_env *= 0.988;
            drop_lp * drop_env
        } else {
            0.0
        };

        let swell = 0.90 + 0.10 * ((2.0 * PI * (i as f32) / (total as f32)).sin());
        *out = (pattering * 0.60 + drop_sig * 0.55) * swell;
    }
    let cf = sr as usize / 2;
    make_loop_seamless(&mut buf, cf);
    buf.truncate(total - cf);
    normalize_rms(&mut buf, 0.14);
    buf
}

fn gen_brown_noise(sr: u32, secs: usize) -> Vec<f32> {
    let total = sr as usize * secs;
    let mut rng = Rng(0xA1B2C3D4E5F60718);
    let mut buf = vec![0.0f32; total];
    let mut acc = 0.0f32;
    for (i, out) in buf.iter_mut().enumerate() {
        acc = (acc * 0.992) + rng.next_f32() * 0.045;
        let breath = 0.92 + 0.08 * (2.0 * PI * (i as f32) / (total as f32)).sin();
        *out = (acc * 1.4).clamp(-0.85, 0.85) * breath;
    }
    let cf = sr as usize / 2;
    make_loop_seamless(&mut buf, cf);
    buf.truncate(total - cf);
    normalize_rms(&mut buf, 0.15);
    buf
}

fn gen_forest(sr: u32, secs: usize) -> Vec<f32> {
    let total = sr as usize * secs;
    let mut rng = Rng(0x55AA33CC11997733);
    let mut buf = vec![0.0f32; total];
    let mut lp_fast = 0.0f32;
    let mut lp_slow = 0.0f32;
    let mut chirp_env = 0.0f32;
    let mut chirp_phase = 0.0f32;
    let mut chirp_f0 = 2400.0f32;
    let mut chirp_age = 0.0f32;

    for (i, out) in buf.iter_mut().enumerate() {
        let white = rng.next_f32();
        lp_fast = lp_fast * 0.82 + white * 0.18;
        lp_slow = lp_slow * 0.97 + lp_fast * 0.03;
        let leaf_rustle = (lp_fast - lp_slow) * 1.3 + lp_slow * 0.45;
        let wind_mod = 0.55 + 0.45 * (2.0 * PI * 2.0 * (i as f32) / (total as f32)).sin();

        if chirp_env < 0.001 && rng.next_unit() < 0.00035 {
            chirp_env = 0.24;
            chirp_f0 = 2200.0 + rng.next_unit() * 1200.0;
            chirp_age = 0.0;
            chirp_phase = 0.0;
        }
        let chirp = if chirp_env > 0.001 {
            chirp_age += 1.0 / (sr as f32);
            let freq = chirp_f0 + (chirp_age * 3800.0).sin() * 340.0;
            chirp_phase += 2.0 * PI * freq / (sr as f32);
            chirp_env *= 0.9988;
            chirp_phase.sin() * chirp_env
        } else {
            0.0
        };

        *out = leaf_rustle * wind_mod * 0.9 + chirp * 0.75;
    }
    let cf = sr as usize / 2;
    make_loop_seamless(&mut buf, cf);
    buf.truncate(total - cf);
    normalize_rms(&mut buf, 0.14);
    buf
}

fn gen_keyboard(sr: u32, secs: usize) -> Vec<f32> {
    let total = sr as usize * secs;
    let mut rng = Rng(0x1122334455667788);
    let mut buf = vec![0.0f32; total];
    let mut room = 0.0f32;
    let mut next_tap = (sr as usize) / 6;
    let mut click_env = 0.0f32;
    let mut thock_env = 0.0f32;
    let mut thock_f = 240.0f32;
    let mut thock_p = 0.0f32;
    let mut prev_white = 0.0f32;
    let mut upstroke_at = usize::MAX;
    let mut up_env = 0.0f32;

    for (i, out) in buf.iter_mut().enumerate() {
        let w = rng.next_f32();
        let hp = (w - prev_white) * 0.5;
        prev_white = w;
        room = room * 0.97 + w * 0.01;

        if i >= next_tap {
            click_env = 0.55 + rng.next_unit() * 0.25;
            thock_env = 0.45 + rng.next_unit() * 0.20;
            thock_f = 190.0 + rng.next_unit() * 120.0;
            thock_p = 0.0;
            upstroke_at = i + (sr as usize / 22);
            let pause_boost = if rng.next_unit() < 0.15 { 0.28 } else { 0.0 };
            let step = (sr as f32 * (0.09 + rng.next_unit() * 0.16 + pause_boost)) as usize;
            next_tap = i + step.max(1500);
        }

        if i == upstroke_at {
            up_env = 0.28;
        }

        let click = if click_env > 0.002 {
            click_env *= 0.945;
            (hp * 0.75 + w * 0.25) * click_env
        } else {
            0.0
        };
        let thock = if thock_env > 0.002 {
            thock_p += 2.0 * PI * thock_f / (sr as f32);
            thock_env *= 0.968;
            thock_p.sin() * thock_env
        } else {
            0.0
        };
        let up = if up_env > 0.002 {
            up_env *= 0.93;
            hp * up_env
        } else {
            0.0
        };

        *out = room + click + thock * 0.75 + up;
    }
    let cf = sr as usize / 3;
    make_loop_seamless(&mut buf, cf);
    buf.truncate(total - cf);
    normalize_rms(&mut buf, 0.13);
    buf
}

fn gen_cafe_whisk(sr: u32, secs: usize) -> Vec<f32> {
    let total = sr as usize * secs;
    let mut rng = Rng(0xCAFEBABE12345678);
    let mut buf = vec![0.0f32; total];
    let mut warm = 0.0f32;
    let mut lp_mid = 0.0f32;
    let mut lp_low = 0.0f32;
    let mut ceramic_p = 0.0f32;
    let mut ceramic_env = 0.0f32;

    for (i, out) in buf.iter_mut().enumerate() {
        let w = rng.next_f32();
        warm = warm * 0.97 + w * 0.012;
        lp_mid = lp_mid * 0.80 + w * 0.20;
        lp_low = lp_low * 0.94 + lp_mid * 0.06;
        let froth_noise = (lp_mid - lp_low) * 2.0;

        let t = (i as f32) / (sr as f32);
        let whisk_cycle = (2.0 * PI * 2.0 * t).sin().abs().powf(1.8);
        let swish = froth_noise * (0.18 + 0.82 * whisk_cycle);

        if ceramic_env < 0.001 && rng.next_unit() < 0.00018 {
            ceramic_env = 0.18;
            ceramic_p = 0.0;
        }
        let clink = if ceramic_env > 0.001 {
            ceramic_p += 2.0 * PI * 980.0 / (sr as f32);
            ceramic_env *= 0.996;
            ceramic_p.sin() * ceramic_env
        } else {
            0.0
        };

        *out = warm * 0.35 + swish * 0.85 + clink * 0.35;
    }
    let cf = sr as usize / 2;
    make_loop_seamless(&mut buf, cf);
    buf.truncate(total - cf);
    normalize_rms(&mut buf, 0.14);
    buf
}

fn gen_bgm_studio(sr: u32) -> Vec<f32> {
    let chord_notes: [[f32; 4]; 4] = [
        [261.63, 329.63, 392.00, 493.88],
        [220.00, 261.63, 329.63, 392.00],
        [174.61, 220.00, 261.63, 329.63],
        [196.00, 246.94, 293.66, 392.00],
    ];
    let chord_secs = 2.5f32;
    let total = ((chord_secs * 4.0) * (sr as f32)) as usize;
    let mut buf = vec![0.0f32; total];

    for (c_idx, chord) in chord_notes.iter().enumerate() {
        let start = (c_idx as f32 * chord_secs * (sr as f32)) as usize;
        let len = (chord_secs * (sr as f32)) as usize;
        for j in 0..len {
            let idx = start + j;
            if idx >= total {
                break;
            }
            let lt = (j as f32) / (sr as f32);
            let env = (lt / 0.12).min(1.0) * (-lt * 0.95).exp();
            let mut sum = 0.0f32;
            for (v, &f) in chord.iter().enumerate() {
                let offset = (v as f32) * 0.08;
                if lt >= offset {
                    let vt = lt - offset;
                    let venv = (vt / 0.06).min(1.0) * (-vt * 1.1).exp();
                    sum += (2.0 * PI * f * vt).sin() * venv * 0.11;
                    sum += (2.0 * PI * f * 2.0 * vt).sin() * venv * 0.02;
                }
            }
            buf[idx] += sum * (0.7 + 0.3 * env);
        }
    }
    let cf = sr as usize / 2;
    make_loop_seamless(&mut buf, cf);
    buf.truncate(total - cf);
    buf
}

fn gen_sfx_tap(sr: u32) -> Vec<f32> {
    let len = (sr as f32 * 0.06) as usize;
    (0..len)
        .map(|i| {
            let t = i as f32 / sr as f32;
            let f = 680.0 - t * 2400.0;
            (2.0 * PI * f * t).sin() * (-t * 48.0).exp() * 0.35
        })
        .collect()
}

fn gen_sfx_brew_done(sr: u32) -> Vec<f32> {
    let notes = [523.25f32, 659.25, 783.99, 1046.50];
    let len = (sr as f32 * 0.95) as usize;
    let mut buf = vec![0.0f32; len];
    for (n_idx, &f) in notes.iter().enumerate() {
        let off = (n_idx as f32 * 0.11 * sr as f32) as usize;
        for i in off..len {
            let t = (i - off) as f32 / sr as f32;
            let env = (t / 0.015).min(1.0) * (-t * 4.5).exp();
            buf[i] += (2.0 * PI * f * t).sin() * env * 0.25;
        }
    }
    buf
}

fn gen_sfx_ship(sr: u32) -> Vec<f32> {
    let notes = [587.33f32, 880.00, 1174.66];
    let len = (sr as f32 * 0.65) as usize;
    let mut buf = vec![0.0f32; len];
    for (n_idx, &f) in notes.iter().enumerate() {
        let off = (n_idx as f32 * 0.08 * sr as f32) as usize;
        for i in off..len {
            let t = (i - off) as f32 / sr as f32;
            let env = (t / 0.01).min(1.0) * (-t * 6.5).exp();
            buf[i] += (2.0 * PI * f * t).sin() * env * 0.25;
        }
    }
    buf
}

fn gen_sfx_fail(sr: u32) -> Vec<f32> {
    let len = (sr as f32 * 0.45) as usize;
    (0..len)
        .map(|i| {
            let t = i as f32 / sr as f32;
            let f = 330.0 - t * 140.0;
            (2.0 * PI * f * t).sin() * (-t * 5.0).exp() * 0.25
        })
        .collect()
}

pub fn generate_all_audio(out_dir: &Path) -> std::io::Result<()> {
    std::fs::create_dir_all(out_dir)?;
    let sr = 22050u32;
    write_wav(&out_dir.join("rain.wav"), sr, &gen_rain(sr, 6))?;
    write_wav(&out_dir.join("brown_noise.wav"), sr, &gen_brown_noise(sr, 6))?;
    write_wav(&out_dir.join("forest.wav"), sr, &gen_forest(sr, 6))?;
    write_wav(&out_dir.join("keyboard.wav"), sr, &gen_keyboard(sr, 6))?;
    write_wav(&out_dir.join("cafe_whisk.wav"), sr, &gen_cafe_whisk(sr, 6))?;
    write_wav(&out_dir.join("bgm_studio.wav"), sr, &gen_bgm_studio(sr))?;
    write_wav(&out_dir.join("sfx_tap.wav"), sr, &gen_sfx_tap(sr))?;
    write_wav(&out_dir.join("sfx_brew_done.wav"), sr, &gen_sfx_brew_done(sr))?;
    write_wav(&out_dir.join("sfx_ship.wav"), sr, &gen_sfx_ship(sr))?;
    write_wav(&out_dir.join("sfx_fail.wav"), sr, &gen_sfx_fail(sr))?;
    Ok(())
}
