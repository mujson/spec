#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Compares the Chinese specification, spec/zh/, with the English text, section by section. A section is a heading and
what stands below it, up to the next heading.

spec/zh/sections.json holds, for each Chinese file, the anchors of the English sections that were translated and a hash
of their text. A section whose English text has another hash now is named, and is no error: the English text may move
ahead. In every other section both texts must have the same number, the same count of list items and table rows, the same
blocks of code, comments and `code` spans, and links to the same places.

--record writes the hashes of the English text as it is now, after a translation was brought up to date."""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import re
import sys

sys.dont_write_bytecode = True
from check_links import anchors_in_order, lines

SPEC = Path(__file__).resolve().parents[1] / "spec"
ZH = SPEC / "zh"
RECORD = ZH / "sections.json"
FILES = {name: SPEC / name for name in ("README.md", "core.md", "presentation.md", "canonical.md", "choices.md")} | {
    "conformance.md": SPEC / "../tests/README.md", "schema.md": SPEC / "../schema/README.md", "formal.md": SPEC / "../formal/README.md"}
FILES = {name: path.resolve() for name, path in FILES.items()}  # {Chinese file: English file}


def sections(path):
    """[(anchor, text)] of the sections of a file, in order."""
    text = path.read_text(encoding="utf-8")
    starts = [number - 1 for number, line in lines(text) if re.match(r"#{1,6} ", line)]
    rows = text.split("\n")
    return [(anchor, "\n".join(rows[a:b]).strip()) for anchor, a, b in zip(anchors_in_order(path), starts, [*starts[1:], len(rows)])]


def hash_of(text):
    """The directory `mujson/` of a path does not count: where this repository is a part of another one, its paths have it."""
    return hashlib.sha256(re.sub(r"(?<!github\.com/)\bmujson/", "", text).encode()).hexdigest()[:8]


def recorded():
    return json.loads(RECORD.read_text(encoding="utf-8")) if RECORD.exists() else {}


def changed(name):
    """The anchors of the English sections that are recorded for a Chinese file, but whose text is another now or is gone."""
    now = {anchor: hash_of(text) for anchor, text in sections(FILES[name])}
    return [anchor for anchor, was in recorded()[name].items() if now.get(anchor) != was]


def notice(text):
    """The Chinese title section without its notice that it is a translation: (text, address of the English file)."""
    found = re.search(r"(?m)^> .*\]\(([^)]+)\).*\n?", text)
    return (text[:found.start()] + text[found.end():], found[1]) if found else (text, None)


def parts(text, path, names):
    """What a section and its translation have in common. `names` gives the sections of the Chinese files their English anchors."""
    head, _, body = text.partition("\n")
    prose = re.sub(r"(?ms)^ *```.*?^ *```$", "", body)
    links = []
    for target in re.findall(r"\]\(([^)\s]*)\)", re.sub(r"`[^`]*`", "", text)):
        address, _, anchor = target.partition("#")
        if re.match(r"[a-z]+:", address):
            links.append(target)
            continue
        file = (path.parent / address).resolve() if address else path
        if file.parent == ZH and path.parent != ZH:
            continue  # the English text names its translation
        if file.parent == ZH and file.name in FILES:
            file, anchor = FILES[file.name], names.get((file.name, anchor), anchor)
        links.append(f"{file.relative_to(SPEC.parent)}#{anchor}")
    number = re.match(r"(#+) (?:.*?([A-Z](?=\.)|\d+(?:\.\d+)*)(?=[. ]))?", head)
    return {
        "level and number": (number[1], number[2]),
        "list items": len(re.findall(r"(?m)^ *(?:-|\d+\.) ", prose)),
        "table rows": [len(table.strip().split("\n")) for table in re.findall(r"(?m)(?:^\|.*\n?)+", prose)],
        "blocks of code": re.findall(r"(?ms)^ *```.*?^ *```$", body),
        "comments": Counter(re.findall(r"<!--.*?-->", prose)),
        "code spans": Counter(re.findall(r"(?<!`)`[^`]+`(?!`)", head + "\n" + prose)),
        "links": Counter(links)}


def differences(one, other):
    for what, value in one.items():
        if value == other[what]:
            continue
        if isinstance(value, Counter):
            yield f"{what}: only in English {dict(value - other[what])}, only in Chinese {dict(other[what] - value)}"
        elif what == "blocks of code":
            yield f"{what}: {len(value)} in English, {len(other[what])} in Chinese" + ("" if len(value) != len(other[what]) else ", with other text")
        else:
            yield f"{what}: {value} in English, {other[what]} in Chinese"


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--record", nargs="*", metavar="FILE", help=f"record the sections of these files, or of all: {', '.join(FILES)}")
    args = parser.parse_args()
    record = recorded()
    recording = [name for name in FILES if args.record is not None and name in (args.record or FILES)]
    if args.record and (unknown := set(args.record) - set(FILES)):
        parser.error(f"not a Chinese file: {', '.join(sorted(unknown))}")
    for name in recording:
        record[name] = {anchor: hash_of(text) for anchor, text in sections(FILES[name])}
    chinese = {name: sections(ZH / name) for name in FILES}
    names = {(name, mine): theirs for name in FILES for (mine, _), theirs in zip(chinese[name], record.get(name, ()))}
    errors, behind, count = [], [], 0
    for name, source in FILES.items():
        english, known = dict(sections(source)), record.get(name, {})
        where = source.relative_to(SPEC.parent)
        behind += [f"{where}#{anchor}: a new section" for anchor in english if anchor not in known]
        if len(chinese[name]) != len(known):
            errors.append(f"spec/zh/{name}: {len(chinese[name])} sections, but {len(known)} are recorded")
            continue
        for index, ((_, text), (anchor, was)) in enumerate(zip(chinese[name], known.items())):
            place = f"spec/zh/{name}, {text.partition(chr(10))[0].lstrip('# ')}"
            if index == 0:
                text, address = notice(text)
                if not address or (ZH / address).resolve() != source:
                    errors.append(f"{place}: no line that begins with > and leads to the English text")
            if anchor not in english:
                behind.append(f"{where}#{anchor}: gone or renamed")
            elif hash_of(english[anchor]) != was:
                behind.append(f"{where}#{anchor}: changed")
            else:
                count += 1
                errors += [f"{place}: {what}" for what in differences(parts(english[anchor], source, names), parts(text, ZH / name, names))]
    print(f"{count} sections compared with the English text, {len(behind)} behind it")
    for what in behind:
        print(f"::warning::the Chinese text is behind: {what}")
    if recording and errors:
        errors.append("nothing recorded")
    elif recording:
        RECORD.write_text(json.dumps(record, indent=1) + "\n", encoding="utf-8")
        print(f"recorded: {', '.join(recording)}")
    sys.exit("\n".join(errors) or 0)


if __name__ == "__main__":
    main()
