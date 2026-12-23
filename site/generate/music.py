# SPDX-License-Identifier: MIT OR Apache-2.0
"""Example files on a page: pieces of them as code, their drawings, and what belongs together in both."""
from fractions import Fraction
from html import escape
import json
import re

from .markdown import paint

NAMED_VALUES = {"maxima": 32, "long": 16, "breve": 8}


def spans(text):
    """Every value of a JSON text with its place: (pointer, start, end). A field begins with its name."""
    found, at = [], 0

    def space():
        nonlocal at
        while text[at] in " \n\r\t":
            at += 1

    def string():
        nonlocal at
        start, at = at, at + 1
        while text[at] != '"':
            at += 2 if text[at] == "\\" else 1
        at += 1
        return json.loads(text[start:at])

    def value(pointer, start):
        nonlocal at
        if text[at] == '"':
            string()
        elif text[at] in "{[":
            array, at = text[at] == "[", at + 1
            space()
            count = 0
            while text[at] not in "]}":
                begin = at
                if array:
                    step, count = count, count + 1
                else:
                    step = string()
                    space()
                    at += 1
                    space()
                value(f"{pointer}/{step}", begin)
                space()
                if text[at] == ",":
                    at += 1
                    space()
            at += 1
        else:
            at = re.compile(r"[^\s,\]}]+").match(text, at).end()
        found.append((pointer, start, at))

    space()
    value("", at)
    return found


def walk(items, measure, pointer, at=Fraction(0), scale=Fraction(1)):
    """Each item with its place in the file, its position and its duration (core, Sections 7.1 and 7.4)."""
    for number, item in enumerate(items):
        here = f"{pointer}/{number}"
        if "tuplet" in item:
            actual, normal = map(int, item["tuplet"].split(":"))
            at = yield from walk(item["items"], measure, f"{here}/items", at, scale * Fraction(normal, actual))
            continue
        if "space" in item:
            length = Fraction(item["space"]) * scale
        elif item["type"] == "measure":
            length = measure
        else:
            kind = item["type"]
            length = Fraction(NAMED_VALUES[kind]) if kind in NAMED_VALUES else Fraction(4, int(kind))
            length *= (2 - Fraction(1, 2 ** item.get("dots", 0))) * scale
        yield item, here, at, length
        at += length
    return at


def midi(name):
    """The key number of a pitch (core, Section 7.2)."""
    letter, sign, octave = re.fullmatch(r"([A-G])(##|#|bb|b)?(-?\d+)", name).groups()
    return 12 * (int(octave) + 1) + [0, 2, 4, 5, 7, 9, 11]["CDEFGAB".index(letter)] + {None: 0, "#": 1, "##": 2, "b": -1, "bb": -2}[sign]


def play_order(music):
    """The numbers of the measures, from 1, in the order in which they are played; for scores whose jumps leave and arrive
    at the ends of measures (core, Section 11.4)."""
    ids = {measure["id"]: number for number, measure in enumerate(music["measures"]) if "id" in measure}
    routes = music.get("routes", {})
    repeats = [{"first": ids[r["measures"][0]], "last": ids[r["measures"][1]], "rounds": r.get("rounds", 2),
                "endings": [(ids[e["measures"][0]], ids[e["measures"][1]], e["times"]) for e in r.get("endings", [])]} for r in routes.get("repeat", [])]
    for r in repeats:
        r["rounds"] = max(n for *_, times in r["endings"] for n in times) if r["endings"] else r["rounds"]
        r["pass"], r["once"] = 0, False

    def cut(place):  # the number of the measure after it
        return ids[place.removesuffix("@end")] + place.endswith("@end")

    places = {"start": 0, "end": len(music["measures"])} | {target["id"]: cut(target["at"]) for target in routes.get("target", []) if "id" in target}
    jumps = [{"at": cut(j["at"]), "end": j["at"].endswith("@end"), "to": places[j["to"] if isinstance(j["to"], str) else j["to"]["target"]], "arrivals": 0,
              "times": j.get("times", [1]), "back": j["to"] != "end", "con": j.get("replica") == "con"} for j in routes.get("jump", [])]
    order, i = [], 0

    def arrive(at, end):
        taken = None
        for jump in jumps:
            if (jump["at"], jump["end"]) == (at, end):
                jump["arrivals"] += 1
                if taken is None and jump["arrivals"] in jump["times"]:
                    taken = jump
        return taken

    while i < len(music["measures"]):
        for r in repeats:
            if i == r["first"] and not r["pass"]:
                r["pass"] = r["rounds"] if r["once"] else 1
        skipped = next((last for r in repeats for first, last, times in r["endings"] if first == i and r["pass"] not in times), None)
        if skipped is not None:
            i = skipped + 1
            continue
        jump = arrive(i, False)
        if not jump:
            order.append(i + 1)
            jump = arrive(i + 1, True)
        if jump:
            for r in repeats:
                if jump["back"] and jump["to"] <= i and r["first"] <= i:
                    r["once"] = not jump["con"]
                r["pass"] = 0
            i = jump["to"]
            continue
        for r in sorted(repeats, key=lambda r: -r["first"]):
            if r["pass"] and i in {r["last"], *(last for _, last, _ in r["endings"])}:
                if r["pass"] < r["rounds"]:
                    r["pass"] += 1
                    i = r["first"] - 1
                    break
                r["pass"] = 0
        i += 1
    return order


