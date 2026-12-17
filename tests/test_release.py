import importlib.util
from pathlib import Path
import tempfile
import unittest

spec = importlib.util.spec_from_file_location("release", Path(__file__).parents[1] / "scripts/release.py")
release = importlib.util.module_from_spec(spec)
spec.loader.exec_module(release)

class ReleaseTests(unittest.TestCase):
    def test_roundtrip(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            source = root / "test.iso"
            source.write_bytes(bytes(range(251)) * 13)
            parts = root / "parts"
            release.split(source, parts, 1000)
            release.join(parts / "test.iso.json")
            self.assertEqual(source.read_bytes(), (parts / "test.iso").read_bytes())
    def test_corruption(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            source = root / "test.iso"
            source.write_bytes(b"x" * 100)
            parts = root / "parts"
            release.split(source, parts, 32)
            (parts / "test.iso.part001").write_bytes(b"y" * 32)
            with self.assertRaises(ValueError):
                release.join(parts / "test.iso.json")
            self.assertFalse((parts / "test.iso").exists())
            self.assertFalse((parts / "test.iso.partial").exists())

