"""Read-only inspection of a locally owned Defilade macOS app.

This is not an installer, launcher, or game compatibility guarantee.
No proprietary archive contents are decoded or transferred.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import platform
import plistlib
import re
import stat
import sys
from xml.parsers.expat import ExpatError

GAME_ID = "com.rbgames.defilade"
OBSERVED_VERSIONS = {"0.1.250"}
DEFAULT_APP = Path.home() / "Library/Application Support/Steam/steamapps/common/Defilade/Defilade.app"
MAX_PLIST = 1024 * 1024


def _regular(path):
    info = path.stat()
    if not stat.S_ISREG(info.st_mode) or info.st_size == 0:
        raise ValueError("not a nonempty regular file")
    return info


def _sha256(path):
    _regular(path)
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        before = os.fstat(stream.fileno())
        if not stat.S_ISREG(before.st_mode) or not before.st_size:
            raise ValueError("invalid file")
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(block)
        after = os.fstat(stream.fileno())
    if (before.st_dev, before.st_ino, before.st_size, before.st_mtime_ns) != (
        after.st_dev, after.st_ino, after.st_size, after.st_mtime_ns
    ):
        raise ValueError("file changed while reading")
    return digest.hexdigest()


def inspect(app, fingerprint=False):
    """Return an allowlisted, path-free report, not authorization to install."""
    app = Path(app)
    result = {
        "schema": 1,
        "game_version": None,
        "status": "invalid_installation",
        "runtime_support": "unverified",
        "checks": {"metadata": False, "executable": False, "resource_pack": False},
    }
    try:
        info_path = app / "Contents/Info.plist"
        if _regular(info_path).st_size > MAX_PLIST:
            return result
        with info_path.open("rb") as stream:
            raw = stream.read(MAX_PLIST + 1)
        if len(raw) > MAX_PLIST:
            return result
        info = plistlib.loads(raw)
        if not isinstance(info, dict):
            return result
        version = info.get("CFBundleShortVersionString")
        if (
            info.get("CFBundleIdentifier") != GAME_ID
            or info.get("CFBundleExecutable") != "Defilade"
            or not isinstance(version, str)
            or not re.fullmatch(r"[0-9]{1,6}(?:\.[0-9]{1,6}){2}", version)
        ):
            return result
        result["game_version"] = version
        result["checks"]["metadata"] = True
        executable = app / "Contents/MacOS/Defilade"
        pack = app / "Contents/Resources/Defilade.pck"
        _regular(executable)
        result["checks"]["executable"] = os.access(executable, os.X_OK)
        _regular(pack)
        result["checks"]["resource_pack"] = True
        if not all(result["checks"].values()):
            return result
        if fingerprint:
            result["fingerprints"] = {
                "executable_sha256": _sha256(executable),
                "resource_pack_sha256": _sha256(pack),
            }
    except (OSError, ValueError, TypeError, OverflowError, RecursionError, ExpatError, plistlib.InvalidFileException):
        return result
    result["status"] = (
        "observed_version_only" if version in OBSERVED_VERSIONS else "unknown_version"
    )
    return result


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--app", type=Path, default=DEFAULT_APP, help="Path to the local .app")
    parser.add_argument("--fingerprint", action="store_true", help="Hash both files (may take minutes)")
    args = parser.parse_args(argv)
    report = inspect(args.app, args.fingerprint)
    # Only allowlisted system data, never the selected path or arbitrary plist text.
    report["host_architecture"] = (
        platform.machine() if platform.machine() in {"arm64", "aarch64", "x86_64", "AMD64"} else "other"
    )
    version = platform.mac_ver()[0]
    report["macos_version"] = version if re.fullmatch(r"[0-9]+(?:\.[0-9]+){1,2}", version) else None
    print(json.dumps(report, indent=2, sort_keys=True))
    return 0 if report["status"] == "observed_version_only" else 2


if __name__ == "__main__":
    sys.exit(main())