class Example:
    """A file of examples/ with its drawing."""

    def __init__(self, path):
        self.path = path
        self.name = path.stem
        self.text = path.read_text(encoding="utf-8")
        self.score = json.loads(self.text)

    def cut(self, first, which=0):
        """The field or record that begins with `first`, moved to the margin: (text, number of its first line)."""
        found = sorted({(start, end) for _, start, end in spans(self.text) if self.text.startswith(first, start)})
        if len(found) <= which:
            raise SystemExit(f"{self.path.name}: nothing begins with {first!r}")
        start, end = found[which]
        line = self.text.rfind("\n", 0, start) + 1
        margin = len(self.text[line:]) - len(self.text[line:].lstrip(" "))
        return "\n".join(row if number == 0 else row[margin:] for number, row in enumerate(self.text[start:end].split("\n"))), self.text.count("\n", 0, start)

    def positions(self):
        """{pointer of an item: (number of its voice, position)}."""
        found, length = {}, None
        for number, measure in enumerate(self.score["music"]["measures"]):
            if "time" in measure:
                top, low = map(int, measure["time"].split("/"))
                length = Fraction(4 * top, low)
            for row, (voice, items) in enumerate(measure.get("voices", {}).items()):
                for item, here, at, _ in walk(items, Fraction(measure.get("length", length)), f"/music/measures/{number}/voices/{voice}"):
                    if "space" not in item:
                        found[here] = row, str(at)
        return found

    def links(self):
        """{pointer: name} for what a reader can point at; the parts of a chord have the name of the chord."""
        found, count = {}, {}

        def new(kind):
            count[kind] = count.get(kind, 0) + 1
            return f"{kind}{count[kind]}"

        def items(rows, pointer):
            for number, item in enumerate(rows):
                here = f"{pointer}/{number}"
                if "tuplet" in item:
                    found[here] = new("t")
                    items(item["items"], f"{here}/items")
                elif "space" not in item:
                    items(item.get("graces", []), f"{here}/graces")
                    found[here] = new("n")
                    for head, _ in enumerate(item.get("chord", [])):
                        found[f"{here}/chord/{head}"] = found[here]
                    items(item.get("tail_graces", []), f"{here}/tail_graces")

        music = self.score["music"]
        for number, measure in enumerate(music["measures"]):
            here = f"/music/measures/{number}"
            found |= {f"{here}/time": "time", f"{here}/context/clef": "clef", f"{here}/context/key": "key"}
            for voice, rows in measure.get("voices", {}).items():
                items(rows, f"{here}/voices/{voice}")
            for row, _ in enumerate(measure.get("directions", {}).get("dynamic", [])):
                found[f"{here}/directions/dynamic/{row}"] = new("d")
        for kind, rows in music.get("spans", {}).items():
            for row, _ in enumerate(rows):
                found[f"/music/spans/{kind}/{row}"] = new(kind)
        for r, repeat in enumerate(music.get("routes", {}).get("repeat", [])):
            found[f"/music/routes/repeat/{r}/measures"] = found[f"/music/routes/repeat/{r}"] = "repeat"
            for row, _ in enumerate(repeat.get("endings", [])):
                found[f"/music/routes/repeat/{r}/endings/{row}"] = new("ending")
        names = {}
        for pointer, name in found.items():
            value = self.at(pointer)
            if isinstance(value, dict) and "id" in value:
                names[value["id"]] = name
        for part, lines in self.score.get("lyrics", {}).items():
            for n, line in enumerate(lines):
                for w, word in enumerate(line["words"]):
                    for s, syllable in enumerate(word):
                        found[f"/lyrics/{part}/{n}/words/{w}/{s}"] = f"{names[syllable['note_id']]}v{n + 1}"
        for table, rows in self.score.get("appearance", {}).items():
            for row, style in enumerate(rows if isinstance(rows, list) else []):
                if style.get("of") in names:
                    found[f"/appearance/{table}/{row}"] = names[style["of"]]
        return found

    def at(self, pointer):
        value = self.score
        for step in pointer.split("/")[1:]:
            if isinstance(value, dict) and step not in value:
                return None
            value = value[int(step) if isinstance(value, list) else step]
        return value


