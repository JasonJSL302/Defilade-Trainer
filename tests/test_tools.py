import contextlib
import hashlib
import io
import json
import plistlib
from pathlib import Path
import tempfile
import unittest

from tools import doctor, repository_guard


class DoctorTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix="private-home-")
        self.addCleanup(self.tmp.cleanup)
        self.app = Path(self.tmp.name) / "Defilade.app"
        self.contents = self.app / "Contents"
        (self.contents / "MacOS").mkdir(parents=True)
        (self.contents / "Resources").mkdir()
        self.exe = self.contents / "MacOS/Defilade"
        self.pack = self.contents / "Resources/Defilade.pck"
        self.exe.write_bytes(b"synthetic executable")
        self.exe.chmod(0o755)
        self.pack.write_bytes(b"synthetic pack")
        self.metadata()

    def metadata(self, **changes):
        data = {
            "CFBundleIdentifier": doctor.GAME_ID,
            "CFBundleExecutable": "Defilade",
            "CFBundleShortVersionString": "0.1.250",
        }
        data.update(changes)
        (self.contents / "Info.plist").write_bytes(plistlib.dumps(data))

    def test_observed_not_supported(self):
        report = doctor.inspect(self.app)
        self.assertEqual(report["status"], "observed_version_only")
        self.assertEqual(report["runtime_support"], "unverified")
        self.assertTrue(all(report["checks"].values()))
        self.assertNotIn("fingerprints", report)

    def test_unknown_version(self):
        self.metadata(CFBundleShortVersionString="0.1.251")
        self.assertEqual(doctor.inspect(self.app)["status"], "unknown_version")

    def test_spoofed_identity(self):
        self.metadata(CFBundleIdentifier="other.app")
        self.assertEqual(doctor.inspect(self.app)["status"], "invalid_installation")

    def test_bad_version_not_leaked(self):
        self.metadata(CFBundleShortVersionString="/Users/private-name")
        report = doctor.inspect(self.app)
        self.assertIsNone(report["game_version"])
        self.assertNotIn("private-name", json.dumps(report))

    def test_malformed_plist(self):
        (self.contents / "Info.plist").write_bytes(b"not a plist")
        self.assertEqual(doctor.inspect(self.app)["status"], "invalid_installation")

    def test_malformed_xml(self):
        (self.contents / "Info.plist").write_bytes(b'<?xml version="1.0"?><plist><dict>')
        self.assertEqual(doctor.inspect(self.app)["status"], "invalid_installation")

    def test_missing_pack(self):
        self.pack.unlink()
        self.assertFalse(doctor.inspect(self.app)["checks"]["resource_pack"])

    def test_not_executable(self):
        self.exe.chmod(0o644)
        self.assertEqual(doctor.inspect(self.app)["status"], "invalid_installation")

    def test_fingerprints_read_only(self):
        before = self.pack.stat()
        report = doctor.inspect(self.app, fingerprint=True)
        self.assertEqual(report["fingerprints"]["resource_pack_sha256"],
                         hashlib.sha256(b"synthetic pack").hexdigest())
        self.assertEqual(before.st_mtime_ns, self.pack.stat().st_mtime_ns)
        self.assertEqual(self.pack.read_bytes(), b"synthetic pack")

    def test_cli_does_not_print_path(self):
        output = io.StringIO()
        with contextlib.redirect_stdout(output):
            status = doctor.main(["--app", str(self.app)])
        self.assertEqual(status, 0)
        self.assertNotIn(self.tmp.name, output.getvalue())
        self.assertEqual(json.loads(output.getvalue())["schema"], 1)

    def test_missing_install_cli_returns_two(self):
        with contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(doctor.main(["--app", str(self.app / "missing")]), 2)


class GuardTests(unittest.TestCase):
    def test_blocks_game_and_private_files(self):
        for name in ("Game.PCK", "x/Foo.app/Contents/a", "x/lib.DYLIB", ".env.local",
                     "SoloTrainer-report.xyz/game.txt", "save-backup/a", "sensitive.pem", "prototype/.godot/cache"):
            with self.subTest(name=name):
                self.assertIsNotNone(repository_guard.violation(name, 1))

    def test_allows_project_source(self):
        for name in ("README.md", ".env.example", "tools/doctor.py", "tests/test_tools.py", "prototype/project.godot"):
            self.assertIsNone(repository_guard.violation(name, 100))

    def test_size_cap(self):
        self.assertIsNotNone(repository_guard.violation("data.txt", 524289))


if __name__ == "__main__":
    unittest.main()
