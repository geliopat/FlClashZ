//! WinDivert driver health check and repair (Windows).
//!
//! Ported from the zapret2-gui reference at the same commit our strategies
//! come from: the diagnosis decision table is pure and unit-tested here, while
//! the facts are gathered from the Service Control Manager and the repair is
//! performed by native SCM calls. `sc.exe` output is never parsed: it is
//! localized, so string matching on it is fragile by construction.
//!
//! The repair strategy deletes the stale registration and lets winws2 re-create
//! it at the current location on the next engine start. winws2 owns the
//! registration details (exact `\??\` path form, start type), so deleting is
//! safer than rewriting the service config by hand. Deleting a *running*
//! kernel-driver service only marks it for deletion until reboot, so the
//! repair stops the service first when it is running.

use serde::{Deserialize, Serialize};
use std::path::Path;

/// Win32 SERVICE_* start-type constants, kept numeric so the decision table
/// stays testable without the `windows` crate.
pub const SERVICE_BOOT_START: u32 = 0;
pub const SERVICE_SYSTEM_START: u32 = 1;
pub const SERVICE_AUTO_START: u32 = 2;
pub const SERVICE_DEMAND_START: u32 = 3;
pub const SERVICE_DISABLED: u32 = 4;

/// The SCM service name the stock driver registers under.
pub const DRIVER_SERVICE_NAME: &str = "WinDivert";
/// The kernel-driver file name this install ships.
pub const DRIVER_SYS_FILE_NAME: &str = "WinDivert64.sys";

/// Human name for a Win32 service start type.
pub fn start_type_name(start_type: u32) -> &'static str {
    match start_type {
        SERVICE_BOOT_START => "boot",
        SERVICE_SYSTEM_START => "system",
        SERVICE_AUTO_START => "auto",
        SERVICE_DEMAND_START => "demand",
        SERVICE_DISABLED => "disabled",
        _ => "unknown",
    }
}

/// Normalize a driver binary path for comparison: strip NT/device prefixes
/// (`\??\`, `\\?\`), strip surrounding quotes, `/` -> `\`, lowercase.
/// Windows paths are case-insensitive, and the service stores the path in
/// whatever case the installer used.
pub fn normalize_driver_path(path: &str) -> String {
    let mut p = path.trim();
    // Quotes first: a quoted NT path starts with the quote, not the prefix.
    p = p.trim_matches('"');
    if let Some(rest) = p.strip_prefix(r"\??\") {
        p = rest;
    } else if let Some(rest) = p.strip_prefix(r"\\?\") {
        p = rest;
    }
    p.replace('/', r"\").trim_end_matches('\\').to_lowercase()
}

/// Case- and prefix-insensitive driver path comparison.
pub fn driver_paths_equal(a: &str, b: &str) -> bool {
    normalize_driver_path(a) == normalize_driver_path(b)
}

/// Wire status of the WinDivert driver registration. `state` is one of
/// `"ok"`, `"not_installed"`, `"service_disabled"`, `"stale_path"`,
/// `"driver_file_missing"`, `"check_failed"` or `"not_applicable"`.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct WindivertDriverStatus {
    pub state: String,
    /// Human start-type name, `None` when the service does not exist.
    pub service_start_type: Option<String>,
    /// Registered binary path (NT `\??\` prefix stripped), if the service exists.
    pub service_binary_path: Option<String>,
    /// Where this install expects `WinDivert64.sys`.
    pub expected_path: Option<String>,
    /// Human-readable one-liner for the state.
    pub message: String,
}

impl WindivertDriverStatus {
    pub fn check_failed(message: impl Into<String>) -> Self {
        WindivertDriverStatus {
            state: "check_failed".into(),
            service_start_type: None,
            service_binary_path: None,
            expected_path: None,
            message: message.into(),
        }
    }
}

/// Wire result of a driver repair attempt: `"repaired"`, `"reboot_required"`,
/// `"nothing_to_repair"` or `"failed"`.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct WindivertRepairResult {
    pub outcome: String,
    /// Human-readable one-liner for the outcome.
    pub message: String,
}

impl WindivertRepairResult {
    pub fn repaired(message: impl Into<String>) -> Self {
        WindivertRepairResult {
            outcome: "repaired".into(),
            message: message.into(),
        }
    }

