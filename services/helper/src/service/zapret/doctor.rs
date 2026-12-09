//! Conflict scan and the one-click network doctor (Windows).
//!
//! Ported from the zapret2-gui reference: the scan detects third-party DPI
//! bypass software that would fight winws2 for the same packets, and the
//! doctor diagnoses and repairs the common stack problems - orphaned engine
//! processes, the WinDivert driver registration, stale DNS/ARP caches, TCP
//! timestamps (required for reliable desync) and basic outbound connectivity.
//!
//! The scan is read-only: detected third-party software is reported, never
//! terminated, because stopping someone else's program is the user's call.
//! Only our own orphaned engine processes are cleaned automatically.

use serde::{Deserialize, Serialize};
use std::path::Path;
use std::time::Duration;

use super::windivert;

/// A detected third-party DPI bypass conflict. `kind` is `"process"` or
/// `"service"`.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ConflictItem {
    pub name: String,
    pub kind: String,
    pub pid: Option<u32>,
    pub description: String,
}

/// Known conflicting processes: other DPI bypass engines fighting for the
/// same packets. Our own engine names are handled by the orphan cleanup
/// instead, so they are not listed here.
const CONFLICTING_PROCESSES: &[(&str, &str)] = &[
    ("goodbyedpi.exe", "GoodbyeDPI"),
    ("spoofdpi.exe", "SpoofDPI"),
    ("byedpi.exe", "ByeDPI"),
    ("ciadpi.exe", "ByeDPI (ciadpi)"),
];

/// Known conflicting Windows services.
const CONFLICTING_SERVICES: &[(&str, &str)] = &[
    ("zapret", "zapret v1 Windows service"),
    ("GoodbyeDPI", "GoodbyeDPI Windows service"),
];

/// One doctor step result. `status` is `"ok"`, `"fixed"`, `"warn"` or
/// `"error"`.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct DoctorStep {
    pub id: String,
    pub status: String,
    pub message: String,
}

/// The full doctor report.
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct DoctorReport {
    pub success: bool,
    pub steps: Vec<DoctorStep>,
    pub summary: String,
}

impl DoctorReport {
    fn step(id: &str, status: &str, message: impl Into<String>) -> DoctorStep {
        DoctorStep {
            id: id.into(),
            status: status.into(),
            message: message.into(),
        }
    }
}

/// The summary must blame the right part: a broken driver is not a
/// connectivity delay. Pure so the wording is unit-tested.
fn doctor_summary(all_ok: bool, driver_failed: bool, connectivity_failed: bool) -> String {
    if all_ok {
        return "All network services, the kernel driver and basic sockets are healthy.".into();
    }
    if driver_failed && connectivity_failed {
        return "The WinDivert driver needs attention and the network connection is delayed or down.".into();
    }
    if driver_failed {
        return "The WinDivert driver needs attention - see the driver step.".into();
    }
    "Core components are repaired, but the network connection is delayed or down.".into()
}

