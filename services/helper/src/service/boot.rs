// Boot autostart for the VPN. The service is the only component alive before
// login, so it is the one that can bring the Core up at boot: it binds the
// Core's pipe, spawns the verified Core, and replays the calls the app would
// make (initClash + setupConfig + startListener) over the very frames the app
// sends, then keeps that connection open - the Core releases its network and
// exits the moment the peer goes away.
// The app never talks to this pipe; once the owner logs in and the GUI starts,
// the app releases the boot Core and starts its own through the regular flow.
//
// Nothing here accepts a path or a binary from IPC: the Core binary comes from
// the verified store, the home directory must live inside the owner's own
// profile, and the export is size-bounded before it is ever stored.
use serde::{Deserialize, Serialize};
use std::collections::BTreeMap;
use std::io::{self, Error};
use std::path::{Path, PathBuf};
use std::sync::mpsc;
use std::sync::{Mutex, OnceLock};
use std::time::Duration;

use once_cell::sync::Lazy;

/// The export body no longer carries the configuration, so the ceiling only
/// bounds the selection and the test URL; it stays generous for the rest.
pub const MAX_EXPORT_BYTES: usize = 8 * 1024 * 1024;
const MAX_SELECTED_ENTRIES: usize = 10_000;
const MAX_TEST_URL_BYTES: usize = 2048;
const MAX_FRAME_SIZE: usize = 64 * 1024 * 1024;
const STATE_FILE: &str = "boot.json";
const RPC_TIMEOUT: Duration = Duration::from_secs(60);
const CONNECT_TIMEOUT: Duration = Duration::from_secs(30);

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum BootMode {
    /// The owner asked for no autostart; the service keeps its hands off.
    Off,
    /// The Core comes up at boot, before any login; the GUI follows at logon.
    Boot,
    /// Everything comes up after login; the service stays out of it.
    Logon,
}

/// What the app exports for the boot Core, exactly the values a GUI session
/// would hand the Core through the same three calls. The configuration itself
/// is not carried here: the app's Core already wrote the fully merged config
/// to the home directory's `config.yaml`, so the replay reads that file and
/// hands it to the boot Core as the whole overlay over an empty base. Only the
/// small per-session values are stored.
#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct BootExport {
    /// The app schema version the export was made with, replayed into init.
    pub version: i64,
    /// The app's home directory; validated against the owner's profile.
    pub home_dir: String,
    /// The current selection, exactly what setupConfig would receive.
    pub selected_map: BTreeMap<String, String>,
    pub test_url: String,
    #[serde(default)]
    pub skip_cert_verify: bool,
}

#[derive(Debug, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ModeParams {
    pub mode: BootMode,
}

#[derive(Debug, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub(super) struct StoredState {
    mode: BootMode,
    #[serde(default)]
    export: Option<BootExport>,
}

#[derive(Debug, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct BootStateResponse {
    pub mode: BootMode,
    pub has_export: bool,
    pub boot_core_running: bool,
}

#[derive(Debug, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct BootReleaseResponse {
    pub released: bool,
}

/// The commands the request threads send to the boot thread. The boot Core
/// handle lives only there, so every stop goes through this channel.
enum BootCommand {
    Release { reply: mpsc::Sender<bool> },
    Shutdown,
}

/// The session id of the boot Core, while it lives. It marks the boot Core so
/// the app can tell it from a Core it manages itself.
static BOOT_SESSION: Lazy<Mutex<Option<String>>> = Lazy::new(|| Mutex::new(None));
/// The sender into the boot thread's command loop, installed once the Core is
/// up and configured; absent while the thread has nothing to command.
static BOOT_COMMANDS: OnceLock<mpsc::Sender<BootCommand>> = OnceLock::new();

pub fn boot_session() -> Option<String> {
    BOOT_SESSION.lock().ok().and_then(|guard| guard.clone())
}

fn set_boot_session(session: Option<String>) {
    if let Ok(mut guard) = BOOT_SESSION.lock() {
        *guard = session;
    }
}

fn state_path() -> Option<PathBuf> {
    super::journal::directory()
        .ok()
        .map(|dir| dir.join(STATE_FILE))
}

