#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Runs the conformance tests of the MuJSON format on a program. See README.md."""
import argparse
import copy
import json
from pathlib import Path
import shlex
import subprocess
import sys
import tempfile

TESTS = Path(__file__).resolve().parent
# Lists without an order of their own: sorted before they are compared.
UNORDERED = {"items", "heads", "repeats", "passes", "lyrics", "ossias", "main_voices", "returns", "times", "findings", "values"}


def keys(text):
    return [key.replace("~1", "/").replace("~0", "~") for key in text.split("/")[1:]]


def patched(document, patch):
    """Applies a JSON Patch (RFC 6902) of the operations add, remove and replace."""
    document = copy.deepcopy(document)
    for step in patch:
        *path, last = keys(step["path"])
        row = document
        for key in path:
            row = row[int(key)] if isinstance(row, list) else row[key]
        if isinstance(row, list):
            last = len(row) if last == "-" else int(last)
        if step["op"] == "remove":
            del row[last]
        elif step["op"] == "add" and isinstance(row, list):
            row.insert(last, copy.deepcopy(step["value"]))
        else:
            row[last] = copy.deepcopy(step["value"])
    return document


def normal(value, name=""):
    if isinstance(value, dict):
        return {key: normal(inner, key) for key, inner in value.items()}
    if isinstance(value, list):
        rows = [normal(inner) for inner in value]
        sort = name in UNORDERED and not (name == "passes" and rows and isinstance(rows[0], list))
        return sorted(rows, key=lambda row: json.dumps(row, sort_keys=True)) if sort else rows
    return value


class Program:
    """A command that reads paths from standard input and answers each with one line of JSON."""

    def __init__(self, words):
        self.words = shlex.split(words)
        self.silent = 0  # runs without an answer, until the first answer

    def ask(self, paths):
        paths = list(paths)
        done = subprocess.run(self.words, input="".join(f"{path}\n" for path in paths).encode(), stdout=subprocess.PIPE)
        lines = done.stdout.decode(errors="replace").removesuffix("\n").split("\n")
        if self.silent is not None:
            self.silent = self.silent + 1 if lines == [""] else None
            if self.silent == 20:
                sys.exit(f"{shlex.join(self.words)}: no answer (exit status {done.returncode})")
        if len(lines) != len(paths):
            if len(paths) == 1:
                return [{"verdict": "no answer"}]
            half = len(paths) // 2  # find the file that stops the program
            return self.ask(paths[:half]) + self.ask(paths[half:])
        return [self.decoded(line) for line in lines]

    @staticmethod
    def decoded(line):
        try:
            answer = json.loads(line)
            if isinstance(answer, dict) and "verdict" in answer:
                return answer
        except ValueError:
            pass
        return {"verdict": "no answer"}


def agree(at, found):
    """Whether a program may give `found` as the place of a breach at `at`: one of the pointers is the other or leads to
    it, and `found` does not lead out of the record: the object or value at the last index of `at`."""
    keys = at.split("/")
    record = "/".join(keys[:max((i for i, key in enumerate(keys) if key.isdigit()), default=0) + 1])
    inside = lambda inner, outer: f"{inner}/".startswith(f"{outer}/")
    return inside(found, at) or inside(at, found) and inside(found, record)


def reason(answer):
    rows = answer.get("reasons") or [{}]
    return f"{answer['verdict']}: {rows[0].get('at', '')} {rows[0].get('message', answer.get('message', ''))}"[:160]


class Report:
    def __init__(self):
        self.classes = {}

    def add(self, name, results):
        """Results: (file, None or what is wrong, or a string that begins with `may:` for what is allowed)."""
        self.classes[name] = list(results)

    def show(self, verbose):
        failed = 0
        for name, results in self.classes.items():
            wrong = [(file, what) for file, what in results if what and not what.startswith("may:")]
            allowed = [(file, what[4:]) for file, what in results if what and what.startswith("may:")]
            failed += len(wrong)
            more = f"; {len(allowed)} not found, which is allowed" if allowed else ""
            print(f"{name}: {len(results) - len(wrong)} of {len(results)} pass{more}")
            for file, what in wrong + (allowed if verbose else []):
                print(f"    {file}: {what}")
        return failed