    pub fn reboot_required(message: impl Into<String>) -> Self {
        WindivertRepairResult {
            outcome: "reboot_required".into(),
            message: message.into(),
        }
    }

    pub fn nothing_to_repair(message: impl Into<String>) -> Self {
        WindivertRepairResult {
            outcome: "nothing_to_repair".into(),
            message: message.into(),
        }
    }

    pub fn failed(message: impl Into<String>) -> Self {
        WindivertRepairResult {
            outcome: "failed".into(),
            message: message.into(),
        }
    }
}

/// Facts the diagnosis needs. Pure inputs — no IO happens here.
#[derive(Debug, Clone, Default)]
pub struct DriverFacts {
    pub service_exists: bool,
    pub service_start_type: Option<u32>,
    pub service_binary_path: Option<String>,
    /// Whether the file at the registered binary path exists.
    pub service_path_exists: bool,
    /// Where this install expects `WinDivert64.sys`. `None` when the engine
    /// directory could not be located at all.
    pub expected_path: Option<String>,
    /// Whether `WinDivert64.sys` exists at the expected path.
    pub expected_file_exists: bool,
}

/// The diagnosis decision table.
///
/// Order matters: a missing driver file kills the engine no matter what the
/// service says, so it is reported first; a DISABLED service kills it no
/// matter where the path points, so it comes before the path checks.
pub fn diagnose_driver(facts: &DriverFacts) -> WindivertDriverStatus {
    let expected_path = facts.expected_path.clone();
    let service_binary_path = facts
        .service_binary_path
        .as_deref()
        .map(normalize_driver_path);
    // Display form keeps the original case; only the comparison lowercases.
    // (Quotes before the prefix, same as normalize_driver_path.)
    let display_service_path = facts.service_binary_path.as_deref().map(|p| {
        let p = p.trim().trim_matches('"');
        let p = p
            .strip_prefix(r"\??\")
            .or_else(|| p.strip_prefix(r"\\?\\"))
            .unwrap_or(p);
        p.to_string()
    });
    let start_type_name = facts
        .service_start_type
        .map(start_type_name)
        .map(str::to_string);

    let status = |state: &str, message: String| WindivertDriverStatus {
        state: state.into(),
        service_start_type: start_type_name.clone(),
        service_binary_path: display_service_path.clone(),
        expected_path: expected_path.clone(),
        message,
    };

    let Some(expected) = facts.expected_path.as_deref() else {
        return status(
            "check_failed",
            "winws2 engine directory not found - check the installation.".into(),
        );
    };
    if !facts.expected_file_exists {
        return status(
            "driver_file_missing",
            format!(
                "Driver file is missing from the engine directory ({expected}). \
                 An antivirus most likely quarantined it - restore the file and \
                 exclude the folder."
            ),
        );
    }
    if !facts.service_exists {
        return status(
            "not_installed",
            "Driver service is not registered; it is created on the first engine start.".into(),
        );
    }
    if facts.service_start_type == Some(SERVICE_DISABLED) {
        return status(
            "service_disabled",
            "Driver service is disabled, so the engine cannot start.".into(),
        );
    }
    if !facts.service_path_exists {
        // An empty registered path (null lpBinaryPathName) prints as "?"
        // rather than "()" - same as a missing one.
        let path = display_service_path
            .as_deref()
            .filter(|s| !s.is_empty())
            .unwrap_or("?");
        return status(
            "stale_path",
            format!(
                "Driver service points at a folder that no longer exists ({path}). \
                 This happens after unpacking a new release into a new folder."
            ),
        );
    }
    // The driver loads: either the registered path is this install, or a
    // valid driver from another folder. The latter works today but breaks
    // the moment that folder is deleted, so say so in the message.
    let foreign = match (&service_binary_path, &expected_path) {
        (Some(registered), Some(expected)) => !driver_paths_equal(registered, expected),
        _ => false,
    };
    if foreign {
        let path = display_service_path
            .as_deref()
            .filter(|s| !s.is_empty())
            .unwrap_or("?");
        status(
            "ok",
            format!(
                "Driver works, but it is registered from another folder ({path}). \
                 Deleting that folder would break the bypass."
            ),
        )
    } else {
        status("ok", "Driver registration is healthy.".into())
    }
}

/// Verdict the doctor gives for a diagnosed driver state, plus the repair
/// outcome when one was attempted: `"ok"`, `"fixed"`, `"warn"` or `"error"`.
/// Pure so the doctor's step mapping is unit-tested without SCM access.
pub fn driver_step_verdict(state: &str, repair_outcome: Option<&str>) -> &'static str {
    match state {
        "ok" | "not_installed" => "ok",
        "service_disabled" | "stale_path" => match repair_outcome {
            Some("repaired") => "fixed",
            Some("nothing_to_repair") => "ok",
            Some("reboot_required") => "warn",
            _ => "error",
        },
        "driver_file_missing" => "error",
        // "check_failed" and any future state: honest warning.
        _ => "warn",
    }
}