pub fn load() -> StoredState {
    let Some(path) = state_path() else {
        return StoredState {
            mode: BootMode::Off,
            export: None,
        };
    };
    match std::fs::read(&path) {
        Ok(bytes) => serde_json::from_slice(&bytes).unwrap_or(StoredState {
            mode: BootMode::Off,
            export: None,
        }),
        Err(_) => StoredState {
            mode: BootMode::Off,
            export: None,
        },
    }
}

fn save(state: &StoredState) -> Result<(), Error> {
    let path = state_path().ok_or_else(|| Error::other("journal directory unavailable"))?;
    let bytes = serde_json::to_vec_pretty(state).map_err(Error::other)?;
    let temp = path.with_extension("json.tmp");
    std::fs::write(&temp, bytes)?;
    std::fs::rename(&temp, &path)?;
    Ok(())
}

pub fn set_mode(mode: BootMode) -> Result<BootStateResponse, Error> {
    let mut state = load();
    state.mode = mode;
    save(&state)?;
    super::hub::log_message(format!("Boot autostart mode set to {mode:?}"));
    Ok(state_response(&state))
}

pub fn set_export(export: &BootExport) -> Result<BootStateResponse, Error> {
    validate_export(export)?;
    let mut state = load();
    state.export = Some(export.clone());
    save(&state)?;
    Ok(state_response(&state))
}

pub fn state_response(state: &StoredState) -> BootStateResponse {
    BootStateResponse {
        mode: state.mode,
        has_export: state.export.is_some(),
        boot_core_running: boot_session().is_some(),
    }
}

fn validate_export(export: &BootExport) -> Result<(), Error> {
    if export.selected_map.len() > MAX_SELECTED_ENTRIES {
        return Err(Error::other("Boot export selection exceeds the limit"));
    }
    if export.test_url.len() > MAX_TEST_URL_BYTES {
        return Err(Error::other("Boot export test URL exceeds the limit"));
    }
    let home = Path::new(&export.home_dir);
    if !home.is_absolute() {
        return Err(Error::other("Boot export home directory is not absolute"));
    }
    validate_home_dir(home)?;
    Ok(())
}

/// The home directory the service would hand the boot Core has to live inside
/// the owner's own profile: the Core runs as SYSTEM, and a path the owner
/// picked freely would turn the boot launch into a SYSTEM write primitive.
fn validate_home_dir(home: &Path) -> Result<(), Error> {
    let owner_sid = super::windows::owner_sid()
        .ok_or_else(|| Error::other("the helper service has no owner"))?;
    let profile = owner_profile_dir(owner_sid)?;
    let mut current = home.to_path_buf();
    loop {
        // A reparse point anywhere in the chain would let the owner steer
        // SYSTEM writes through a link they control.
        let meta = std::fs::symlink_metadata(&current).map_err(|error| {
            Error::other(format!("Boot export home directory is unusable: {error}"))
        })?;
        if meta.file_type().is_symlink() {
            return Err(Error::other(
                "Boot export home directory must not be a link",
            ));
        }
        if !current.pop() {
            break;
        }
    }
    let inside = home
        .components()
        .zip(profile.components())
        .all(|(left, right)| left.as_os_str() == right.as_os_str());
    if !inside {
        return Err(Error::other(
            "Boot export home directory must live inside the owner's profile",
        ));
    }
    Ok(())
}

/// The owner's profile directory, read from the registry the way every other
/// Windows component resolves it, so the boot Core never writes outside it.
fn owner_profile_dir(owner_sid: &str) -> Result<PathBuf, Error> {
    use windows_sys::Win32::Foundation::ERROR_SUCCESS;
    use windows_sys::Win32::System::Registry::{
        RegCloseKey, RegOpenKeyExW, RegQueryValueExW, HKEY, HKEY_LOCAL_MACHINE, KEY_READ,
    };

    let key_path = format!(r"SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList\{owner_sid}");
    let wide: Vec<u16> = key_path.encode_utf16().chain(std::iter::once(0)).collect();
    let mut key: HKEY = 0;
    let mut data = [0u16; 512];
    let mut data_len = (data.len() * 2) as u32;
    // SAFETY: the key path and buffers are this thread's, and the opened key
    // is closed below on every path that opened it.
    let status = unsafe {
        let status = RegOpenKeyExW(HKEY_LOCAL_MACHINE, wide.as_ptr(), 0, KEY_READ, &mut key);
        if status != ERROR_SUCCESS {
            return Err(Error::from_raw_os_error(status as i32));
        }
        let status = RegQueryValueExW(
            key,
            windows_sys::core::w!("ProfileImagePath"),
            std::ptr::null(),
            std::ptr::null_mut(),
            data.as_mut_ptr() as *mut u8,
            &mut data_len,
        );
        RegCloseKey(key);
        status
    };
    if status != ERROR_SUCCESS {
        return Err(Error::from_raw_os_error(status as i32));
    }
    if data[data.len() - 1] != 0 {
        return Err(Error::other("the owner profile path is unavailable"));
    }
    let end = data
        .iter()
        .position(|character| *character == 0)
        .unwrap_or(data.len());
    let path = String::from_utf16_lossy(&data[..end]);
    Ok(PathBuf::from(path))
}

