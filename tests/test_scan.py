import argparse
import importlib.util
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

SPEC = importlib.util.spec_from_file_location("l355scan", Path(__file__).parents[1] / "tools/scan.py")
scan = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(scan)


class ScanTests(unittest.TestCase):
    def test_ipv4(self):
        self.assertEqual(scan.ipv4("192.168.1.50"), "192.168.1.50")
        for bad in ["-h", "999.1.1.1", "1.2.3.4\nnet evil", "localhost", "::1", "0.0.0.0", "127.0.0.1", "224.1.2.3", "255.255.255.255"]:
            with self.subTest(bad=bad), self.assertRaises(argparse.ArgumentTypeError):
                scan.ipv4(bad)

    def test_no_shell_command(self):
        args = scan.command(Path("/path with spaces/scanimage"), "192.168.1.50", Path("x.pnm"), 150)
        self.assertEqual(args[0], str(Path("/path with spaces/scanimage")))
        self.assertIn("epson2:net:192.168.1.50", args)
        self.assertIn("--format=pnm", args)

    def test_real_invocation_with_simulated_backend(self):
        with tempfile.TemporaryDirectory() as work:
            binary = Path(work, "scanimage")
            binary.touch()
            output = Path(work, "output.pnm")

            def backend(args, **kwargs):
                config = Path(kwargs["env"]["SANE_CONFIG_DIR"])
                self.assertEqual((config / "epson2.conf").read_text(), "net 192.168.1.50\n")
                self.assertEqual((config / "dll.conf").read_text(), "epson2\n")
                self.assertNotIn("shell", kwargs)
                kwargs["stdout"].write(b"P6\n1 1\n255\n\x00\x00\x00")
                return subprocess.CompletedProcess(args, 0)

            with patch.object(scan.subprocess, "run", side_effect=backend) as run:
                result = scan.main(["192.168.1.50", "--scanimage", str(binary), "--output", str(output)])
                self.assertEqual(result, 0)
                run.assert_called_once()
                # Existing files must not be overwritten or trigger network traffic.
                run.reset_mock()
                self.assertEqual(scan.main(["192.168.1.50", "--scanimage", str(binary), "--output", str(output)]), 1)
                run.assert_not_called()

    def test_timeout_is_reported(self):
        with tempfile.TemporaryDirectory() as work:
            binary = Path(work, "scanimage")
            binary.touch()
            with patch.object(scan.subprocess, "run", side_effect=subprocess.TimeoutExpired("scanimage", 1)):
                self.assertEqual(scan.main(["192.168.1.50", "--scanimage", str(binary)]), 1)

    def test_invalid_ip_does_not_start_backend(self):
        with patch.object(scan.subprocess, "run") as run:
            with self.assertRaises(SystemExit) as error:
                scan.main(["192.168.1.999"])
            self.assertEqual(error.exception.code, 2)
            run.assert_not_called()

    def test_backend_failure_and_invalid_image(self):
        for status, data, expected in [(3, b"", 3), (0, b"not an image", 1)]:
            with self.subTest(status=status), tempfile.TemporaryDirectory() as work:
                binary = Path(work, "scanimage")
                binary.touch()
                output = Path(work, "output.pnm")

                def backend(args, **kwargs):
                    kwargs["stdout"].write(data)
                    return subprocess.CompletedProcess(args, status)

                with patch.object(scan.subprocess, "run", side_effect=backend):
                    self.assertEqual(scan.main(["192.168.1.50", "--scanimage", str(binary),
                                                "--output", str(output)]), expected)


if __name__ == "__main__":
    unittest.main()
