import hashlib
import json
from pathlib import Path
import unittest
from urllib.parse import urlparse

ROOT = Path(__file__).parents[1]


class VendorManifestTests(unittest.TestCase):
    def test_downloads_match_script_and_official_domain(self):
        manifest = json.loads((ROOT / "official-packages.json").read_text())
        script = (ROOT / "macos/vendor-install.sh").read_text()
        self.assertEqual(manifest["os"], "macOS 15 (Sequoia)")
        for key in ("print", "scanner_ica"):
            entry = manifest[key]
            self.assertEqual(urlparse(entry["url"]).scheme, "https")
            self.assertEqual(urlparse(entry["url"]).hostname, "download.epson-europe.com")
            self.assertIn(entry["url"], script)
            self.assertIn(entry["sha256"], script)
            self.assertEqual(len(bytes.fromhex(entry["sha256"])), 32)

    def test_local_downloads_if_present(self):
        manifest = json.loads((ROOT / "official-packages.json").read_text())
        for key in ("print", "scanner_ica"):
            entry = manifest[key]
            local = ROOT / "build/official" / Path(urlparse(entry["url"]).path).name
            if local.exists():
                with local.open("rb") as stream:
                    actual = hashlib.file_digest(stream, "sha256").hexdigest()
                self.assertEqual(actual, entry["sha256"])


if __name__ == "__main__":
    unittest.main()
