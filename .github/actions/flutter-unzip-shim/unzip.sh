#!/usr/bin/env bash
# Stand-in for the unzip the windows-latest image 20261207.335 no longer
# ships: Git for Windows dropped unzip (actions/runner-images#15504,
# git-for-windows/git#6585), and subosito's Flutter action setup.sh
# extracts its zip archive with the bare unzip command, so every cold-cache
# setup on Windows exits 127. This shim translates the flags the action
# uses onto the System32 bsdtar, whose libarchive backend reads zip
# archives — the same fallback the action's open fix proposal uses.
# Delete it, and the references to it, once the action extracts without
# unzip upstream.
set -euo pipefail

archive=""
dest=""
while [ $# -gt 0 ]; do
  case "$1" in
    -d)
      dest="$2"
      shift 2
      ;;
    -q | -qq | -o | -n | -N | -j)
      # The action passes -q and -o; the rest are accepted and ignored
      # rather than guessed at — tar's extraction covers their meaning
      # closely enough for the archive the action downloads.
      shift
      ;;
    -*)
      echo "unzip shim: unsupported flag $1" >&2
      exit 64
      ;;
    *)
      archive="$1"
      shift
      ;;
  esac
done

if [ -z "$archive" ] || [ -z "$dest" ]; then
  echo "unzip shim: usage is unzip [-q] [-o] ARCHIVE -d DIR" >&2
  exit 64
fi

mkdir -p "$dest"

# Extract through the bsdtar Windows ships in System32: libarchive reads
# zip archives natively and takes drive-letter paths as they come. A bare
# `tar` would be wrong twice over on the Windows runners — the bash steps
# resolve it to Git for Windows' GNU tar, which cannot read zip at all,
# and GNU tar also parses a drive-letter path as a remote host
# ("tar: Cannot connect to D: resolve failed", exit 128), the exact cliff
# the first shim run hit after the archive finished downloading.
# cygpath --sysdir points at System32 the way the action's open fix
# proposal subosito/flutter-action#409 does.
"$(cygpath --sysdir)/tar.exe" -xf "$archive" -C "$dest"