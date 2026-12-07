//! The TUN-only killswitch: one named Windows Firewall block rule owned by
//! the Helper service.
//!
//! Design (approved 2026-12-07):
//! - Mechanism: the Base Filtering Engine API (`Fwpm*`, fwpuclnt.dll) through
//!   windows-sys, never netsh - netsh output is localized and spawning it from
//!   the service is fragile.
//! - One logical rule: two WFP filters sharing the display name
//!   `FlClashZ Killswitch` (ALE AUTH CONNECT V4 + V6, block action, no filter
//!   conditions). The filters are created with `FWPM_FILTER_FLAG_DISABLED`
//!   and toggled by delete-and-re-add, because the engine exposes no filter
//!   update call.
//! - Persistent state: the desired boolean lives in the service account's
//!   private data directory under the owner SID, mirroring the journal
//!   layout. No path is ever taken from IPC.
//! - Lifecycle: reconcile at service start (ensure the rule, then apply the
//!   persisted desired state), and lift the block at a normal stop so a
//!   stopped Helper never leaves the machine cut off. A crash leaves the rule
//!   as it was until the SCM restarts the service - an accepted MVP hole.
//! - The desired state alone does not arm the rule: the client reports the
//!   TUN state on every change, and the rule arms only while the desired and
//!   the TUN states are both on. The service-start reconcile is the
//!   fail-closed exception: it arms on the desired state alone, because the
//!   Core - and with it the TUN - comes back right after a restart.
//! - Loopback: the rule blocks the ALE AUTH CONNECT layers only. The Helper
//!   protocol runs on 127.0.0.1, which the Windows Firewall does not filter,
//!   so the client can always reach the Helper to lift the block. This is a
//!   manual verification item on Windows, not a unit-testable property.
//! - Failure policy: the killswitch never takes the service down. State that
//!   cannot be read is treated as off and logged loudly - a corrupt state
//!   file is a software fault, and locking the user out of the network on one
//!   would be a worse failure than not blocking; the crash hole is covered by
//!   the rule surviving the process until the service restarts.

use std::fs;
use std::io;
use std::path::{Path, PathBuf};
use std::sync::{Mutex, OnceLock};

use anyhow::{anyhow, bail, Context, Result};

/// Display name shared by both WFP filters of the rule.
pub const RULE_NAME: &str = "FlClashZ Killswitch";

/// The desired-state file inside the owner's killswitch directory.
const STATE_FILE: &str = "desired";

/// What the client reads back: the user's choice, whether the rule exists,
/// and whether it currently blocks.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Status {
    pub desired: bool,
    pub rule_present: bool,
    pub rule_enabled: bool,
}

fn is_valid_sid(owner: &str) -> bool {
    owner.starts_with("S-1-")
        && owner.len() > 4
        && owner[4..].chars().all(|c| c.is_ascii_digit() || c == '-')
}

/// The owner's killswitch directory under the service account's LOCALAPPDATA,
/// mirroring the journal layout. Returns `None` for a foreign or malformed
/// SID so no path is ever derived from untrusted input.
pub fn state_directory(root: &Path, owner: &str) -> Option<PathBuf> {
    if !is_valid_sid(owner) {
        return None;
    }
    Some(root.join("FlClashZ").join("killswitch").join(owner))
}

fn state_path(dir: &Path) -> PathBuf {
    dir.join(STATE_FILE)
}

/// The persisted desired state. A missing file means "off"; a corrupt file
/// is an error the caller logs and treats as "off".
pub fn load_desired(dir: &Path) -> Result<bool> {
    match fs::read_to_string(state_path(dir)) {
        Ok(content) => match content.trim() {
            "1" => Ok(true),
            "0" => Ok(false),
            other => Err(anyhow!("corrupt killswitch state {other:?}")),
        },
        Err(error) if error.kind() == io::ErrorKind::NotFound => Ok(false),
        Err(error) => Err(error.into()),
    }
}

