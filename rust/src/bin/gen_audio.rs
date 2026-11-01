use kapibrew_core::audio_gen::generate_all_audio;
use std::path::Path;

fn main() {
    let out = std::env::args()
        .nth(1)
        .unwrap_or_else(|| "../assets/audio".to_string());
    if let Err(err) = generate_all_audio(Path::new(&out)) {
        eprintln!("Audio generation failed: {}", err);
        std::process::exit(1);
    }
    println!("Generated all Kapibrew audio assets in {}", out);
}