/// Where this install expects the kernel-driver file.
pub fn expected_driver_path(bin_dir: &Path) -> std::path::PathBuf {
    bin_dir.join(DRIVER_SYS_FILE_NAME)
}

/// Diagnoses the driver registration for the install under `bin_dir`.
#[cfg(windows)]
pub fn check_driver(bin_dir: &Path) -> WindivertDriverStatus {
    if !bin_dir.is_dir() {
        return WindivertDriverStatus::check_failed(
            "Engine directory not found - check the installation.",
        );
    }
    let expected_path = expected_driver_path(bin_dir);
    let expected_file_exists = expected_path.is_file();
    let facts = match query_service_config(DRIVER_SERVICE_NAME) {
        Ok(Some((start_type, binary_path))) => {
            // The registered path is an NT path (`\??\C:\...`); strip the
            // prefix before the existence check (quotes first, same order as
            // normalize_driver_path).
            let trimmed = binary_path.trim().trim_matches('"');
            let fs_path = trimmed
                .strip_prefix(r"\??\")
                .or_else(|| trimmed.strip_prefix(r"\\?\\"))
                .unwrap_or(trimmed);
            let service_path_exists = Path::new(fs_path).is_file();
            DriverFacts {
                service_exists: true,
                service_start_type: Some(start_type),
                service_binary_path: Some(binary_path),
                service_path_exists,
                expected_path: Some(expected_path.to_string_lossy().into_owned()),
                expected_file_exists,
            }
        }
        Ok(None) => DriverFacts {
            expected_path: Some(expected_path.to_string_lossy().into_owned()),
            expected_file_exists,
            ..DriverFacts::default()
        },
        Err(code) => {
            return WindivertDriverStatus::check_failed(format!(
                "Could not read the {DRIVER_SERVICE_NAME} service (Windows error {code})."
            ));
        }
    };
    diagnose_driver(&facts)
}

/// Non-Windows platforms have no SCM; the doctor reports this as not applicable.
#[cfg(not(windows))]
pub fn check_driver(_bin_dir: &Path) -> WindivertDriverStatus {
    WindivertDriverStatus {
        state: "not_applicable".into(),
        service_start_type: None,
        service_binary_path: None,
        expected_path: None,
        message: "The WinDivert check only applies on Windows.".into(),
    }
}

/// Repairs a broken driver registration under `bin_dir`: deletes the stale
/// service so winws2 re-creates it at the current location on the next engine
/// start.
///
/// Safety guards:
/// - A healthy or absent registration is left alone (nothing to repair).
/// - A missing driver file cannot be fixed by touching the service.
/// - The caller must ensure the engine is not running (the doctor skips the
///   step while the bypass runs); deleting from under a live engine would
///   blackhole traffic. The repair still stops the service first when it is
///   running, because a running kernel driver marked for deletion lingers
///   until reboot.
#[cfg(windows)]
pub fn repair_driver(bin_dir: &Path) -> WindivertRepairResult {
    use std::time::Duration;

    let status = check_driver(bin_dir);
    match status.state.as_str() {
        "ok" | "not_installed" => {
            return WindivertRepairResult::nothing_to_repair(
                "Driver is healthy, nothing to repair.",
            );
        }
        "driver_file_missing" => {
            return WindivertRepairResult::failed(format!(
                "Driver file is missing - restore {DRIVER_SYS_FILE_NAME} first \
                 (check the antivirus quarantine)."
            ));
        }
        "check_failed" => {
            return WindivertRepairResult::failed(format!(
                "Could not check the driver: {}",
                status.message
            ));
        }
        _ => {} // "service_disabled" | "stale_path": proceed to delete.
    }

    // Stop the driver first when loaded: deleting a running kernel-driver
    // service only marks it for deletion until reboot.
    if is_service_running(DRIVER_SERVICE_NAME) {
        stop_service_native(DRIVER_SERVICE_NAME);
        for _ in 0..20 {
            if !is_service_running(DRIVER_SERVICE_NAME) {
                break;
            }
            std::thread::sleep(Duration::from_millis(100));
        }
    }

    let delete_err = delete_service(DRIVER_SERVICE_NAME);
    match delete_err {
        None => {
            // Verify: the service must be gone, not merely marked for
            // deletion (a loaded driver lingers until reboot).
            match service_exists(DRIVER_SERVICE_NAME) {
                Some(true) => WindivertRepairResult::reboot_required(
                    "The service is marked for deletion but the system keeps it \
                     until reboot. Reboot, then start the bypass again.",
                ),
                Some(false) => WindivertRepairResult::repaired(
                    "The broken driver registration was deleted. Start the bypass \
                     and the driver configures itself again.",
                ),
                // DeleteService succeeded but the result could not be
                // verified - a reboot resolves the doubt either way.
                None => WindivertRepairResult::reboot_required(
                    "The service was deleted but the result could not be verified. \
                     Reboot, then start the bypass again.",
                ),
            }
        }
        Some(ERROR_SERVICE_MARKED_FOR_DELETE) => WindivertRepairResult::reboot_required(
            "The service is already marked for deletion - reboot, then start the \
             bypass again.",
        ),
        Some(code) => WindivertRepairResult::failed(format!(
            "Could not delete the {DRIVER_SERVICE_NAME} service (Windows error {code})."
        )),
    }
}

/// Non-Windows platforms: nothing to repair.
#[cfg(not(windows))]
pub fn repair_driver(_bin_dir: &Path) -> WindivertRepairResult {
    WindivertRepairResult::nothing_to_repair("The driver repair only applies on Windows.")
}

#[cfg(windows)]
const ERROR_SERVICE_DOES_NOT_EXIST: u32 = 1060;
#[cfg(windows)]
const ERROR_SERVICE_MARKED_FOR_DELETE: u32 = 1072;

/// DELETE generic access right (0x00010000): there is no `SERVICE_DELETE`
/// constant - delete access on a service object is the generic DELETE right.
#[cfg(windows)]
const SERVICE_DELETE_ACCESS: u32 = 0x0001_0000;

/// Reads a NUL-terminated UTF-16 string out of the service-config buffer.
/// Bounded by `max_units` measured from the string pointer, not from the
/// buffer start: `lpBinaryPathName` points well into the buffer, so a bound
/// measured from the start would overrun it on a malformed (non-terminated)
/// string.
#[cfg(windows)]
fn read_config_string(ptr: *const u16, max_units: usize) -> String {
    if ptr.is_null() || max_units == 0 {
        return String::new();
    }
    unsafe {
        let mut len = 0usize;
        while len < max_units && *ptr.add(len) != 0 {
            len += 1;
        }
        let slice = std::slice::from_raw_parts(ptr, len);
        String::from_utf16_lossy(slice)
    }
}

/// Queries the driver service config.
///
/// - `Ok(Some((start_type, binary_path)))` - the service exists.
/// - `Ok(None)` - no such service.
/// - `Err(win32 code)` - the query itself failed.
#[cfg(windows)]
fn query_service_config(service_name: &str) -> Result<Option<(u32, String)>, u32> {
    use windows_sys::Win32::System::Services::{
        CloseServiceHandle, OpenSCManagerW, OpenServiceW, QueryServiceConfigW, SC_MANAGER_CONNECT,
        SERVICE_QUERY_CONFIG,
    };

    let svc_name: Vec<u16> = service_name
        .encode_utf16()
        .chain(std::iter::once(0))
        .collect();
    unsafe {
        let scm = OpenSCManagerW(std::ptr::null(), std::ptr::null(), SC_MANAGER_CONNECT);
        if scm == 0 {
            return Err(windows_sys::Win32::Foundation::GetLastError());
        }
        let service = OpenServiceW(scm, svc_name.as_ptr(), SERVICE_QUERY_CONFIG);
        if service == 0 {
            // Read the error code before any other Win32 call resets it.
            let code = windows_sys::Win32::Foundation::GetLastError();
            let _ = CloseServiceHandle(scm);
            if code == ERROR_SERVICE_DOES_NOT_EXIST {
                return Ok(None);
            }
            return Err(code);
        }
        // Two-call pattern: the first call yields the required buffer size.
        let mut bytes_needed = 0u32;
        let _ = QueryServiceConfigW(service, std::ptr::null_mut(), 0, &mut bytes_needed);
        let result = if bytes_needed == 0 {
            Err(windows_sys::Win32::Foundation::GetLastError())
        } else {
            // QUERY_SERVICE_CONFIGW needs 8-byte alignment; a Vec<u8> only
            // guarantees 1, so allocate u64 words (8-aligned by construction).
            let mut buf = vec![0u64; (bytes_needed as usize).div_ceil(8)];
            let config = buf.as_mut_ptr()
                as *mut windows_sys::Win32::System::Services::QUERY_SERVICE_CONFIGW;
            if QueryServiceConfigW(service, config, bytes_needed, &mut bytes_needed) != 0 {
                let start_type = (*config).dwStartType;
                // Bound the string read by the buffer remainder *from the
                // string pointer*: a non-terminated string must not read
                // past the allocation.
                let buf_start = buf.as_ptr() as usize;
                let buf_len = (bytes_needed as usize).min(buf.len() * std::mem::size_of::<u64>());
                let str_ptr = (*config).lpBinaryPathName as usize;
                let max_units = if str_ptr >= buf_start && str_ptr < buf_start + buf_len {
                    (buf_start + buf_len - str_ptr) / 2
                } else {
                    0
                };
                let path = read_config_string((*config).lpBinaryPathName, max_units);
                Ok(Some((start_type, path)))
            } else {
                Err(windows_sys::Win32::Foundation::GetLastError())
            }
        };
        let _ = CloseServiceHandle(service);
        let _ = CloseServiceHandle(scm);
        result
    }
}

/// Checks whether a service registration currently exists.
///
/// - `Some(true)` - the registration exists. An error other than "does not
///   exist" also counts as existing: a service marked for deletion still
///   answers to its name.
/// - `Some(false)` - definitely gone (`ERROR_SERVICE_DOES_NOT_EXIST`).
/// - `None` - could not tell: the SCM itself was unreachable. Callers must
///   not read this as "gone".
#[cfg(windows)]
fn service_exists(service_name: &str) -> Option<bool> {
    use windows_sys::Win32::System::Services::{
        CloseServiceHandle, OpenSCManagerW, OpenServiceW, SC_MANAGER_CONNECT, SERVICE_QUERY_CONFIG,
    };

    let svc_name: Vec<u16> = service_name
        .encode_utf16()
        .chain(std::iter::once(0))
        .collect();
    unsafe {
        let scm = OpenSCManagerW(std::ptr::null(), std::ptr::null(), SC_MANAGER_CONNECT);
        if scm == 0 {
            return None;
        }
        let service = OpenServiceW(scm, svc_name.as_ptr(), SERVICE_QUERY_CONFIG);
        let found = if service != 0 {
            let _ = CloseServiceHandle(service);
            true
        } else {
            windows_sys::Win32::Foundation::GetLastError() != ERROR_SERVICE_DOES_NOT_EXIST
        };
        let _ = CloseServiceHandle(scm);
        Some(found)
    }
}

/// Checks whether a service is currently running, natively and in-process.
#[cfg(windows)]
pub fn is_service_running(service_name: &str) -> bool {
    use windows_sys::Win32::System::Services::{
        CloseServiceHandle, OpenSCManagerW, OpenServiceW, QueryServiceStatus, SC_MANAGER_CONNECT,
        SERVICE_QUERY_STATUS, SERVICE_RUNNING, SERVICE_START_PENDING, SERVICE_STATUS,
    };

    let svc_name: Vec<u16> = service_name
        .encode_utf16()
        .chain(std::iter::once(0))
        .collect();
    unsafe {
        let scm = OpenSCManagerW(std::ptr::null(), std::ptr::null(), SC_MANAGER_CONNECT);
        if scm == 0 {
            return false;
        }
        let service = OpenServiceW(scm, svc_name.as_ptr(), SERVICE_QUERY_STATUS);
        if service == 0 {
            let _ = CloseServiceHandle(scm);
            return false;
        }
        let mut status: SERVICE_STATUS = std::mem::zeroed();
        let running = QueryServiceStatus(service, &mut status) != 0
            && (status.dwCurrentState == SERVICE_RUNNING
                || status.dwCurrentState == SERVICE_START_PENDING);
        let _ = CloseServiceHandle(service);
        let _ = CloseServiceHandle(scm);
        running
    }
}

/// Gracefully stops a running service, natively and in-process.
#[cfg(windows)]
pub fn stop_service_native(service_name: &str) -> bool {
    use windows_sys::Win32::System::Services::{
        CloseServiceHandle, ControlService, OpenSCManagerW, OpenServiceW, SC_MANAGER_CONNECT,
        SERVICE_CONTROL_STOP, SERVICE_QUERY_STATUS, SERVICE_STATUS, SERVICE_STOP,
    };

    let svc_name: Vec<u16> = service_name
        .encode_utf16()
        .chain(std::iter::once(0))
        .collect();
    unsafe {
        let scm = OpenSCManagerW(std::ptr::null(), std::ptr::null(), SC_MANAGER_CONNECT);
        if scm == 0 {
            return false;
        }
        let service = OpenServiceW(scm, svc_name.as_ptr(), SERVICE_STOP | SERVICE_QUERY_STATUS);
        if service == 0 {
            let _ = CloseServiceHandle(scm);
            return false;
        }
        let mut status: SERVICE_STATUS = std::mem::zeroed();
        let stopped = ControlService(service, SERVICE_CONTROL_STOP, &mut status) != 0;
        let _ = CloseServiceHandle(service);
        let _ = CloseServiceHandle(scm);
        stopped
    }
}

/// Deletes a service registration; `None` on success, else the Win32 code.
#[cfg(windows)]
fn delete_service(service_name: &str) -> Option<u32> {
    use windows_sys::Win32::System::Services::{
        CloseServiceHandle, DeleteService, OpenSCManagerW, OpenServiceW, SC_MANAGER_CONNECT,
    };

    let svc_name: Vec<u16> = service_name
        .encode_utf16()
        .chain(std::iter::once(0))
        .collect();
    unsafe {
        let scm = OpenSCManagerW(std::ptr::null(), std::ptr::null(), SC_MANAGER_CONNECT);
        if scm == 0 {
            return Some(windows_sys::Win32::Foundation::GetLastError());
        }
        let service = OpenServiceW(scm, svc_name.as_ptr(), SERVICE_DELETE_ACCESS);
        if service == 0 {
            let code = windows_sys::Win32::Foundation::GetLastError();
            let _ = CloseServiceHandle(scm);
            if code == ERROR_SERVICE_DOES_NOT_EXIST {
                return None;
            }
            return Some(code);
        }
        let res = DeleteService(service);
        // Capture the error code before CloseServiceHandle (or anything else)
        // has a chance to reset the thread's last-error value.
        let err = if res != 0 {
            None
        } else {
            Some(windows_sys::Win32::Foundation::GetLastError())
        };
        let _ = CloseServiceHandle(service);
        let _ = CloseServiceHandle(scm);
        err
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn base_facts() -> DriverFacts {
        DriverFacts {
            service_exists: true,
            service_start_type: Some(SERVICE_DEMAND_START),
            service_binary_path: Some(r"\??\C:\zapret2\WinDivert64.sys".into()),
            service_path_exists: true,
            expected_path: Some(r"C:\zapret2\WinDivert64.sys".into()),
            expected_file_exists: true,
        }
    }

    #[test]
    fn normalize_strips_nt_prefix_quotes_slashes_and_case() {
        assert_eq!(
            normalize_driver_path(r#""\??\C:\Foo/WinDivert64.sys""#),
            r"c:\foo\windivert64.sys"
        );
        assert_eq!(
            normalize_driver_path(r"\\?\D:\Bar\WinDivert64.sys"),
            r"d:\bar\windivert64.sys"
        );
        assert_eq!(
            normalize_driver_path(r"C:\Baz\WinDivert64.sys\"),
            r"c:\baz\windivert64.sys"
        );
    }

    #[test]
    fn paths_equal_ignores_prefix_case_and_slashes() {
        assert!(driver_paths_equal(
            r"\??\C:\Zapret2\WinDivert64.sys",
            r"c:/zapret2/windivert64.sys"
        ));
        assert!(!driver_paths_equal(
            r"C:\zapret2\WinDivert64.sys",
            r"C:\other\WinDivert64.sys"
        ));
    }

    #[test]
    fn start_type_names_cover_all_values() {
        assert_eq!(start_type_name(0), "boot");
        assert_eq!(start_type_name(1), "system");
        assert_eq!(start_type_name(2), "auto");
        assert_eq!(start_type_name(3), "demand");
        assert_eq!(start_type_name(4), "disabled");
        assert_eq!(start_type_name(99), "unknown");
    }

    #[test]
    fn diagnose_ok_when_service_matches_expected_path() {
        let status = diagnose_driver(&base_facts());
        assert_eq!(status.state, "ok");
        assert_eq!(status.service_start_type.as_deref(), Some("demand"));
        // Display path keeps its case but loses the NT prefix.
        assert_eq!(
            status.service_binary_path.as_deref(),
            Some(r"C:\zapret2\WinDivert64.sys")
        );
    }

    #[test]
    fn diagnose_ok_but_notes_foreign_folder() {
        let mut facts = base_facts();
        facts.service_binary_path = Some(r"C:\Desktop\123\bin\WinDivert64.sys".into());
        let status = diagnose_driver(&facts);
        assert_eq!(status.state, "ok");
        assert!(status.message.contains("another folder"));
        assert!(status
            .message
            .contains(r"C:\Desktop\123\bin\WinDivert64.sys"));
    }

    #[test]
    fn diagnose_not_installed_when_service_absent() {
        let mut facts = base_facts();
        facts.service_exists = false;
        facts.service_start_type = None;
        facts.service_binary_path = None;
        facts.service_path_exists = false;
        let status = diagnose_driver(&facts);
        assert_eq!(status.state, "not_installed");
    }

    #[test]
    fn diagnose_disabled_beats_stale_path() {
        // A disabled service kills the engine even if the path is fine;
        // the disabled verdict must win over the path check.
        let mut facts = base_facts();
        facts.service_start_type = Some(SERVICE_DISABLED);
        facts.service_path_exists = false;
        let status = diagnose_driver(&facts);
        assert_eq!(status.state, "service_disabled");
    }

    #[test]
    fn diagnose_stale_path_when_registered_file_is_gone() {
        let mut facts = base_facts();
        facts.service_path_exists = false;
        let status = diagnose_driver(&facts);
        assert_eq!(status.state, "stale_path");
        assert!(status.message.contains(r"C:\zapret2\WinDivert64.sys"));
    }

    #[test]
    fn diagnose_missing_driver_file_beats_everything() {
        // Even a healthy-looking service cannot save an install whose own
        // WinDivert64.sys is gone (antivirus quarantine), and a missing file
        // outranks every service-side diagnosis too: there is no point
        // repairing a registration for a driver that is gone.
        let mut facts = base_facts();
        facts.expected_file_exists = false;
        let status = diagnose_driver(&facts);
        assert_eq!(status.state, "driver_file_missing");
        assert!(status.message.contains("quarantine"));

        // Same, with the service itself disabled AND pointing at a dead
        // path: still the missing file, not service_disabled/stale_path.
        facts.service_start_type = Some(SERVICE_DISABLED);
        facts.service_path_exists = false;
        let status = diagnose_driver(&facts);
        assert_eq!(status.state, "driver_file_missing");
    }

    #[test]
    fn diagnose_check_failed_when_engine_dir_unknown() {
        let mut facts = base_facts();
        facts.expected_path = None;
        facts.expected_file_exists = false;
        let status = diagnose_driver(&facts);
        assert_eq!(status.state, "check_failed");
    }

    #[test]
    fn verdict_maps_states_and_repair_outcomes() {
        assert_eq!(driver_step_verdict("ok", None), "ok");
        assert_eq!(driver_step_verdict("not_installed", None), "ok");
        assert_eq!(
            driver_step_verdict("service_disabled", Some("repaired")),
            "fixed"
        );
        assert_eq!(
            driver_step_verdict("stale_path", Some("nothing_to_repair")),
            "ok"
        );
        assert_eq!(
            driver_step_verdict("service_disabled", Some("reboot_required")),
            "warn"
        );
        assert_eq!(driver_step_verdict("stale_path", Some("failed")), "error");
        assert_eq!(driver_step_verdict("driver_file_missing", None), "error");
        assert_eq!(driver_step_verdict("check_failed", None), "warn");
    }
}