/// A 32-hex session id for the boot Core, unique enough across restarts: the
/// process id plus the nanotime, hashed, exactly the shape the pipe name and
/// the session validation accept.
pub fn fresh_session_id() -> String {
    use sha2::{Digest, Sha256};
    let mut hasher = Sha256::new();
    hasher.update(std::process::id().to_le_bytes());
    hasher.update(
        std::time::SystemTime::now()
            .duration_since(std::time::UNIX_EPOCH)
            .map(|since| since.as_nanos().to_le_bytes())
            .unwrap_or_default(),
    );
    let digest = hasher.finalize();
    let mut out = String::with_capacity(32);
    for byte in &digest[..16] {
        out.push_str(&format!("{byte:02x}"));
    }
    out
}

/// The pipe address the boot Core connects to, in the shape the Hub accepts.
pub fn boot_pipe_address(session: &str) -> String {
    use sha2::{Digest, Sha256};
    let mut hasher = Sha256::new();
    hasher.update(session.as_bytes());
    let digest = hasher.finalize();
    let tail: String = digest[..16]
        .iter()
        .map(|byte| format!("{byte:02x}"))
        .collect();
    format!(r"\\.\pipe\FlClashCore_{tail}")
}

/// Called once the service is running: when the owner asked for the boot mode
/// and a valid export is stored, bring the Core up before any login. The work
/// happens on its own thread so the service reports Running either way.
pub fn maybe_start_on_boot() {
    let state = load();
    if state.mode != BootMode::Boot {
        return;
    }
    let Some(export) = state.export else {
        super::hub::log_message("Boot autostart is on but no export is stored yet".to_string());
        return;
    };
    if let Err(error) = validate_export(&export) {
        super::hub::log_message(format!("Boot export rejected: {error}"));
        return;
    }
    if boot_session().is_some() || BOOT_COMMANDS.get().is_some() {
        return;
    }
    if let Err(error) = std::thread::Builder::new()
        .name("boot-core".to_string())
        .spawn(move || run_boot_thread(export))
    {
        super::hub::log_message(format!("Boot Core thread failed: {error}"));
    }
}

/// The boot thread: spawns the verified Core into its job, binds the pipe,
/// replays the configuration, then serves release commands until the Core is
/// gone. On any failure the half-working Core is released again, so a broken
/// export can never leave a tunnel nobody owns.
fn run_boot_thread(export: BootExport) {
    use interprocess::local_socket::{tokio::prelude::*, GenericFilePath, ListenerOptions};

    let session = fresh_session_id();
    let address = boot_pipe_address(&session);

    let runtime = match tokio::runtime::Builder::new_current_thread()
        .enable_all()
        .build()
    {
        Ok(runtime) => runtime,
        Err(error) => {
            super::hub::log_message(format!("Boot Core runtime failed: {error}"));
            return;
        }
    };
    let outcome = runtime.block_on(async {
        let fs_name = address
            .as_str()
            .to_fs_name::<GenericFilePath>()
            .map_err(Error::other)?;
        let listener = ListenerOptions::new()
            .name(fs_name)
            .try_overwrite(true)
            .create_tokio()?;
        let core = match super::hub::launch_boot_core(&address) {
            Ok(core) => core,
            Err(error) => {
                super::hub::log_message(format!("Boot Core launch failed: {error}"));
                return Err(error);
            }
        };
        let pid = core.pid();
        super::hub::log_message(format!("Boot Core spawned as pid {pid}"));
        let mut stream = tokio::time::timeout(CONNECT_TIMEOUT, listener.accept())
            .await
            .map_err(|_| Error::other("the boot Core never connected"))??;
        let outcome = replay(&export, &mut stream).await;
        match outcome {
            Ok(()) => {
                set_boot_session(Some(session));
                super::hub::record_service_event(
                    "info",
                    "The boot Core is up with the exported configuration",
                );
                // The connection stays open for the Core's whole life: it
                // releases its network and exits when the peer goes away.
                serve_commands(pid, core, stream)
            }
            Err(error) => {
                super::hub::log_message(format!("Boot Core replay failed: {error}"));
                super::hub::record_service_event(
                    "error",
                    &format!("The boot Core replay failed: {error}"),
                );
                core.terminate();
                Err(error)
            }
        }
    });
    set_boot_session(None);
    let _ = outcome;
}