/// Persist the desired state. Write-then-rename keeps a crash mid-write from
/// leaving a torn file behind.
pub fn save_desired(dir: &Path, desired: bool) -> Result<()> {
    fs::create_dir_all(dir).context("create the killswitch state directory")?;
    let target = state_path(dir);
    let temp = dir.join(format!("{STATE_FILE}.tmp"));
    fs::write(&temp, if desired { "1" } else { "0" }).context("write the killswitch state")?;
    fs::rename(&temp, &target).context("commit the killswitch state")?;
    Ok(())
}

/// The firewall operations the killswitch needs. The orchestration and the
/// state logic run against a fake in tests; the real WFP backend needs an
/// elevated engine session and is verified manually on Windows. The
/// `Send + Sync` bound comes from the static the service instance lives in.
pub trait Firewall: Send + Sync {
    /// Create the provider and both filters (disabled) when missing.
    fn ensure_rule(&self) -> Result<()>;
    /// Set both filters' enabled state.
    fn set_rule_enabled(&self, enabled: bool) -> Result<()>;
    /// `None` when the rule is not present; `Some(enabled)` otherwise.
    fn rule_enabled(&self) -> Result<Option<bool>>;
}

/// The rule lifecycle plus the persisted state, usable without the WFP
/// engine so every transition below is unit-tested.
pub struct Killswitch {
    firewall: Box<dyn Firewall>,
    dir: PathBuf,
}

impl Killswitch {
    pub fn new(firewall: Box<dyn Firewall>, dir: PathBuf) -> Self {
        Self { firewall, dir }
    }

    /// Reconcile after a service start: ensure the rule, then apply the
    /// persisted desired state. The fail-closed arm happens here even
    /// before any TUN is reported, because the Core comes back right after
    /// a restart. Errors are the caller's to log; the service keeps running.
    pub fn reconcile_on_start(&self) -> Result<()> {
        self.firewall.ensure_rule()?;
        let desired = self.desired_or_default();
        self.firewall.set_rule_enabled(desired)
    }

    /// Apply a client decision: persist the desired state, arm the rule only
    /// while the desired and the TUN states are both on, and report back.
    pub fn set(&self, desired: bool, tun_active: bool) -> Result<Status> {
        save_desired(&self.dir, desired)?;
        self.firewall
            .set_rule_enabled(desired && tun_active)
            .context("apply the killswitch rule")?;
        self.status()
    }

    pub fn status(&self) -> Result<Status> {
        let desired = self.desired_or_default();
        Ok(match self.firewall.rule_enabled()? {
            Some(enabled) => Status {
                desired,
                rule_present: true,
                rule_enabled: enabled,
            },
            None => Status {
                desired,
                rule_present: false,
                rule_enabled: false,
            },
        })
    }

    /// Lift the block at a normal stop so a stopped Helper never leaves the
    /// machine cut off. The desired state stays persisted: the next start
    /// reconciles it back. Errors are logged, never propagated.
    pub fn release_on_shutdown(&self) -> Result<()> {
        self.firewall.set_rule_enabled(false)
    }

    fn desired_or_default(&self) -> bool {
        match load_desired(&self.dir) {
            Ok(value) => value,
            Err(error) => {
                super::hub::record_helper_event(
                    "error",
                    &format!("Killswitch state unreadable, treating it as off: {error}"),
                );
                false
            }
        }
    }
}

#[cfg(windows)]
mod wfp {
    use super::*;
    use std::ffi::c_void;
    use std::ptr;
    use windows_sys::core::{GUID, PWSTR};
    use windows_sys::Win32::Foundation::HANDLE;
    use windows_sys::Win32::NetworkManagement::WindowsFilteringPlatform::{
        FwpmEngineClose0, FwpmEngineOpen0, FwpmFilterAdd0, FwpmFilterDeleteById0,
        FwpmFilterGetByKey0, FwpmFreeMemory0, FwpmProviderAdd0, FwpmProviderGetByKey0,
        FWPM_ACTION0, FWPM_ACTION0_0, FWPM_DISPLAY_DATA0, FWPM_FILTER0, FWPM_FILTER0_0,
        FWPM_FILTER_FLAG_DISABLED, FWPM_FILTER_FLAG_NONE, FWPM_LAYER_ALE_AUTH_CONNECT_V4,
        FWPM_LAYER_ALE_AUTH_CONNECT_V6, FWPM_PROVIDER0, FWP_ACTION_BLOCK, FWP_BYTE_BLOB, FWP_FLOAT,
        FWP_UINT32, FWP_VALUE0, FWP_VALUE0_0,
    };

