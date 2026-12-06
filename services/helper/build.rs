fn main() {
    let core_sha256 = std::env::var("CORE_SHA256").unwrap_or_default();
    let core_name = std::env::var("CORE_NAME").unwrap_or_else(|_| "FlClashCore.exe".to_string());
    // The public trust root is not a secret. Native asset hooks can run with
    // a sanitized environment, so a missing build variable must never
    // produce a Helper unable to authenticate official core releases.
    const RELEASE_PUBLIC_KEY: &str = "+TapdmU2HmgjH7pUORc89ZJXUlhFQGHwuXEYIhg5wjk=";
    let configured_key = std::env::var("FLCLASHZ_UPDATE_PUBLIC_KEY").unwrap_or_default();
    let core_public_key = if configured_key.trim().is_empty() {
        RELEASE_PUBLIC_KEY
    } else {
        configured_key.trim()
    };
    println!(
        "cargo:rustc-env=FLCLASHZ_CORE_UPDATE_PUBLIC_KEY={}",
        core_public_key.trim()
    );
    println!("cargo:rerun-if-env-changed=FLCLASHZ_UPDATE_PUBLIC_KEY");
    println!("cargo:rustc-env=CORE_SHA256={}", core_sha256);
    println!("cargo:rustc-env=CORE_NAME={}", core_name);
    println!("cargo:rerun-if-env-changed=CORE_SHA256");
    println!("cargo:rerun-if-env-changed=CORE_NAME");
}
