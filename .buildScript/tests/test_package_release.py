import importlib.util
from pathlib import Path
import tempfile
import unittest
import zipfile


SCRIPT = Path(__file__).resolve().parents[1] / "package_release.py"
SPEC = importlib.util.spec_from_file_location("package_release", SCRIPT)
RELEASE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(RELEASE)


class ReleasePackagingTest(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory()
        self.addCleanup(self.temporary.cleanup)
        self.root = Path(self.temporary.name)
        self.artifacts = self.root / "artifacts"
        self.output = self.root / "dist"
        for platform, filename in RELEASE.PACKAGES.items():
            folder = self.artifacts / platform
            folder.mkdir(parents=True)
            (folder / filename).write_bytes(f"installer-{platform}".encode())

    def test_packages_all_six_installers_without_changing_their_contents(self):
        packages = RELEASE.package_release(self.artifacts, self.output, "V6.1.3")
        self.assertEqual(len(packages), 6)
        self.assertEqual(len(list(self.output.iterdir())), 6)
        for platform, filename in RELEASE.PACKAGES.items():
            package = self.output / f"Jsxposedx_v6.1.3_{platform}.zip"
            with zipfile.ZipFile(package) as archive:
                self.assertEqual(archive.namelist(), [filename])
                self.assertEqual(
                    archive.read(filename),
                    (self.artifacts / platform / filename).read_bytes(),
                )
                self.assertIsNone(archive.testzip())

    def test_missing_installer_prevents_packaging(self):
        next(self.artifacts.rglob("*.apk")).unlink()
        with self.assertRaisesRegex(ValueError, "Expected one"):
            RELEASE.package_release(self.artifacts, self.output, "V6.1.3")
        self.assertFalse(self.output.exists())

    def test_duplicate_installer_prevents_packaging(self):
        source = next(self.artifacts.rglob("*.apk"))
        (self.artifacts / source.name).write_bytes(source.read_bytes())
        with self.assertRaisesRegex(ValueError, "found 2"):
            RELEASE.package_release(self.artifacts, self.output, "V6.1.3")

    def test_existing_output_cannot_leak_raw_installers_into_a_release(self):
        self.output.mkdir()
        (self.output / "unexpected.apk").write_bytes(b"old installer")
        with self.assertRaisesRegex(ValueError, "must be empty"):
            RELEASE.package_release(self.artifacts, self.output, "V6.1.3")


if __name__ == "__main__":
    unittest.main()