/// Scans the system for running conflicting processes and Windows services.
/// Completely in-process with zero console window spawns. `active_pid`
/// protects our supervised engine; our own helper and its children are never
/// flagged.
pub fn scan_conflicts(active_pid: Option<u32>) -> Vec<ConflictItem> {
    let mut conflicts = Vec::new();
    #[cfg(windows)]
    {
        let current_pid = std::process::id();
        unsafe {
            use windows_sys::Win32::System::Diagnostics::ToolHelp::{
                CreateToolhelp32Snapshot, Process32FirstW, Process32NextW, PROCESSENTRY32W,
                TH32CS_SNAPPROCESS,
            };
            let snapshot = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
            if snapshot != 0 && snapshot != -1isize {
                let mut entry: PROCESSENTRY32W = std::mem::zeroed();
                entry.dwSize = std::mem::size_of::<PROCESSENTRY32W>() as u32;
                if Process32FirstW(snapshot, &mut entry) != 0 {
                    loop {
                        let pid = entry.th32ProcessID;
                        let parent_pid = entry.th32ParentProcessID;
                        // Never flag ourselves, our active supervised child,
                        // or any process spawned by us.
                        let protected = pid == current_pid
                            || parent_pid == current_pid
                            || Some(pid) == active_pid;
                        if !protected {
                            let len = entry
                                .szExeFile
                                .iter()
                                .position(|unit| *unit == 0)
                                .unwrap_or(entry.szExeFile.len());
                            let image = String::from_utf16_lossy(&entry.szExeFile[..len]);
                            for (target, description) in CONFLICTING_PROCESSES {
                                if image.eq_ignore_ascii_case(target) {
                                    conflicts.push(ConflictItem {
                                        name: image.clone(),
                                        kind: "process".into(),
                                        pid: Some(pid),
                                        description: (*description).into(),
                                    });
                                }
                            }
                        }
                        if Process32NextW(snapshot, &mut entry) == 0 {
                            break;
                        }
                    }
                }
                let _ = windows_sys::Win32::Foundation::CloseHandle(snapshot);
            }
        }
        for (service, description) in CONFLICTING_SERVICES {
            if windivert::is_service_running(service) {
                conflicts.push(ConflictItem {
                    name: (*service).into(),
                    kind: "service".into(),
                    pid: None,
                    description: (*description).into(),
                });
            }
        }
    }
    conflicts
}

/// Runs a system utility without flashing a console window.
#[cfg(windows)]
fn run_quiet(program: &str, args: &[&str]) -> bool {
    use std::os::windows::process::CommandExt;
    let path = std::env::var_os("SystemRoot")
        .map(|root| Path::new(&root).join("System32").join(program))
        .unwrap_or_else(|| Path::new(program).to_path_buf());
    std::process::Command::new(path)
        .creation_flags(0x0800_0000)
        .args(args)
        .output()
        .map(|output| output.status.success())
        .unwrap_or(false)
}

/// The Windows doctor pipeline: conflict scan, orphan cleanup, driver
/// diagnose/repair (skipped while the engine runs), DNS/ARP cache purge, TCP
/// timestamps and outbound connectivity.
#[cfg(windows)]
pub fn run_doctor(bin_dir: &Path, active_pid: Option<u32>, engine_running: bool) -> DoctorReport {
    let mut steps = Vec::new();
    let mut driver_failed = false;
    let mut connectivity_failed = false;

    // 1. Third-party conflict scan (read-only).
    let conflicts = scan_conflicts(active_pid);
    if conflicts.is_empty() {
        steps.push(DoctorReport::step(
            "conflicts",
            "ok",
            "No conflicting DPI bypass software is running.",
        ));
    } else {
        let listed = conflicts
            .iter()
            .map(|item| match item.pid {
                Some(pid) => format!("{} (PID {})", item.name, pid),
                None => format!("{} (service)", item.name),
            })
            .collect::<Vec<_>>()
            .join(", ");
        steps.push(DoctorReport::step(
            "conflicts",
            "warn",
            format!("Conflicting software is running: {listed}. Stop it for the bypass to behave."),
        ));
    }

    // 2. Orphaned engine processes.
    let killed = crate::service::hub::kill_stray_winws2_processes(active_pid);
    steps.push(DoctorReport::step(
        "process_cleanup",
        "ok",
        if killed > 0 {
            format!("Terminated {killed} orphaned engine process(es).")
        } else {
            "No orphaned engine processes found.".into()
        },
    ));

    // 3. WinDivert driver registration. Skipped while the engine runs:
    //    tearing the driver service down from under an active winws2 would
    //    blackhole traffic; stop the bypass and re-run the doctor instead.
    if engine_running {
        steps.push(DoctorReport::step(
            "windivert",
            "warn",
            "Driver check skipped: the bypass engine is running. Stop it and re-run the doctor.",
        ));
    } else {
        let status = windivert::check_driver(bin_dir);
        let (verdict, message) = match status.state.as_str() {
            "service_disabled" | "stale_path" => {
                let repair = windivert::repair_driver(bin_dir);
                let verdict =
                    windivert::driver_step_verdict(&status.state, Some(repair.outcome.as_str()));
                (verdict, repair.message)
            }
            state => (windivert::driver_step_verdict(state, None), status.message),
        };
        if matches!(verdict, "warn" | "error") {
            driver_failed = true;
        }
        steps.push(DoctorReport::step("windivert", verdict, message));
    }

    // 4. Flush the Windows DNS client cache.
    let dns_ok = run_quiet("ipconfig.exe", &["/flushdns"]);
    steps.push(DoctorReport::step(
        "flush_dns",
        if dns_ok { "ok" } else { "warn" },
        if dns_ok {
            "The Windows DNS resolver cache was flushed."
        } else {
            "Could not run ipconfig /flushdns."
        },
    ));

    // 5. Purge the ARP table cache.
    let arp_ok = run_quiet("netsh.exe", &["interface", "ip", "delete", "arpcache"]);
    steps.push(DoctorReport::step(
        "arp_purge",
        if arp_ok { "ok" } else { "warn" },
        if arp_ok {
            "The ARP address cache was purged."
        } else {
            "The ARP cache purge finished with a warning."
        },
    ));

    // 6. TCP timestamps are required for reliable packet desync.
    let ts_ok = run_quiet(
        "netsh.exe",
        &["interface", "tcp", "set", "global", "timestamps=enabled"],
    );
    steps.push(DoctorReport::step(
        "tcp_timestamps",
        if ts_ok { "ok" } else { "warn" },
        if ts_ok {
            "TCP timestamps are enabled (needed for reliable desync)."
        } else {
            "Could not enable TCP timestamps."
        },
    ));

    // 7. Outbound gateway connectivity.
    let connectivity_ok = std::net::TcpStream::connect_timeout(
        &"1.1.1.1:53".parse().expect("static address"),
        Duration::from_secs(2),
    )
    .is_ok();
    if !connectivity_ok {
        connectivity_failed = true;
    }
    steps.push(DoctorReport::step(
        "connectivity",
        if connectivity_ok { "ok" } else { "warn" },
        if connectivity_ok {
            "The gateway and the global internet are reachable."
        } else {
            "No direct TCP response from 1.1.1.1:53 within 2s."
        },
    ));

    let all_ok = !driver_failed && !connectivity_failed;
    let summary = doctor_summary(all_ok, driver_failed, connectivity_failed);
    DoctorReport {
        success: all_ok,
        steps,
        summary,
    }
}