/// Serves release and shutdown commands until the thread ends; the boot Core
/// handle moves into the loop so nothing else can terminate it. The stream is
/// kept alive until the very end: dropping it would end the Core.
fn serve_commands(
    _pid: u32,
    core: super::hub::BootCore,
    stream: interprocess::local_socket::tokio::Stream,
) -> Result<(), Error> {
    let (sender, receiver) = mpsc::channel::<BootCommand>();
    BOOT_COMMANDS
        .set(sender)
        .map_err(|_| Error::other("a boot Core is already being served"))?;
    for command in receiver {
        match command {
            BootCommand::Release { reply } => {
                let _ = reply.send(true);
                break;
            }
            BootCommand::Shutdown => break,
        }
    }
    drop(stream);
    // Closing the job handle kills the Core; waiting confirms it is gone
    // before the thread ends and the service considers the boot over.
    core.terminate();
    Ok(())
}

/// Stops the boot Core: the request thread hands the command to the boot
/// thread, which owns the process handle, and waits for the confirmation.
pub fn release() -> Result<BootReleaseResponse, Error> {
    let sender = BOOT_COMMANDS.get().cloned().ok_or_else(|| {
        // No boot thread: either nothing ran or it already ended.
        if boot_session().is_some() {
            return Error::other("the boot Core is not servable");
        }
        return Error::other("no boot Core is running");
    })?;
    let (reply_sender, reply_receiver) = mpsc::channel();
    sender
        .send(BootCommand::Release {
            reply: reply_sender,
        })
        .map_err(|_| Error::other("the boot Core thread is gone"))?;
    let released = reply_receiver
        .recv_timeout(Duration::from_secs(10))
        .map_err(|_| Error::other("the boot Core did not answer the release"))?;
    Ok(BootReleaseResponse { released })
}

/// Stops the boot Core on service shutdown: the boot thread ends, its job
/// handle closes, and the kernel kills the Core with it.
pub fn shutdown_boot_core() {
    if let Some(sender) = BOOT_COMMANDS.get() {
        let _ = sender.send(BootCommand::Shutdown);
    }
}

/// The merged config the app's Core wrote on the last successful apply. It
/// already carries the bulk sections and the final rules, so the replay hands
/// it to the boot Core as the whole overlay over an empty base; the boot Core
/// never needs the profile's base/overlay split reconstructed.
fn applied_config(home_dir: &Path) -> Result<String, Error> {
    std::fs::read_to_string(home_dir.join("config.yaml"))
        .map_err(|error| Error::other(format!("the applied config is unavailable: {error}")))
}