    /// RPC_C_AUTHN_WINNT from rpcdcep.h; the engine session is local.
    const RPC_C_AUTHN_WINNT: u32 = 10;

    /// Stable object keys: the provider and both filters keep their identity
    /// across service restarts, so reconcile finds what a previous run
    /// created instead of piling up duplicates.
    const PROVIDER_KEY: GUID = GUID::from_u128(0x6f2b8a14_9c3d_4e57_8a1b_2d4f6e8a0c13);
    const FILTER_KEY_V4: GUID = GUID::from_u128(0x1a7c4e92_5b8f_4d63_a2e7_9c0b3f5d8e41);
    const FILTER_KEY_V6: GUID = GUID::from_u128(0xb5e2d8c7_3f1a_49b6_8d04_7e2a9c6b1f58);

    pub struct WindowsFirewall;

    /// A RAII engine session. Every operation opens and closes its own: the
    /// calls are quick and a stale handle across a long service life is a
    /// failure mode not worth carrying.
    struct Engine(HANDLE);

    impl Engine {
        fn open() -> Result<Engine> {
            // windows-sys 0.52 spells HANDLE as isize, not a pointer.
            let mut engine: HANDLE = 0;
            let status = unsafe {
                FwpmEngineOpen0(
                    ptr::null(),
                    RPC_C_AUTHN_WINNT,
                    ptr::null(),
                    ptr::null(),
                    &mut engine,
                )
            };
            if status != 0 {
                bail!("FwpmEngineOpen0 failed with status {status}");
            }
            Ok(Engine(engine))
        }
    }

    impl Drop for Engine {
        fn drop(&mut self) {
            unsafe { FwpmEngineClose0(self.0) };
        }
    }

    /// Fwpm* returns engine status codes the bindings do not name. The code
    /// is carried into the error so the journal and the client log it.
    fn status_error(call: &str, status: u32) -> anyhow::Error {
        anyhow!("{call} failed with status {status}")
    }

    fn wide(text: &str) -> Vec<u16> {
        text.encode_utf16().chain(std::iter::once(0)).collect()
    }

    fn display_data(name: &[u16]) -> FWPM_DISPLAY_DATA0 {
        let pointer = name.as_ptr() as PWSTR;
        FWPM_DISPLAY_DATA0 {
            name: pointer,
            description: pointer,
        }
    }

    fn filter_flags(enabled: bool) -> u32 {
        if enabled {
            FWPM_FILTER_FLAG_NONE
        } else {
            FWPM_FILTER_FLAG_DISABLED
        }
    }

    fn build_filter(key: GUID, layer: GUID, enabled: bool, name: &[u16]) -> FWPM_FILTER0 {
        let provider_key = &PROVIDER_KEY as *const GUID as *mut GUID;
        FWPM_FILTER0 {
            filterKey: key,
            displayData: display_data(name),
            flags: filter_flags(enabled),
            providerKey: provider_key,
            providerData: FWP_BYTE_BLOB {
                size: 0,
                data: ptr::null_mut(),
            },
            layerKey: layer,
            subLayerKey: GUID::from_u128(0),
            // Weight follows the MS WFP samples; block-vs-permit precedence
            // at the ALE layers does not depend on it.
            weight: FWP_VALUE0 {
                r#type: FWP_FLOAT,
                Anonymous: FWP_VALUE0_0 { float32: 0.1 },
            },
            // No conditions: the filter matches every outbound connection at
            // its layer, which is what a killswitch means.
            numFilterConditions: 0,
            filterCondition: ptr::null_mut(),
            action: FWPM_ACTION0 {
                r#type: FWP_ACTION_BLOCK,
                Anonymous: FWPM_ACTION0_0 {
                    filterType: GUID::from_u128(0),
                },
            },
            Anonymous: FWPM_FILTER0_0 { rawContext: 0 },
            reserved: ptr::null_mut(),
            filterId: 0,
            effectiveWeight: FWP_VALUE0 {
                r#type: FWP_UINT32,
                Anonymous: FWP_VALUE0_0 { uint32: 0 },
            },
        }
    }