def index(tests, directory):
    return json.loads((tests / directory / "index.json").read_text(encoding="utf-8"))["tests"]


def corrected(tests, folder):
    """(name, path) of the corrected twin of every refused file."""
    for test in index(tests, "refuse"):
        path = tests / "refuse" / test.get("corrected", "")
        if "corrected" not in test:
            document = json.loads((tests / "refuse" / test["file"]).read_text(encoding="utf-8"))
            path = Path(folder, test["file"])
            path.write_text(json.dumps(patched(document, test["correction"]), ensure_ascii=False), encoding="utf-8")
        yield f"refuse/{test['file']}, corrected", path


def accepted(tests, folder):
    """(name, path) of every file that a program must accept."""
    yield from corrected(tests, folder)
    for directory in ("canonical", "content", "presentation", "findings"):
        for test in index(tests, directory):
            for key in ("file", "canonical"):
                if key in test:
                    yield f"{directory}/{test[key]}", tests / directory / test[key]


def acceptance(program, tests, folder):
    names, paths = zip(*accepted(tests, folder))
    for name, answer in zip(names, program.ask(paths)):
        yield name, None if answer["verdict"] == "accept" else reason(answer)


def must_find(role, finder):
    """Whether a program of a role must find what `finder` names: a checker finds everything."""
    return role == "checker" or finder == "content reader" or finder == role


def refusals(program, tests, role, report):
    """Whether the program refuses what it must, and whether it names the place of the breach."""
    rows, found, places = index(tests, "refuse"), [], []
    for test, answer in zip(rows, program.ask(tests / "refuse" / test["file"] for test in rows)):
        name, wanted = f"refuse/{test['file']}", [test["at"], *test.get("also_at", ())]
        refused = answer["verdict"] == "refuse"
        found.append((name, None if refused else f"{'' if must_find(role, test['finder']) else 'may:'}{answer['verdict']}: {test['rule']}"))
        named = [row["at"] for row in answer.get("reasons", ()) if "at" in row]
        if refused and named:
            there = any(agree(at, place) for at in wanted for place in named)
            places.append((name, None if there else f"the breach is at {' or '.join(wanted)}, the program says {', '.join(named)}"))
    report.add(f"{role}, refuses", found)
    if places:
        report.add(f"{role}, place of the breach", places)


def different(wanted, answer):
    """The first field of the expected values that an answer does not have, or has with another value."""
    for name, value in wanted.items():
        if name not in answer:
            return f"no `{name}` in the answer"
        a, b = normal(value, name), normal(answer[name], name)
        if a != b:
            if isinstance(a, list) and isinstance(b, list):
                a, b = next(((x, y) for x, y in zip(a, b) if x != y), (f"{len(a)} entries", f"{len(b)} entries"))
            show = lambda v: json.dumps(v, ensure_ascii=False)[:200]
            return f"`{name}`: expected {show(a)}, got {show(b)}"
    return None


def values(program, tests):
    rows = index(tests, "content")
    for test, answer in zip(rows, program.ask(tests / "content" / test["file"] for test in rows)):
        wanted = json.loads((tests / "content" / test["expected"]).read_text(encoding="utf-8"))
        yield f"content/{test['file']}", different(wanted, answer) if answer["verdict"] == "accept" else reason(answer)


def misordered(wanted, found, objects):
    """The rows of the table of keys whose objects have their keys in another order."""
    try:
        wanted, found = json.loads(wanted), json.loads(found)
    except ValueError:
        return []
    def at(value, pointer):
        for key in keys(pointer):
            value = value[int(key)] if isinstance(value, list) else value[key]
        return list(value)
    result = []
    for row in objects:
        try:
            wrong = [pointer for pointer in row["at"] if at(wanted, pointer) != at(found, pointer)]
        except (LookupError, TypeError, ValueError):
            wrong = row["at"]
        if wrong:
            result.append(f"{row['object']} at {wrong[0] or 'the top'}")
    return result


