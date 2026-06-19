//! {{crate_name}} - {{description}}
//!
//! Cross-compiled for `aarch64-unknown-linux-gnu` (Raspberry Pi 5, 64-bit).
//!
//! Build with `./build.sh` (uses `cross` + Docker) and deploy with `./deploy.sh`.

use log::info;

fn main() {
    // Initialize the logger. The filter level defaults to `info` and can be
    // overridden with the `RUST_LOG` environment variable, e.g.:
    //     RUST_LOG=debug ./{{crate_name}}
    env_logger::Builder::from_env(env_logger::Env::default().default_filter_or("info"))
        .format_timestamp_secs()
        .init();

    info!("starting {{crate_name}}");

    // TODO: your application logic here

    info!("{{crate_name}} ready");
}
