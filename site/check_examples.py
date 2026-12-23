#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Compares the site with the reference implementation, mujson-rs. See README.md.

- every file of examples/ is accepted by mujson-check, and canonical;
- the playing orders that the pages compute are those of the reference;
- the commands of the page Tools print what the page shows."""
import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from generate.music import play_order  # noqa: E402


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("repository", type=Path, help="a clone of mujson-rs, with its submodule")
    parser.add_argument("--programs", type=Path, help="where mujson-check, mujson-import and examples/conformance are; default: target/release of the clone")
    parser.add_argument("--write", action="store_true", help="write the output of the conformance tests into the text")
    args = parser.parse_args()
    root = args.repository.resolve()
    programs = (args.programs or root / "target/release").resolve()
    wrong = []

    files = sorted((HERE / "examples").rglob("*.mujson"))
    for path in files:
        found = subprocess.run([programs / "mujson-check", "check", path], capture_output=True, text=True).stdout.strip()
        if found.split("\n")[-1] != "canonical":
            wrong.append(f"{path.name}: {found}")
    print(f"{len(files)} files checked")

    routes = [path for path in files if path.parent.name != "songs" and "routes" in json.loads(path.read_text(encoding="utf-8"))["music"]]
    answers = subprocess.run([programs / "examples/conformance", "read"], input="".join(f"{path}\n" for path in routes), capture_output=True, text=True, check=True).stdout
    for path, answer in zip(routes, answers.splitlines(), strict=True):
        expected = [visit["measure"] + 1 for visit in json.loads(answer)["visits"]]
        if (found := play_order(json.loads(path.read_text(encoding="utf-8"))["music"])) != expected:
            wrong.append(f"{path.name}: played {found}, the reference says {expected}")
    print(f"{len(routes)} playing orders compared")

    count, status = 0, 0
    text = (HERE / "text/en/tools.md").read_text(encoding="utf-8")
    shown = HERE / "text/en/tools-check.txt"
    with tempfile.TemporaryDirectory() as scratch:
        env = os.environ | {"PATH": f"{programs}:{os.environ['PATH']}", "PYTHONDONTWRITEBYTECODE": "1"}
        (Path(scratch) / "crates").symlink_to(root / "crates")
        (Path(scratch) / "spec").symlink_to(HERE.parent)
        (Path(scratch) / "target").mkdir()
        (Path(scratch) / "target/release").symlink_to(programs)
        setting = ""
        for block in re.findall(r"^```console\n(.*?)^```", text, re.S | re.M):
            for part in re.split(r"^\$ ", block, flags=re.M)[1:]:
                command, _, wanted = part.partition("\n")
                if command.startswith(("git ", "cd ", "cargo ")):
                    continue
                if re.fullmatch(r"\w+=\S+", command):
                    setting = command + "; "
                    continue
                done = subprocess.run(["bash", "-c", f"{setting}(exit {status}); {command}"], cwd=scratch, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
                status, found, count = done.returncode, done.stdout.decode(), count + 1
                if wanted.strip() == "{{output check}}":
                    if args.write:
                        shown.write_text(found, encoding="utf-8")
                    wanted = shown.read_text(encoding="utf-8")
                if found.rstrip() != wanted.rstrip():
                    wrong.append(f"$ {command}\n--- the page\n{wanted}--- the program\n{found}")
    print(f"{count} commands of the page Tools run")
    sys.exit("\n".join(wrong) or 0)


if __name__ == "__main__":
    main()
