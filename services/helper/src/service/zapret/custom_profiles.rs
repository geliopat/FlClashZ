//! User-defined Flowseal-style .bat profiles.
//!
//! Each profile is one .bat file in `<app>/zapret/custom/` whose winws2
//! command line is parsed as data — never executed — by the same parser
//! that handles the bundled Flowseal 2 profiles. The `custom.json` index
//! carries the display metadata. IDs, file names and the engine are always
//! generated server-side: the IPC body supplies only the name, the
//! description and the raw .bat text (zapret2-gui M-5 trust boundary).

use serde::{Deserialize, Serialize};
use std::io::{Error, ErrorKind, Write};
use std::path::{Path, PathBuf};

const INDEX_FILE: &str = "custom.json";
const MAX_PROFILES: usize = 64;
/// A pasted .bat line is a handful of KiB at most; the cap keeps a corrupt
/// or hostile upload away from the engine's command line.
const MAX_PROFILE_BYTES: usize = 64 * 1024;
const MAX_NAME_CHARS: usize = 128;
const MAX_DESCRIPTION_CHARS: usize = 512;

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct CustomProfile {
    pub id: String,
    pub name: String,
    #[serde(default)]
    pub description: String,
    /// `<id>.bat`, generated server-side; never taken from a client body.
    pub file: String,
}

/// The save request body: an empty `id` creates, a known `id` updates.
#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct CustomProfileInput {
    #[serde(default)]
    pub id: String,
    pub name: String,
    #[serde(default)]
    pub description: String,
    /// The complete .bat text (a Flowseal-style winws2 command line).
    pub bat: String,
}

fn custom_dir() -> Result<PathBuf, Error> {
    #[cfg(windows)]
    {
        let helper = std::env::current_exe()?;
        let app_dir = helper
            .parent()
            .ok_or_else(|| Error::other("Helper executable has no parent directory"))?;
        let app_dir = std::fs::canonicalize(app_dir)?;
        let requested = app_dir.join("zapret").join("custom");
        std::fs::create_dir_all(&requested).map_err(|error| {
            Error::other(format!(
                "Cannot create the custom profile directory: {error}"
            ))
        })?;
        let dir = std::fs::canonicalize(&requested).map_err(|error| {
            Error::other(format!("Custom profile directory is unavailable: {error}"))
        })?;
        if !dir.is_dir() || !dir.starts_with(&app_dir) {
            return Err(Error::new(
                ErrorKind::PermissionDenied,
                "Custom profile directory resolves outside the application directory",
            ));
        }
        Ok(dir)
    }
    #[cfg(not(windows))]
    {
        Err(Error::new(
            ErrorKind::Unsupported,
            "Custom Zapret profiles are available only on Windows",
        ))
    }
}

/// Keeps `[A-Za-z0-9_-]`, lowercases, caps at 64 characters. Cyrillic and
/// punctuation-heavy names collapse to the generated fallback instead of
/// smuggling separators into the file name.
pub fn sanitize_id(raw: &str) -> String {
    raw.chars()
        .filter(|c| c.is_ascii_alphanumeric() || *c == '-' || *c == '_')
        .flat_map(|c| c.to_lowercase())
        .take(64)
        .collect()
}

fn read_index(dir: &Path) -> Result<Vec<CustomProfile>, Error> {
    let path = dir.join(INDEX_FILE);
    if !path.is_file() {
        return Ok(Vec::new());
    }
    let content = std::fs::read_to_string(&path)?;
    let profiles: Vec<CustomProfile> = serde_json::from_str(&content)
        .map_err(|error| Error::other(format!("Custom profile index is corrupt: {error}")))?;
    Ok(profiles)
}

fn write_index(dir: &Path, profiles: &[CustomProfile]) -> Result<(), Error> {
    let json = serde_json::to_string_pretty(profiles).map_err(|error| {
        Error::other(format!(
            "Cannot serialize the custom profile index: {error}"
        ))
    })?;
    atomic_write(&dir.join(INDEX_FILE), json.as_bytes())
}

fn profile_file(dir: &Path, profile: &CustomProfile) -> PathBuf {
    dir.join(&profile.file)
}

