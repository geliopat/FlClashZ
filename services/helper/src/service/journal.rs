// Only the service account's private local data directory is used. No path
// is accepted from IPC. A different owner SID gets a separate journal.
use std::fs::{self, File, OpenOptions};
use std::io::{self, Read, Write};
use std::path::{Path, PathBuf};
use std::sync::{Mutex, OnceLock};

const MAX_BYTES: u64 = 2 * 1024 * 1024;
const FILE_COUNT: usize = 4;
static DIRECTORY: OnceLock<PathBuf> = OnceLock::new();
static IO_LOCK: Mutex<()> = Mutex::new(());

pub(super) fn init(owner: &str) -> io::Result<()> {
    if !owner.starts_with("S-1-")
        || owner.len() <= 4
        || !owner[4..].chars().all(|c| c.is_ascii_digit() || c == '-')
    {
        return Err(io::Error::other("Invalid journal owner SID"));
    }
    let root = std::env::var_os("LOCALAPPDATA")
        .map(PathBuf::from)
        .filter(|path| path.is_absolute())
        .ok_or_else(|| io::Error::other("Service local data is unavailable"))?;
    let dir = root.join("FlClashZ").join("service-logs").join(owner);
    fs::create_dir_all(&dir)?;
    DIRECTORY
        .set(dir)
        .map_err(|_| io::Error::other("Journal already initialized"))
}

fn file_path(dir: &Path, index: usize) -> PathBuf {
    dir.join(format!("events-{index}.jsonl"))
}

fn append_at(dir: &Path, line: &[u8], max: u64) -> io::Result<()> {
    if line.len() as u64 + 1 > max {
        return Err(io::Error::other("Journal entry too large"));
    }
    let active = file_path(dir, 0);
    let len = match fs::metadata(&active) {
        Ok(meta) => meta.len(),
        Err(error) if error.kind() == io::ErrorKind::NotFound => 0,
        Err(error) => return Err(error),
    };
    if len + line.len() as u64 + 1 > max {
        let oldest = file_path(dir, FILE_COUNT - 1);
        if oldest.exists() {
            fs::remove_file(oldest)?;
        }
        for index in (0..FILE_COUNT - 1).rev() {
            let from = file_path(dir, index);
            if from.exists() {
                fs::rename(from, file_path(dir, index + 1))?;
            }
        }
    }
    let mut file = OpenOptions::new().create(true).append(true).open(active)?;
    file.write_all(line)?;
    file.write_all(b"\n")?;
    file.flush()
}

pub(super) fn append(line: &[u8]) -> io::Result<()> {
    let dir = DIRECTORY
        .get()
        .ok_or_else(|| io::Error::other("Journal unavailable"))?;
    let _guard = IO_LOCK.lock().unwrap_or_else(|error| error.into_inner());
    append_at(dir, line, MAX_BYTES)
}

/// The service's private per-owner data directory, for state files that live
/// beside the journal.
pub(super) fn directory() -> io::Result<PathBuf> {
    DIRECTORY
        .get()
        .cloned()
        .ok_or_else(|| io::Error::other("Journal unavailable"))
}

/// Drop the retained journal. The directory belongs to the service and its
/// owner SID, so no path is taken from IPC. The active file is truncated
/// rather than removed: a concurrent append then writes into a file that
/// still exists, and `read()` never races a missing handle.
fn clear_at(dir: &Path) -> io::Result<()> {
    for index in 1..FILE_COUNT {
        match fs::remove_file(file_path(dir, index)) {
            Ok(()) => {}
            Err(error) if error.kind() == io::ErrorKind::NotFound => {}
            Err(error) => return Err(error),
        }
    }
    match OpenOptions::new()
        .write(true)
        .truncate(true)
        .open(file_path(dir, 0))
    {
        Ok(mut file) => file.flush(),
        Err(error) if error.kind() == io::ErrorKind::NotFound => Ok(()),
        Err(error) => Err(error),
    }
}

pub(super) fn clear() -> io::Result<()> {
    let dir = DIRECTORY
        .get()
        .ok_or_else(|| io::Error::other("Journal unavailable"))?;
    let _guard = IO_LOCK.lock().unwrap_or_else(|error| error.into_inner());
    clear_at(dir)
}

pub(super) fn read() -> io::Result<String> {
    let dir = DIRECTORY
        .get()
        .ok_or_else(|| io::Error::other("Journal unavailable"))?;
    let guard = IO_LOCK.lock().unwrap_or_else(|error| error.into_inner());
    let mut bytes = Vec::new();
    for index in (0..FILE_COUNT).rev() {
        match File::open(file_path(dir, index)) {
            Ok(file) => {
                let start = bytes.len();
                file.take(MAX_BYTES).read_to_end(&mut bytes)?;
                // A torn final record in a rotated file must not consume the
                // first valid record of the next file.
                if bytes.len() > start && !bytes.ends_with(b"\n") {
                    bytes.push(b'\n');
                }
            }
            Err(error) if error.kind() == io::ErrorKind::NotFound => {}
            Err(error) => return Err(error),
        }
    }
    // The snapshot is complete; decoding cannot affect the archive on disk.
    drop(guard);
    Ok(match String::from_utf8(bytes) {
        Ok(content) => content,
        Err(error) => String::from_utf8_lossy(error.as_bytes()).into_owned(),
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn rotates_without_exceeding_the_limit() {
        let dir = std::env::temp_dir().join(format!(
            "flclashz-journal-{}-{}",
            std::process::id(),
            std::time::SystemTime::now()
                .duration_since(std::time::UNIX_EPOCH)
                .unwrap()
                .as_nanos()
        ));
        fs::create_dir_all(&dir).unwrap();
        for _ in 0..12 {
            append_at(&dir, b"123456789", 16).unwrap();
        }
        assert_eq!(fs::read_dir(&dir).unwrap().count(), FILE_COUNT);
        for entry in fs::read_dir(&dir).unwrap() {
            assert!(entry.unwrap().metadata().unwrap().len() <= 16);
        }
        fs::remove_dir_all(dir).unwrap();
    }

    #[test]
    fn clear_drops_every_retained_file_and_keeps_the_active_one_writable() {
        let dir = std::env::temp_dir().join(format!(
            "flclashz-journal-clear-{}-{}",
            std::process::id(),
            std::time::SystemTime::now()
                .duration_since(std::time::UNIX_EPOCH)
                .unwrap()
                .as_nanos()
        ));
        fs::create_dir_all(&dir).unwrap();
        for _ in 0..12 {
            append_at(&dir, b"123456789", 16).unwrap();
        }
        assert_eq!(fs::read_dir(&dir).unwrap().count(), FILE_COUNT);

        clear_at(&dir).unwrap();

        // Only the active file remains, empty, and appends continue in it.
        let remaining: Vec<_> = fs::read_dir(&dir)
            .unwrap()
            .map(|entry| entry.unwrap())
            .collect();
        assert_eq!(remaining.len(), 1);
        assert_eq!(remaining[0].file_name(), "events-0.jsonl");
        assert_eq!(remaining[0].metadata().unwrap().len(), 0);

        append_at(&dir, b"after-clear", 16).unwrap();
        assert_eq!(fs::read(file_path(&dir, 0)).unwrap(), b"after-clear\n");

        // Clearing an empty or never-created directory stays a no-op.
        clear_at(&dir).unwrap();
        fs::remove_dir_all(dir).unwrap();
    }
}