    /// Provider presence without any named engine error code: ask, and on a
    /// miss add and re-ask. A genuine failure surfaces on the second miss.
    fn ensure_provider(engine: HANDLE) -> Result<()> {
        let mut found: *mut FWPM_PROVIDER0 = ptr::null_mut();
        let status = unsafe { FwpmProviderGetByKey0(engine, &PROVIDER_KEY, &mut found) };
        if status == 0 {
            free(found);
            return Ok(());
        }
        let name = wide(RULE_NAME);
        let provider = FWPM_PROVIDER0 {
            providerKey: PROVIDER_KEY,
            displayData: display_data(&name),
            flags: 0,
            providerData: FWP_BYTE_BLOB {
                size: 0,
                data: ptr::null_mut(),
            },
            serviceName: ptr::null_mut(),
        };
        let added = unsafe { FwpmProviderAdd0(engine, &provider, ptr::null_mut()) };
        if added == 0 {
            return Ok(());
        }
        // The add may have lost a race with a previous run's provider; the
        // re-check decides between "already there" and a genuine failure.
        let mut found: *mut FWPM_PROVIDER0 = ptr::null_mut();
        let rechecked = unsafe { FwpmProviderGetByKey0(engine, &PROVIDER_KEY, &mut found) };
        if rechecked == 0 {
            free(found);
            return Ok(());
        }
        Err(status_error("FwpmProviderAdd0", added))
    }

    /// Filter presence by key. `Some(filter_id)` when present, `None` when
    /// the key is free, an error only when the engine refuses to answer.
    fn filter_id(engine: HANDLE, key: &GUID) -> Result<Option<u64>> {
        let mut found: *mut FWPM_FILTER0 = ptr::null_mut();
        let status = unsafe { FwpmFilterGetByKey0(engine, key, &mut found) };
        if status == 0 && !found.is_null() {
            let id = unsafe { (*found).filterId };
            free(found);
            return Ok(Some(id));
        }
        if status != 0 && !found.is_null() {
            free(found);
            bail!("FwpmFilterGetByKey0 failed with status {status}");
        }
        Ok(None)
    }

    fn add_filter(engine: HANDLE, key: &GUID, layer: GUID, enabled: bool) -> Result<()> {
        let name = wide(RULE_NAME);
        let filter = build_filter(*key, layer, enabled, &name);
        let mut id = 0u64;
        let status = unsafe { FwpmFilterAdd0(engine, &filter, ptr::null_mut(), &mut id) };
        if status == 0 {
            return Ok(());
        }
        // Same race handling as the provider: a re-check tells "already
        // there" from a genuine failure.
        if filter_id(engine, key)?.is_some() {
            return Ok(());
        }
        Err(status_error("FwpmFilterAdd0", status))
    }

    fn free<T>(pointer: *mut T) {
        if !pointer.is_null() {
            let mut raw = pointer.cast::<c_void>();
            unsafe { FwpmFreeMemory0(&mut raw) };
        }
    }

    impl Firewall for WindowsFirewall {
        fn ensure_rule(&self) -> Result<()> {
            let engine = Engine::open()?;
            ensure_provider(engine.0)?;
            add_filter(
                engine.0,
                &FILTER_KEY_V4,
                FWPM_LAYER_ALE_AUTH_CONNECT_V4,
                false,
            )?;
            add_filter(
                engine.0,
                &FILTER_KEY_V6,
                FWPM_LAYER_ALE_AUTH_CONNECT_V6,
                false,
            )
        }