/// Visible entries only: an index row whose .bat vanished (deleted by hand)
/// never reaches the catalog. The index itself is not rewritten here, so a
/// transient read failure cannot destroy the metadata.
pub fn list() -> Result<Vec<CustomProfile>, Error> {
    let dir = custom_dir()?;
    Ok(read_index(&dir)?
        .into_iter()
        .filter(|profile| profile_file(&dir, profile).is_file())
        .take(MAX_PROFILES)
        .collect())
}

/// The stored profile plus its raw .bat text, for the editor.
pub fn read(id: &str) -> Result<(CustomProfile, String), Error> {
    let dir = custom_dir()?;
    let profile = read_index(&dir)?
        .into_iter()
        .find(|item| item.id == id)
        .ok_or_else(|| Error::new(ErrorKind::NotFound, "Unknown custom Zapret profile"))?;
    let bat = std::fs::read_to_string(profile_file(&dir, &profile))?;
    Ok((profile, bat))
}

fn validate_bat(bat: &str) -> Result<(), Error> {
    if bat.is_empty() {
        return Err(Error::new(
            ErrorKind::InvalidInput,
            "The custom profile command is empty",
        ));
    }
    if bat.len() > MAX_PROFILE_BYTES {
        return Err(Error::new(
            ErrorKind::InvalidInput,
            "The custom profile exceeds the 64 KiB limit",
        ));
    }
    if bat.contains('\0') {
        return Err(Error::new(
            ErrorKind::InvalidInput,
            "The custom profile contains a NUL byte",
        ));
    }
    // Fail at save time, not at launch: the same parser the launch path
    // uses, so a profile that saves is a profile that builds.
    super::parse_custom_profile_args(bat)?;
    Ok(())
}

/// Creates or updates a profile. A new profile gets a server-generated,
/// human-readable id derived from the name; an update must name an existing
/// profile and replaces its metadata and .bat text in place.
pub fn save(input: CustomProfileInput) -> Result<CustomProfile, Error> {
    let name = input.name.trim().to_string();
    if name.is_empty() || name.chars().count() > MAX_NAME_CHARS {
        return Err(Error::new(
            ErrorKind::InvalidInput,
            format!("The profile name must be 1-{MAX_NAME_CHARS} characters"),
        ));
    }
    if input.description.chars().count() > MAX_DESCRIPTION_CHARS {
        return Err(Error::new(
            ErrorKind::InvalidInput,
            format!("The description must be at most {MAX_DESCRIPTION_CHARS} characters"),
        ));
    }
    validate_bat(&input.bat)?;

    let dir = custom_dir()?;
    let mut profiles = read_index(&dir)?;
    if profiles.len() >= MAX_PROFILES && !profiles.iter().any(|item| item.id == input.id) {
        return Err(Error::new(
            ErrorKind::InvalidInput,
            format!("At most {MAX_PROFILES} custom Zapret profiles are supported"),
        ));
    }

    let requested = sanitize_id(&input.id);
    let existing = profiles
        .iter()
        .position(|item| !requested.is_empty() && item.id == requested);
    let (id, file) = match existing {
        Some(position) => {
            // Update: the file name stays pinned to the stored id.
            (
                profiles[position].id.clone(),
                profiles[position].file.clone(),
            )
        }
        None => {
            let stem = if requested.is_empty() {
                sanitize_id(&name)
            } else {
                requested.clone()
            };
            let stem = if stem.is_empty() {
                "custom".to_string()
            } else {
                stem
            };
            // Builtin ids are reserved: a custom profile named "yt4k" must
            // never shadow the builtin catalog entry (the launch path would
            // silently pick the builtin and the catalog would carry two
            // rows with one id).
            let reserved: std::collections::HashSet<String> = super::strategies()
                .into_iter()
                .map(|item| item.id.to_string())
                .collect();
            let mut candidate = stem.clone();
            let mut suffix = 2;
            while profiles.iter().any(|item| item.id == candidate) || reserved.contains(&candidate)
            {
                candidate = format!("{stem}-{suffix}");
                suffix += 1;
            }
            let file = format!("{candidate}.bat");
            (candidate, file)
        }
    };

    atomic_write(&dir.join(&file), input.bat.as_bytes())?;
    let profile = CustomProfile {
        id: id.clone(),
        name,
        description: input.description.trim().to_string(),
        file,
    };
    match profiles.iter().position(|item| item.id == id) {
        Some(position) => profiles[position] = profile.clone(),
        None => profiles.push(profile.clone()),
    }
    write_index(&dir, &profiles)?;
    Ok(profile)
}