/// Sends initClash, setupConfig and startListener - the same three calls the
/// app makes after a launch - and waits for each answer, so the boot Core ends
/// up configured exactly like an app-started one. The stream is strictly
/// request/response, so one handle serves both directions.
async fn replay(
    export: &BootExport,
    stream: &mut interprocess::local_socket::tokio::Stream,
) -> Result<(), Error> {
    let home_dir = Path::new(&export.home_dir);
    // Read the applied config before the boot Core is up: a missing or broken
    // export must fail the replay cleanly instead of leaving a Core that runs
    // with no configuration.
    let overlay = applied_config(home_dir)?;
    let boot_dir = home_dir.join("boot");
    std::fs::create_dir_all(&boot_dir)?;
    let base = boot_dir.join("base.yaml");
    std::fs::write(&base, "{}")?;

    let init = serde_json::json!({
        "id": "boot-1",
        "method": "initClash",
        "arguments": {"home-dir": export.home_dir, "version": export.version},
    });
    let init_bytes = serde_json::to_vec(&init).map_err(Error::other)?;
    write_frame(stream, &init_bytes).await?;
    let answer = read_frame(stream, &export.home_dir).await?;
    check_response(&answer, "boot initClash")?;

    let setup = serde_json::json!({
        "id": "boot-2",
        "method": "setupConfig",
        "arguments": {
            "selected-map": export.selected_map,
            "test-url": export.test_url,
            "skip-cert-verify": export.skip_cert_verify,
            "base": {
                "path": base.to_string_lossy(),
                "overlay": overlay,
            },
        },
    });
    let setup_bytes = serde_json::to_vec(&setup).map_err(Error::other)?;
    write_frame(stream, &setup_bytes).await?;
    let answer = read_frame(stream, &export.home_dir).await?;
    check_response(&answer, "boot setupConfig")?;

    let start = serde_json::json!({
        "id": "boot-3",
        "method": "startListener",
        "arguments": null,
    });
    let start_bytes = serde_json::to_vec(&start).map_err(Error::other)?;
    write_frame(stream, &start_bytes).await?;
    let answer = read_frame(stream, &export.home_dir).await?;
    check_response(&answer, "boot startListener")?;
    Ok(())
}

fn check_response(frame: &[u8], what: &str) -> Result<(), Error> {
    let value: serde_json::Value = serde_json::from_slice(frame)
        .map_err(|error| Error::other(format!("{what} answered garbage: {error}")))?;
    if let Some(message) = value.get("error").and_then(|error| error.get("message")) {
        return Err(Error::other(format!(
            "{what} refused: {}",
            message.as_str().unwrap_or("unknown")
        )));
    }
    Ok(())
}

fn encode_frame(payload: &[u8]) -> io::Result<Vec<u8>> {
    if payload.len() > MAX_FRAME_SIZE {
        return Err(Error::other("boot frame exceeds the limit"));
    }
    let mut frame = Vec::with_capacity(4 + payload.len());
    frame.extend_from_slice(&(payload.len() as u32).to_le_bytes());
    frame.extend_from_slice(payload);
    Ok(frame)
}

async fn write_frame(
    stream: &mut interprocess::local_socket::tokio::Stream,
    payload: &[u8],
) -> Result<(), Error> {
    use tokio::io::AsyncWriteExt;
    stream.write_all(&encode_frame(payload)?).await?;
    stream.flush().await?;
    Ok(())
}

async fn read_frame(
    stream: &mut interprocess::local_socket::tokio::Stream,
    home_dir: &str,
) -> Result<Vec<u8>, Error> {
    use tokio::io::AsyncReadExt;
    let mut header = [0u8; 4];
    tokio::time::timeout(RPC_TIMEOUT, stream.read_exact(&mut header))
        .await
        .map_err(|_| Error::other("the boot Core stopped answering"))??;
    let len = u32::from_le_bytes(header) as usize;
    if len > MAX_FRAME_SIZE {
        return Err(Error::other("boot frame exceeds the limit"));
    }
    let mut payload = vec![0u8; len];
    tokio::time::timeout(RPC_TIMEOUT, stream.read_exact(&mut payload))
        .await
        .map_err(|_| Error::other("the boot Core stopped answering"))??;
    // A large answer can be spilled into the home directory instead of the
    // pipe; the three boot calls never spill, but an answer claiming a file is
    // only followed where the Core itself said it lives.
    if let Ok(value) = serde_json::from_slice::<serde_json::Value>(&payload) {
        if let Some(file) = value.get("file").and_then(|file| file.as_str()) {
            let path = Path::new(file);
            let inside = path.starts_with(Path::new(home_dir).join("responses"));
            if inside {
                let spilled = tokio::time::timeout(RPC_TIMEOUT, tokio::fs::read(path))
                    .await
                    .map_err(|_| Error::other("the spilled boot answer never arrived"))??;
                return Ok(spilled);
            }
        }
    }
    Ok(payload)
}

#[cfg(test)]
mod tests {
    use super::*;

    fn sample_export() -> BootExport {
        BootExport {
            version: 1,
            home_dir: r"C:\Users\owner\AppData\Roaming\flclashz".to_owned(),
            selected_map: BTreeMap::new(),
            test_url: "http://www.gstatic.com/generate_204".to_owned(),
            skip_cert_verify: false,
        }
    }