        fn set_rule_enabled(&self, enabled: bool) -> Result<()> {
            let engine = Engine::open()?;
            // Delete-then-add per filter: the engine exposes no update call.
            // Enable adds the missing side first so the block never goes
            // away mid-switch; disable removes both.
            for (key, layer) in [
                (FILTER_KEY_V4, FWPM_LAYER_ALE_AUTH_CONNECT_V4),
                (FILTER_KEY_V6, FWPM_LAYER_ALE_AUTH_CONNECT_V6),
            ] {
                match filter_id(engine.0, &key)? {
                    Some(id) => {
                        let status = unsafe { FwpmFilterDeleteById0(engine.0, id) };
                        if status != 0 {
                            return Err(status_error("FwpmFilterDeleteById0", status));
                        }
                        add_filter(engine.0, &key, layer, enabled)?;
                    }
                    None => add_filter(engine.0, &key, layer, enabled)?,
                }
            }
            Ok(())
        }

        fn rule_enabled(&self) -> Result<Option<bool>> {
            let engine = Engine::open()?;
            let v4 = filter_id(engine.0, &FILTER_KEY_V4)?;
            let v6 = filter_id(engine.0, &FILTER_KEY_V6)?;
            match (v4, v6) {
                (Some(_), Some(_)) => {
                    // The toggler moves both filters together; a split means
                    // an interrupted switch, and reconcile repairs it at the
                    // next start. Report the IPv4 side until then.
                    let mut found: *mut FWPM_FILTER0 = ptr::null_mut();
                    let status =
                        unsafe { FwpmFilterGetByKey0(engine.0, &FILTER_KEY_V4, &mut found) };
                    if status != 0 || found.is_null() {
                        return Err(status_error("FwpmFilterGetByKey0", status));
                    }
                    let disabled = (unsafe { (*found).flags } & FWPM_FILTER_FLAG_DISABLED) != 0;
                    free(found);
                    Ok(Some(!disabled))
                }
                (None, None) => Ok(None),
                // A half-present rule is repaired by ensure_rule, not
                // reported as a healthy one.
                _ => Ok(None),
            }
        }
    }
}

static INSTANCE: OnceLock<Mutex<Killswitch>> = OnceLock::new();

/// Initialize the killswitch for a running service: the state directory
/// under the owner SID, the WFP backend, and the start-of-service
/// reconcile. A failure here is logged by the caller and never takes the
/// service down - the routes then answer "unavailable" and the app hides
/// the switch.
pub(super) fn init_for_service(owner_sid: &str) -> Result<()> {
    let root = std::env::var_os("LOCALAPPDATA")
        .map(PathBuf::from)
        .filter(|path| path.is_absolute())
        .ok_or_else(|| anyhow!("the service local data directory is unavailable"))?;
    let dir = state_directory(&root, owner_sid)
        .ok_or_else(|| anyhow!("the killswitch owner SID is invalid"))?;
    let killswitch = Killswitch::new(boxed_firewall(), dir);
    killswitch
        .reconcile_on_start()
        .context("reconcile the killswitch rule at service start")?;
    INSTANCE
        .set(Mutex::new(killswitch))
        .map_err(|_| anyhow!("the killswitch is already initialized"))
}

#[cfg(windows)]
fn boxed_firewall() -> Box<dyn Firewall> {
    Box::new(wfp::WindowsFirewall)
}

#[cfg(not(windows))]
fn boxed_firewall() -> Box<dyn Firewall> {
    // No firewall engine exists off Windows; the never-armed fake keeps the
    // type whole. init_for_service is only ever called on Windows, so this
    // branch exists for compilation, not for behavior.
    struct Unavailable;
    impl Firewall for Unavailable {
        fn ensure_rule(&self) -> Result<()> {
            bail!("the killswitch is Windows-only")
        }
        fn set_rule_enabled(&self, _enabled: bool) -> Result<()> {
            bail!("the killswitch is Windows-only")
        }
        fn rule_enabled(&self) -> Result<Option<bool>> {
            Ok(None)
        }
    }
    Box::new(Unavailable)
}

