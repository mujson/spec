#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""How the schema agrees with the conformance tests: it may refuse no valid file. See README.md."""
import argparse
import collections
import json
from pathlib import Path
import sys

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[1]
TESTS = ROOT / "tests"
sys.path.insert(1, str(TESTS))
from run import patched
import validate

validator = validate.load()


def verdict(data):
    """`validates`, `not JSON`, or the first error."""
    try:
        value = validate.parse(data)
    except (ValueError, RecursionError):
        return "not JSON"
    at, message = next(validator.errors(value), (None, None))
    return "validates" if at is None else f"{at} {message}"


def suite(show_misses):
    refused = []
    files = [path for path in sorted(TESTS.rglob("*.mujson")) if path.parent.name != "refuse"]
    files += sorted((ROOT / "spec/examples").glob("*.mujson"))
    accepted = [(path.relative_to(ROOT), path.read_bytes()) for path in files]
    tests = json.loads((TESTS / "refuse/index.json").read_text("utf-8"))["tests"]
    caught, total, rows = collections.Counter(), collections.Counter(), []
    for test in tests:
        path = TESTS / "refuse" / test["file"]
        if "corrected" in test:
            correct = path.with_name(test["corrected"]).read_bytes()
        else:
            correct = json.dumps(patched(json.loads(path.read_bytes()), test["correction"])).encode()
        accepted.append((f"{test['file']}, corrected", correct))
        found = verdict(path.read_bytes())
        kind = {"validates": "missed", "not JSON": "not JSON"}.get(found, "by the schema")
        total[test["document"]] += 1
        caught[test["document"], kind] += 1
        rows.append((kind, test, found))
    for name, data in accepted:
        found = verdict(data)
        if found != "validates":
            refused.append(f"{name}: {found}")
    print(f"accepted files of the suite: {len(accepted)}, of which the schema refuses {len(refused)}")
    print("refused files of the suite:")
    for document in total:
        print(f"  {document:16} {total[document]:4}, caught by the schema {caught[document, 'by the schema']:4}, "
              f"not JSON {caught[document, 'not JSON']:2}, left to the checker {caught[document, 'missed']:4}")
    if show_misses:
        for kind, test, found in rows:
            if kind == "missed":
                print(f"    {test['document']} {test['section']} {test['file']}: {test['rule']}")
    return refused


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--misses", action="store_true", help="list the refused files that validate")
    wrong = suite(parser.parse_args().misses)
    for line in wrong[:50]:
        print(f"wrongly refused: {line[:400]}")
    return bool(wrong)


if __name__ == "__main__":
    sys.exit(main())
