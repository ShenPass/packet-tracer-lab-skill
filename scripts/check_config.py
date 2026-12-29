"""Check whole IOS lines in exported configs. Exit 0 pass, 1 mismatch, 2 invalid input."""
import argparse
import json
import re
import sys
from pathlib import Path


def check(root, rules):
    if not isinstance(rules, dict) or not rules or not root.is_dir():
        raise ValueError("need an export directory and a nonempty rules object")
    failed = False
    for filename, tests in rules.items():
        if not re.fullmatch(r'[\w.-]+\.txt', filename) or not isinstance(tests, list) or not tests:
            raise ValueError("invalid filename or empty rules")
        for test in tests:
            if not isinstance(test, str) or not test.strip():
                raise ValueError("expected a nonempty regex")
            re.compile(test)
        path = root / filename
        if path.is_symlink() or not path.is_file():
            print("MISSING", filename)
            failed = True
            continue
        data = path.read_bytes()
        encoding = "utf-16" if data.startswith((b'\xff\xfe', b'\xfe\xff')) else "utf-8-sig"
        lines = [s.strip() for s in data.decode(encoding, errors="replace").splitlines()]
        absent = [i for i, pattern in enumerate(tests, 1)
                  if not any(re.fullmatch(pattern, line) for line in lines)]
        if absent:
            failed = True
            print("CHECK", filename, "missing rule numbers", absent)
        else:
            print("PASS", filename)
    return int(failed)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("exports", type=Path)
    parser.add_argument("rules", type=Path)
    args = parser.parse_args()
    try:
        sys.exit(check(args.exports, json.loads(args.rules.read_text(encoding="utf-8-sig"))))
    except (OSError, ValueError, re.error) as error:
        parser.error(str(error))