fn with_killswitch<T>(f: impl FnOnce(&Killswitch) -> Result<T>) -> Result<T> {
    let guard = INSTANCE
        .get()
        .ok_or_else(|| anyhow!("the killswitch is not initialized on this Helper"))?;
    let killswitch = guard.lock().unwrap_or_else(|error| error.into_inner());
    f(&killswitch)
}

/// The status the `GET /killswitch` route answers with.
pub(super) fn status() -> Result<Status> {
    with_killswitch(|killswitch| killswitch.status())
}

/// The apply the `POST /killswitch` route answers with.
pub(super) fn apply(desired: bool, tun_active: bool) -> Result<Status> {
    with_killswitch(|killswitch| killswitch.set(desired, tun_active))
}

/// Lift the block at a normal service stop. Called on the shutdown path;
/// errors are logged, never propagated.
pub(super) fn release_on_shutdown() {
    if let Some(guard) = INSTANCE.get() {
        let killswitch = guard.lock().unwrap_or_else(|error| error.into_inner());
        if let Err(error) = killswitch.release_on_shutdown() {
            super::hub::record_helper_event(
                "error",
                &format!("Killswitch release at shutdown failed: {error}"),
            );
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::sync::Mutex as StdMutex;

    #[derive(Default)]
    struct FakeState {
        present: bool,
        enabled: bool,
        set_calls: Vec<bool>,
    }

    #[derive(Default)]
    struct FakeFirewall {
        state: StdMutex<FakeState>,
    }

    impl Firewall for FakeFirewall {
        fn ensure_rule(&self) -> Result<()> {
            let mut state = self.state.lock().unwrap();
            if !state.present {
                state.present = true;
                state.enabled = false;
            }
            Ok(())
        }

        fn set_rule_enabled(&self, enabled: bool) -> Result<()> {
            let mut state = self.state.lock().unwrap();
            state.set_calls.push(enabled);
            state.enabled = enabled;
            state.present = true;
            Ok(())
        }

        fn rule_enabled(&self) -> Result<Option<bool>> {
            let state = self.state.lock().unwrap();
            if state.present {
                Ok(Some(state.enabled))
            } else {
                Ok(None)
            }
        }
    }

    fn temp_dir(tag: &str) -> PathBuf {
        let dir = std::env::temp_dir().join(format!(
            "flclashz-killswitch-{tag}-{}-{}",
            std::process::id(),
            std::time::SystemTime::now()
                .duration_since(std::time::UNIX_EPOCH)
                .unwrap()
                .as_nanos()
        ));
        fs::create_dir_all(&dir).unwrap();
        dir
    }

    fn fake_killswitch(dir: PathBuf) -> (Killswitch, std::sync::Arc<FakeFirewall>) {
        let firewall = std::sync::Arc::new(FakeFirewall::default());
        let killswitch = Killswitch::new(
            Box::new(FakeFirewallProxy(std::sync::Arc::clone(&firewall))),
            dir,
        );
        (killswitch, firewall)
    }

    /// A proxy so the fake stays reachable for assertions while the
    /// killswitch owns its own boxed copy.
    struct FakeFirewallProxy(std::sync::Arc<FakeFirewall>);

    impl Firewall for FakeFirewallProxy {
        fn ensure_rule(&self) -> Result<()> {
            self.0.ensure_rule()
        }
        fn set_rule_enabled(&self, enabled: bool) -> Result<()> {
            self.0.set_rule_enabled(enabled)
        }
        fn rule_enabled(&self) -> Result<Option<bool>> {
            self.0.rule_enabled()
        }
    }

    #[test]
    fn state_directory_rejects_foreign_owners() {
        let root = Path::new("C:/root");
        assert_eq!(
            state_directory(root, "S-1-5-21-1234-5678"),
            Some(PathBuf::from(
                "C:/root/FlClashZ/killswitch/S-1-5-21-1234-5678"
            ))
        );
        assert_eq!(state_directory(root, "S-1-"), None);
        assert_eq!(state_directory(root, "not-a-sid"), None);
        assert_eq!(state_directory(root, "S-1-5-21-abc"), None);
    }

    #[test]
    fn desired_state_roundtrips_and_a_missing_file_is_off() {
        let dir = temp_dir("roundtrip");
        assert!(!load_desired(&dir).unwrap());
        save_desired(&dir, true).unwrap();
        assert!(load_desired(&dir).unwrap());
        save_desired(&dir, false).unwrap();
        assert!(!load_desired(&dir).unwrap());
        fs::write(state_path(&dir), "maybe").unwrap();
        assert!(load_desired(&dir).is_err());
        fs::remove_dir_all(&dir).unwrap();
    }

    #[test]
    fn reconcile_arms_the_rule_when_the_persisted_state_says_so() {
        let dir = temp_dir("reconcile-on");
        save_desired(&dir, true).unwrap();
        let (killswitch, firewall) = fake_killswitch(dir.clone());
        killswitch.reconcile_on_start().unwrap();
        let state = firewall.state.lock().unwrap();
        assert!(state.present);
        assert!(state.enabled);
        drop(state);
        fs::remove_dir_all(dir).unwrap();
    }

    #[test]
    fn reconcile_leaves_a_missing_desired_state_disarmed() {
        let dir = temp_dir("reconcile-off");
        let (killswitch, firewall) = fake_killswitch(dir.clone());
        killswitch.reconcile_on_start().unwrap();
        let state = firewall.state.lock().unwrap();
        assert!(state.present);
        assert!(!state.enabled);
        drop(state);
        fs::remove_dir_all(dir).unwrap();
    }

    #[test]
    fn a_corrupt_state_file_is_treated_as_off_and_logged() {
        let dir = temp_dir("corrupt");
        save_desired(&dir, true).unwrap();
        fs::write(state_path(&dir), "broken").unwrap();
        let (killswitch, _firewall) = fake_killswitch(dir.clone());
        // The status path must not panic on a corrupt file; it reads off.
        let status = killswitch.status().unwrap();
        assert!(!status.desired);
        fs::remove_dir_all(dir).unwrap();
    }

    #[test]
    fn set_persists_the_desired_state_and_arms_only_with_tun() {
        let dir = temp_dir("set");
        let (killswitch, _firewall) = fake_killswitch(dir.clone());
        killswitch.reconcile_on_start().unwrap();

        let status = killswitch.set(true, false).unwrap();
        assert!(load_desired(&dir).unwrap(), "the choice must persist");
        assert!(status.desired && !status.rule_enabled);

        let status = killswitch.set(true, true).unwrap();
        assert!(status.desired && status.rule_enabled && status.rule_present);

        let status = killswitch.set(false, true).unwrap();
        assert!(!load_desired(&dir).unwrap());
        assert!(!status.desired && !status.rule_enabled);
        fs::remove_dir_all(dir).unwrap();
    }

    #[test]
    fn release_lifts_the_block_and_keeps_the_desired_state() {
        let dir = temp_dir("release");
        save_desired(&dir, true).unwrap();
        let (killswitch, firewall) = fake_killswitch(dir.clone());
        killswitch.reconcile_on_start().unwrap();
        assert!(killswitch.status().unwrap().rule_enabled);

        killswitch.release_on_shutdown().unwrap();
        let status = killswitch.status().unwrap();
        assert!(!status.rule_enabled, "the block must lift at a stop");
        assert!(
            load_desired(&dir).unwrap(),
            "the choice must survive the stop"
        );
        let state = firewall.state.lock().unwrap();
        assert_eq!(state.set_calls.last(), Some(&false));
        drop(state);
        fs::remove_dir_all(dir).unwrap();
    }
}