def writing(program, tests, again):
    rows = index(tests, "canonical")
    for test, answer in zip(rows, program.ask(tests / "canonical" / test["canonical" if again else "file"] for test in rows)):
        name = f"canonical/{test['canonical' if again else 'file']}"
        if answer["verdict"] != "accept":
            yield name, reason(answer)
            continue
        wanted = (tests / "canonical" / test["canonical"]).read_bytes().decode().split("\n")
        found = str(answer.get("canonical")).split("\n")
        line = next((i for i, (a, b) in enumerate(zip(wanted, found)) if a != b), min(len(wanted), len(found)))
        if wanted != found and (rows := misordered("\n".join(wanted), "\n".join(found), test.get("objects", ()))):
            yield name, f"other order of keys: {', '.join(rows)}"
            continue
        yield name, None if wanted == found else f"line {line + 1}: expected {''.join(wanted[line:line + 1])[:120]!r}, got {''.join(found[line:line + 1])[:120]!r}"


def canonicity(program, tests):
    files = {}
    for test in index(tests, "canonical"):
        same = (tests / "canonical" / test["file"]).read_bytes() == (tests / "canonical" / test["canonical"]).read_bytes()
        files |= {test["file"]: same, test["canonical"]: True}
    for (file, wanted), answer in zip(files.items(), program.ask(tests / "canonical" / file for file in files)):
        found = answer.get("canonical")
        yield f"canonical/{file}", None if found is wanted else f"expected canonical {json.dumps(wanted)}, got {json.dumps(found)[:60]}"


def findings(program, tests):
    rows = index(tests, "findings")
    for test, answer in zip(rows, program.ask(tests / "findings" / test["file"] for test in rows)):
        wanted, found = {(row["at"], row["kind"]) for row in test["findings"]}, set()
        for row in answer.get("findings", ()):
            # A program may point at a field of the record.
            at = next((at for at, kind in wanted if kind == row["kind"].lower() and f"{row['at']}/".startswith(f"{at}/")), row["at"])
            found.add((at, row["kind"].lower()))
        missing, extra = sorted(wanted - found), sorted(found - wanted)
        yield f"findings/{test['file']}", ("" + (f"missing {missing} " if missing else "") + (f"extra {extra}" if extra else "")) or None


def presentation(program, tests):
    rows = index(tests, "presentation")
    for test, answer in zip(rows, program.ask(tests / "presentation" / test["file"] for test in rows)):
        wanted = json.loads((tests / "presentation" / test["expected"]).read_text(encoding="utf-8"))
        name = f"presentation/{test['file']}"
        found = answer.get("rules", {}).get(test["rule"])
        yield name, reason(answer) if answer["verdict"] != "accept" else f"no rule `{test['rule']}`" if found is None else different({"values": wanted["values"]}, {"values": found})


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--read", metavar="COMMAND", help="a content reader")
    parser.add_argument("--derive", metavar="COMMAND", help="a presentation reader")
    parser.add_argument("--write", metavar="COMMAND", help="a writer")
    parser.add_argument("--check", metavar="COMMAND", help="a checker")
    parser.add_argument("--tests", type=Path, default=TESTS)
    parser.add_argument("--verbose", action="store_true", help="also name the errors that a reader or writer need not find")
    args = parser.parse_args()
    report, tests = Report(), args.tests.resolve()
    with tempfile.TemporaryDirectory() as folder:
        for role, command in (("content reader", args.read), ("presentation reader", args.derive), ("writer", args.write), ("checker", args.check)):
            if not command:
                continue
            program = Program(command)
            refusals(program, tests, role, report)
            report.add(f"{role}, accepts", acceptance(program, tests, folder))
            if role == "content reader":
                report.add(f"{role}, content", values(program, tests))
            elif role == "presentation reader":
                report.add(f"{role}, values", presentation(program, tests))
            elif role == "writer":
                report.add(f"{role}, canonical form", writing(program, tests, False))
                report.add(f"{role}, canonical form written again", writing(program, tests, True))
            else:
                report.add(f"{role}, canonical or not", canonicity(program, tests))
                report.add(f"{role}, findings", findings(program, tests))
    if not report.classes:
        parser.error("give at least one of --read, --derive, --write and --check")
    sys.exit(1 if report.show(args.verbose) else 0)


if __name__ == "__main__":
    main()
