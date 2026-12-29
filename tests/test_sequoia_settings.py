from pathlib import Path
import unittest

ROOT = Path(__file__).parents[1]
PRINT_SCAN_PANE = "x-apple.systempreferences:com.apple.Print-Scan-Settings.extension"
LEGACY_PANE = "com.apple.preference.printfax"


class SequoiaSettingsPaneTests(unittest.TestCase):
    def test_scripts_open_printers_and_scanners_on_sequoia(self):
        for relative in ("l355.sh", "macos/vendor-install.sh"):
            with self.subTest(script=relative):
                text = (ROOT / relative).read_text(encoding="utf-8")
                self.assertIn(PRINT_SCAN_PANE, text)
                self.assertNotIn(LEGACY_PANE, text)


class PackageIdentityTests(unittest.TestCase):
    def test_builder_uses_vaaqdev_publisher_and_expected_filename(self):
        text = (ROOT / "scripts/build-manager-macos.sh").read_text(encoding="utf-8")
        self.assertIn("dev.vaaqdev.l355.manager", text)
        self.assertNotIn("dev.vaaq.l355", text)
        self.assertIn("Epson-L355-Vaaq-Maintained.pkg", text)


if __name__ == "__main__":
    unittest.main()