pub fn delete(id: &str) -> Result<(), Error> {
    let dir = custom_dir()?;
    let mut profiles = read_index(&dir)?;
    let Some(position) = profiles.iter().position(|item| item.id == id) else {
        return Err(Error::new(
            ErrorKind::NotFound,
            "Unknown custom Zapret profile",
        ));
    };
    let profile = profiles.remove(position);
    // The .bat goes first: a leftover file with no index row is invisible to
    // the catalog and the launch path, while a dangling index row would not
    // be.
    let file = profile_file(&dir, &profile);
    if file.is_file() {
        std::fs::remove_file(&file)?;
    }
    write_index(&dir, &profiles)
}

/// Resolve a launch request: `Some((profile, bat_path))` for a stored
/// profile, `None` for an id that is simply not a custom profile (the
/// caller falls through to the builtin error). The path comes from the
/// storage directory itself, so the launch path and the editor can never
/// disagree about which file a profile is. A corrupt index surfaces as an
/// error rather than a silent miss, so a broken install cannot masquerade
/// as an unknown strategy.
pub fn resolve(id: &str) -> Result<Option<(CustomProfile, PathBuf)>, Error> {
    let dir = custom_dir()?;
    Ok(read_index(&dir)?
        .into_iter()
        .find(|item| item.id == id)
        .filter(|item| profile_file(&dir, item).is_file())
        .map(|item| {
            let path = profile_file(&dir, &item);
            (item, path)
        }))
}

/// Temp-then-replace write, mirroring zapret_lists: the engine never sees a
/// half-written .bat, and a failed move leaves the previous file intact.
fn atomic_write(path: &Path, bytes: &[u8]) -> Result<(), Error> {
    let temp = path.with_extension("bat.tmp");
    {
        let mut file = std::fs::OpenOptions::new()
            .write(true)
            .create_new(true)
            .open(&temp)?;
        file.write_all(bytes)?;
        file.sync_all()?;
    }
    #[cfg(windows)]
    {
        use std::os::windows::ffi::OsStrExt;
        use windows_sys::Win32::Storage::FileSystem::{
            MoveFileExW, MOVEFILE_REPLACE_EXISTING, MOVEFILE_WRITE_THROUGH,
        };
        let from: Vec<u16> = temp.as_os_str().encode_wide().chain(Some(0)).collect();
        let to: Vec<u16> = path.as_os_str().encode_wide().chain(Some(0)).collect();
        let moved = unsafe {
            MoveFileExW(
                from.as_ptr(),
                to.as_ptr(),
                MOVEFILE_REPLACE_EXISTING | MOVEFILE_WRITE_THROUGH,
            )
        };
        if moved == 0 {
            let error = Error::last_os_error();
            let _ = std::fs::remove_file(&temp);
            return Err(error);
        }
    }
    #[cfg(not(windows))]
    {
        std::fs::rename(&temp, path)?;
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn sanitize_id_keeps_only_safe_characters() {
        assert_eq!(sanitize_id("My Profile #2"), "myprofile2");
        assert_eq!(sanitize_id("a-b_c"), "a-b_c");
        assert_eq!(sanitize_id("Мой профиль"), "");
        assert_eq!(sanitize_id(""), "");
        assert_eq!(sanitize_id(&"x".repeat(100)).len(), 64);
    }

    #[test]
    fn bat_validation_rejects_garbage_before_the_engine_sees_it() {
        assert!(validate_bat("").is_err(), "empty");
        assert!(validate_bat("del /q C:\\").is_err(), "no winws2 command");
        assert!(
            validate_bat(&"x".repeat(MAX_PROFILE_BYTES + 1)).is_err(),
            "oversize"
        );
        assert!(
            validate_bat("start winws2.exe --wf-tcp=443 ^\n--filter-tcp=443 bogus").is_err(),
            "non-flag argument",
        );
        assert!(
            validate_bat(
                "start \"zapret\" /min \"%BIN%winws2.exe\" --wf-tcp=443 \
                 --filter-tcp=443 --hostlist=%LISTS%list-general.txt"
            )
            .is_ok(),
            "valid Flowseal-style line",
        );
    }
}