    #[test]
    fn a_session_id_has_the_shape_the_pipe_and_lease_accept() {
        let session = fresh_session_id();
        assert_eq!(session.len(), 32);
        assert!(session
            .bytes()
            .all(|byte| byte.is_ascii_hexdigit() && !byte.is_ascii_uppercase()));
        assert_ne!(session, fresh_session_id());
    }

    #[test]
    fn the_pipe_address_keeps_the_prefix_the_hub_validates() {
        let address = boot_pipe_address(&fresh_session_id());
        assert!(address.starts_with(r"\\.\pipe\FlClashCore_"));
        assert_eq!(address.len(), r"\\.\pipe\FlClashCore_".len() + 32);
    }

    #[test]
    fn a_frame_survives_the_round_trip() {
        let frame = encode_frame(b"hello").unwrap();
        assert_eq!(&frame[..4], [5, 0, 0, 0]);
        assert_eq!(&frame[4..], b"hello");
        let oversized = encode_frame(&vec![0u8; MAX_FRAME_SIZE + 1]);
        assert!(oversized.is_err());
    }

    #[test]
    fn the_applied_config_is_read_from_the_home_directory() {
        let dir = std::env::temp_dir().join(format!("flclashz-boot-config-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        std::fs::write(dir.join("config.yaml"), "proxies: []").unwrap();
        assert_eq!(applied_config(&dir).unwrap(), "proxies: []");
        std::fs::remove_dir_all(&dir).ok();
    }

    #[test]
    fn a_missing_applied_config_fails_the_replay_source() {
        let dir = std::env::temp_dir().join(format!(
            "flclashz-boot-config-missing-{}",
            std::process::id()
        ));
        assert!(applied_config(&dir).is_err());
    }

    #[test]
    fn a_relative_home_directory_is_refused() {
        let mut export = sample_export();
        export.home_dir = "relative/path".to_owned();
        assert!(validate_export(&export).is_err());
    }

    #[test]
    fn an_oversized_selection_is_refused() {
        let mut export = sample_export();
        export.selected_map = (0..MAX_SELECTED_ENTRIES + 1)
            .map(|index| (format!("group-{index}"), format!("proxy-{index}")))
            .collect();
        assert!(validate_export(&export).is_err());
    }

    #[test]
    fn a_stored_state_round_trips_through_json() {
        let state = StoredState {
            mode: BootMode::Boot,
            export: Some(BootExport {
                version: 3,
                home_dir: r"C:\Users\owner\AppData\Roaming\flclashz".to_owned(),
                selected_map: [("a".to_owned(), "b".to_owned())].into(),
                test_url: "http://example.com".to_owned(),
                skip_cert_verify: true,
            }),
        };
        let bytes = serde_json::to_vec(&state).unwrap();
        let back: StoredState = serde_json::from_slice(&bytes).unwrap();
        assert_eq!(back.mode, BootMode::Boot);
        let export = back.export.unwrap();
        assert_eq!(export.version, 3);
        assert!(export.skip_cert_verify);
        // The export is small: the configuration lives in config.yaml, not here.
        let json = serde_json::to_value(&export).unwrap();
        assert!(json.get("overlayYaml").is_none());
        assert!(json.get("matchTarget").is_none());
    }

    #[test]
    fn a_refused_call_stops_the_replay_with_its_method_name() {
        let frame =
            br#"{"id":"boot-1","result":null,"error":{"code":"x","message":"not initialized"}}"#;
        let error = check_response(frame, "boot initClash").unwrap_err();
        assert!(error.to_string().contains("boot initClash refused"));
        assert!(error.to_string().contains("not initialized"));
        assert!(check_response(br#"{"id":"boot-1","result":true}"#, "boot initClash").is_ok());
    }

    #[test]
    fn the_mode_wire_names_match_the_client_contract() {
        assert_eq!(serde_json::to_string(&BootMode::Off).unwrap(), "\"off\"");
        assert_eq!(serde_json::to_string(&BootMode::Boot).unwrap(), "\"boot\"");
        assert_eq!(
            serde_json::to_string(&BootMode::Logon).unwrap(),
            "\"logon\""
        );
        let params: ModeParams = serde_json::from_str(r#"{"mode":"boot"}"#).unwrap();
        assert_eq!(params.mode, BootMode::Boot);
        assert!(serde_json::from_str::<ModeParams>(r#"{"mode":"unknown"}"#).is_err());
    }
}