def linked(text, marks, first=0, last=None):
    """Lines `first` to `last` of a text as code. `marks`: (start, end, name); a mark that is a whole line, or the beginning
    of a record that goes on below, marks the line."""
    out, start = [], 0
    lines = text.rstrip("\n").split("\n")
    margin = min(len(line) - len(line.lstrip()) for line in lines[first:last])
    for number, line in enumerate(lines):
        end = start + len(line)
        if first <= number < (last or len(lines)):
            body = start + len(line) - len(line.lstrip())
            whole = next((name for a, b, name in marks if a == body and b >= end - 1), None)
            inner, at = "", body
            for a, b, name in sorted(marks):
                if a >= at and b <= end and not (a == body and b >= end - 1):
                    inner += paint(text[at:a]) + f'<span data-link="{name}">{paint(text[a:b])}</span>'
                    at = b
            inner += paint(text[at:end])
            link = f' data-link="{whole}" tabindex="0"' if whole else ""
            out.append(f'<span class="l" style="--i:{body - start - margin}"{link}>{inner}</span>')
        start = end + 1
    return "".join(out)


class Drawings:
    """The drawings of one page. They share their glyphs, which stand once at the beginning of the page."""

    def __init__(self):
        self.glyphs = {}

    def glyph_table(self):
        if not self.glyphs:
            return ""
        return '<svg class="glyphs" aria-hidden="true"><defs>' + "".join(body for _, body in sorted(self.glyphs.items())) + "</defs></svg>"

    def draw(self, path, label, scale=0.07, marks=(), links=None, numbers=None, rows=None, number=None):
        """`marks`: pointers of what is shown in colour; `links`: {pointer: name}; `numbers`: {pointer: (row, text)} to print
        under the notes; `rows`: {row: (height, name)}; `number`: of the page, for a longer piece."""
        text = (path.with_suffix(".svg") if number is None else path.with_name(f"{path.stem}-{number}.svg")).read_text(encoding="utf-8")
        head, defs, body = re.fullmatch(r"(<svg [^>]*>)<defs>(.*)</defs>(.*)</svg>\s*", text, re.S).groups()
        for glyph in re.findall(r"<path [^>]*/>|<g [^>]*>.*?</g>", defs, re.S):
            self.glyphs[re.search(r' id="(g\w+)"', glyph)[1]] = glyph
        left, top, width, height = (float(v) for v in re.search(r'viewBox="([^"]*)"', head)[1].split())
        if numbers:
            extra = ""
            for pointer, (row, words) in numbers.items():
                note = body[body.index(f'data-at="{pointer}"'):]
                x = int(re.search(r"<use [^>]*translate\((\d+)", note)[1])
                extra += f'<text class="at" x="{x + 115}" y="{(rows or {0: (1900, "")})[row][0]}" text-anchor="middle">{words}</text>'
            for y, name in (rows or {}).values():
                extra += f'<text class="at name" x="0" y="{y}">{name}</text>'
            body = re.sub(r"(<g transform=[^>]*>)", lambda m: m[1] + extra, body, count=1)
            height = max(height, max(y for y, _ in (rows or {0: (1900, "")}).values()) + 500 + 90 - top)

        def at(match):
            pointer = match[1]
            name = (links or {}).get(pointer, pointer if pointer in ("clef", "key", "time") and links else None)
            return (f' data-link="{name}"' if name else "") + (' class="on"' if pointer in marks else "")

        body = re.sub(r' data-at="([^"]*)"', at, body)
        body = re.sub(r"<g>((?:(?!<g\b).)*?)</g>", r"\1", body, flags=re.S)
        return (f'<svg role="img" aria-label="{escape(label)}" viewBox="{left:.0f} {top:.0f} {width:.0f} {height:.0f}" width="{width * scale:.0f}" '
                f'height="{height * scale:.0f}" fill="currentColor" stroke="currentColor">{body}</svg>')
