import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / "scripts" / "check_config.py"


class ExportTests(unittest.TestCase):
    def run_case(self, rules, text=None, encoding="utf-8"):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            if text is not None:
                (root / "Core.txt").write_text(text, encoding=encoding)
            config = root / "rules.json"
            config.write_text(json.dumps(rules), encoding="utf-8")
            return subprocess.run([sys.executable, str(SCRIPT), tmp, str(config)],
                                  text=True, capture_output=True)

    def test_windows_export(self):
        result = self.run_case({"Core.txt": ["hostname Core", "ip routing"]},
                               "hostname Core\n ip routing\n", "utf-16")
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_whole_line(self):
        result = self.run_case({"Core.txt": ["ip routing"]}, "no ip routing")
        self.assertEqual(result.returncode, 1)
        self.assertIn("CHECK", result.stdout)

    def test_missing_file(self):
        result = self.run_case({"Core.txt": ["end"]})
        self.assertEqual(result.returncode, 1)
        self.assertIn("MISSING", result.stdout)

    def test_invalid_regex(self):
        self.assertEqual(self.run_case({"Core.txt": ["["]}).returncode, 2)

    def test_path_traversal(self):
        self.assertEqual(self.run_case({"../Core.txt": ["end"]}).returncode, 2)
