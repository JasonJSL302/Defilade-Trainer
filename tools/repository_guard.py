"""Check tracked paths for common game binaries, private data and oversized files.

This is a conservative guardrail, not a license audit or secret scanner.
"""
from pathlib import Path, PurePosixPath
import subprocess
import sys

MAX_BYTES = 512 * 1024
FORBIDDEN_SUFFIXES = {
    ".pck", ".dylib", ".so", ".dll", ".exe", ".dmg", ".pkg", ".zip",
    ".7z", ".rar", ".gz", ".tar", ".bin", ".gdc", ".icns", ".glb",
    ".gltf", ".log", ".pem", ".p12", ".key", ".sav",
}
FORBIDDEN_DIR_SUFFIXES = {".app", ".framework"}
FORBIDDEN_NAMES = {"save-backup", "steam-source.txt", ".ds_store", ".godot"}


def violation(name, size):
    parts = PurePosixPath(name.casefold()).parts
    if not parts:
        return "empty path"
    if any(
        p in FORBIDDEN_NAMES
        or p.startswith(("solotrainer-report", "solotrainer-beta4-backup", "._"))
        or any(p.endswith(suffix) for suffix in FORBIDDEN_DIR_SUFFIXES)
        for p in parts
    ):
        return "game, build, or private path"
    if parts[-1].startswith(".env") and parts[-1] != ".env.example":
        return "environment secret file"
    if PurePosixPath(parts[-1]).suffix in FORBIDDEN_SUFFIXES:
        return "binary, archive, or private file"
    if size > MAX_BYTES:
        return "tracked file exceeds 512 KiB"
    return None


def main():
    root = Path(subprocess.check_output(["git", "rev-parse", "--show-toplevel"], text=True).strip())
    entries = subprocess.check_output(["git", "ls-files", "-z", "--stage"], cwd=root)
    failures = []
    for entry in entries.split(b"\0"):
        if not entry:
            continue
        header, name_bytes = entry.split(b"\t", 1)
        mode, oid, stage = header.decode("ascii").split()
        name = name_bytes.decode("utf-8", errors="replace")
        if stage != "0" or mode not in {"100644", "100755"}:
            failures.append((name, "unmerged entry, symlink, or submodule"))
            continue
        size = int(subprocess.check_output(["git", "cat-file", "-s", oid], cwd=root))
        reason = violation(name, size)
        if reason:
            failures.append((name, reason))
    for name, reason in failures:
        print(f"{name!r}: {reason}", file=sys.stderr)
    if failures:
        return 1
    print("Tracked-file guard passed (not a full rights or secret audit).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
