//! {{crate_name}} - {{description}}
//!
//! Cross-compiled for `aarch64-unknown-linux-gnu` (Raspberry Pi 5, 64-bit).
//!
//! Build with `./build.sh` (uses `cross` + Docker) and deploy with `./deploy.sh`.
{% if include_slint %}
//! Runs on the LinuxKMS framebuffer backend on the Pi (from a TTY, as root for
//! DRM/KMS access) or in a window on desktop.
{% endif %}

{% if include_slint %}
slint::include_modules!();
{% endif %}
use log::info;

fn main() {
    // Initialize the logger. The filter level defaults to `info` and can be
    // overridden with the `RUST_LOG` environment variable, e.g.:
    //     RUST_LOG=debug ./{{crate_name}}
    env_logger::Builder::from_env(env_logger::Env::default().default_filter_or("info"))
        .format_timestamp_secs()
        .init();

    info!("starting {{crate_name}}");
{% if include_slint %}

    // Initialize the SLINT UI. On the Pi this uses the LinuxKMS framebuffer
    // backend (run from a TTY; requires root for DRM/KMS device access unless
    // libseat is installed). On desktop it opens a regular window.
    let app = App::new().unwrap();
    app.run().unwrap();
{% else %}

    // TODO: your application logic here

    info!("{{crate_name}} ready");
{% endif %}
}