/// Non-Windows platforms: the doctor has nothing to repair.
#[cfg(not(windows))]
pub fn run_doctor(
    _bin_dir: &Path,
    _active_pid: Option<u32>,
    _engine_running: bool,
) -> DoctorReport {
    DoctorReport {
        success: true,
        steps: vec![DoctorReport::step(
            "platform",
            "ok",
            "The Zapret doctor only applies on Windows.",
        )],
        summary: "Not applicable on this platform.".into(),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn summary_blames_the_right_part() {
        assert!(doctor_summary(true, false, false).contains("healthy"));
        let driver = doctor_summary(false, true, false);
        assert!(driver.contains("WinDivert"));
        assert!(!driver.contains("connection"));
        let network = doctor_summary(false, false, true);
        assert!(!network.contains("WinDivert"));
        assert!(network.contains("connection"));
        let both = doctor_summary(false, true, true);
        assert!(both.contains("WinDivert"));
        assert!(both.contains("connection"));
    }

    #[test]
    fn conflicting_sets_exclude_our_own_engine_names() {
        // winws/winws2 are ours: the orphan cleanup owns them, the scan must
        // not report them as third-party conflicts.
        for (name, _) in CONFLICTING_PROCESSES {
            assert!(!name.to_lowercase().starts_with("winws"));
        }
        assert!(CONFLICTING_PROCESSES
            .iter()
            .any(|(name, _)| *name == "goodbyedpi.exe"));
        assert!(CONFLICTING_SERVICES
            .iter()
            .any(|(name, _)| *name == "zapret"));
    }

    #[test]
    fn scan_never_panics_and_returns_structured_items() {
        // Read-only by contract; the shape is what the client parses.
        for item in scan_conflicts(Some(std::process::id())) {
            assert!(item.kind == "process" || item.kind == "service");
            if item.kind == "process" {
                assert!(item.pid.is_some());
            }
        }
    }
}
