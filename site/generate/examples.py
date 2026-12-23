# SPDX-License-Identifier: MIT OR Apache-2.0
"""The songs of the page Examples, and the comparison with MusicXML and MNX."""
from html import escape
import json
import re

from .markdown import paint
from .music import linked, spans
from .shell import Page
from .texts import SITE, Text, describe, marks


def song(text, name, shows):
    page, site = text.page, text.site
    words = page.words
    example = site.example(f"songs/{name}")
    score = example.score
    meta = score["metadata"]
    who = {role: [c["text"] for c in meta["creators"] if c.get("role") == role] for role in ("composer", "lyricist")}

    def heads(value):
        if isinstance(value, dict):
            return (value.get("note") not in (None, "rest")) + sum(map(heads, value.values()))
        return sum(map(heads, value)) if isinstance(value, list) else 0

    lines, size = example.text.count("\n"), len(example.text.encode()) // 1024
    measures, notes = len(score["music"]["measures"]), heads(score["music"]["measures"])
    by = words["song by"].format(**{role: "; ".join(names) for role, names in who.items()})
    facts = words["song facts"].format(measures=measures, notes=notes, lines=lines, size=size)
    title = meta["movement_title"]
    text.markdown.headings.append((2, name, title))
    pages = sorted(int(path.stem.rpartition("-")[2]) for path in example.path.parent.glob(f"{name}-*.svg"))
    drawings = "".join(f'<div class="score song" tabindex="0">{text.drawings.draw(example.path, f"{title}, {number}", 0.05, number=number)}</div>' for number in pages)
    listing = "".join(f'<span class="l">{paint(line)}</span>' for line in example.text.rstrip("\n").split("\n"))
    file = page.relative(f"files/songs/{name}.mujson")
    return (f'<h2 id="{name}">{escape(title)}</h2><p class="by">{escape(by)}</p><p>{shows} {facts}</p>{drawings}'
            f'<details><summary>{words["whole file"]}</summary><pre class="code whole" tabindex="0">{listing}</pre></details><p><a href="{file}" download>{words["download"]} {name}.mujson</a></p>')


def other_marks(source, kind):
    """What belongs together in a MusicXML or MNX file: notes, signs and lines in the order of the file."""
    found, count = [], {}

    def add(start, end, name):
        found.append((start, end, name))

    def new(name):
        count[name] = count.get(name, 0) + 1
        return f"{name}{count[name]}"

    if kind == "musicxml":
        number, tuplet, slurs, ties, first = None, 0, 0, 0, {}
        for note in re.finditer(r" *<note>.*?</note>\n", source, re.S):
            if "<chord/>" not in note[0]:
                number = new("n")
            ends = []
            if "<time-modification>" in note[0]:
                tuplet += '<tuplet type="start"/>' in note[0]
                ends += [(r"<time-modification>.*?</time-modification>", f"t{tuplet}"), (r"<tuplet [^>]*>", f"t{tuplet}")]
            ends += [(r"<slur [^>]*>", "slur1"), (r"<tied? [^>]*>", "tie1"), *((rf'<lyric number="{verse}">.*?</lyric>', f"{number}v{verse}") for verse in (1, 2))]
            for pattern, name in ends:
                for m in re.finditer(pattern, note[0]):
                    add(note.start() + m.start(), note.start() + m.end(), name)
            at = note.start()
            for line in note[0].splitlines(keepends=True):
                add(at + len(line) - len(line.lstrip()), at + len(line) - 1, number)
                at += len(line)
        for pattern, name in ((r"<key>.*</key>", "key"), (r"<time>.*</time>", "time"), (r"<clef.*</clef>", "clef"), (r"<repeat [^>]*>", "repeat")):
            found += [(m.start(), m.end(), name) for m in re.finditer(pattern, source)]
        found += [(m.start(), m.end(), f"ending{m[1]}") for m in re.finditer(r'<ending number="(\d)"[^>]*>', source)]
        for m in re.finditer(r"<direction>.*?</direction>|<direction [^>]*>.*?</direction>", source, re.S):
            name = "hairpin1" if "<wedge" in m[0] else new("d")
            found += [(m.start() + k.start(), m.start() + k.end(), name) for k in re.finditer(r"\S.*", m[0])]
        return found
    document = json.loads(source)
    names = {}

    def content(rows, pointer):
        for number, item in enumerate(rows):
            here = f"{pointer}/{number}"
            if item.get("type") == "tuplet":
                names[here] = names[f"{here}/inner"] = names[f"{here}/outer"] = new("t")
                content(item["content"], f"{here}/content")
            elif item.get("type") == "grace":
                content(item["content"], f"{here}/content")
            else:
                name = names[here] = new("n")
                names.update({f"{here}/slurs": "slur1", **{f"{here}/notes/{k}/ties": "tie1" for k, _ in enumerate(item.get("notes", ()))},
                              **{f"{here}/lyrics/lines/{verse}": f"{name}v{verse}" for verse in item.get("lyrics", {}).get("lines", {})}})

    for p, part in enumerate(document["parts"]):
        for m, measure in enumerate(part["measures"]):
            here = f"/parts/{p}/measures/{m}"
            names[f"{here}/clefs"] = "clef"
            for s, sequence in enumerate(measure["sequences"]):
                content(sequence["content"], f"{here}/sequences/{s}/content")
            for d, dynamic in enumerate(measure.get("dynamics", ())):
                names[f"{here}/dynamics/{d}"] = "hairpin1" if dynamic["type"] == "gradual" else new("d")
    for m, measure in enumerate(document["global"]["measures"]):
        here = f"/global/measures/{m}"
        names |= {f"{here}/time": "time", f"{here}/key": "key", f"{here}/repeatEnd": "repeat", f"{here}/repeatStart": "repeat"}
        if "ending" in measure:
            names[f"{here}/ending"] = f'ending{measure["ending"]["numbers"][0]}'
    return [(start, end, names[pointer]) for pointer, start, end in spans(source) if pointer in names]


def compare(site, lang):
    words = site.words[lang]
    source, _, closing = site.text(lang, "compare.md").partition("\n---\n")
    intro, *parts = re.split(r"(?m)^## ", source)
    page = Page(site, lang, "compare", intro.split("\n", 1)[0].removeprefix("# "), "")
    text = Text(page)
    head = text.convert(intro)
    page.description = describe(head)
    picks, sections = [], []
    for part in parts:
        line, _, body = part.partition("\n")
        name, tab, label = (word.strip() for word in line.split("|"))
        example = site.example(f"compare/{name}")
        own = linked(example.text, marks(example))
        drawing = text.drawings.draw(example.path, label, 0.0688, links=example.links())
        panes, linked_names = [], [set(re.findall(r'data-link="([^"]+)"', part)) for part in (own, drawing)]
        for kind, title, ending in (("xml", "MusicXML", "musicxml"), ("mnx", "MNX", "mnx.json")):
            other = (SITE / f"examples/compare/{name}.{ending}").read_text(encoding="utf-8")
            shown = linked(other, other_marks(other, ending))
            linked_names.append(set(re.findall(r'data-link="([^"]+)"', shown)))
            panes.append(f'<div class="pane" data-pane="{kind}"><h3>{title}</h3><pre class="code" tabindex="0" aria-label="{title}">{shown}</pre></div>')
            site.output[f"files/compare/{name}.{ending}"] = other
        if any(names != linked_names[0] for names in linked_names):
            raise SystemExit(f"compare/{name}: the files and the drawing do not show the same things: {linked_names}")
        sentence, _, table = body.strip().partition("\n\n")
        picks.append(f'<a href="#{name}">{tab}</a>')
        sections.append(f'<section class="ex link" id="{name}"><h2>{tab}</h2><p>{text.markdown.inline(sentence)}</p><div class="top"><div class="score">{drawing}</div></div>'
                        f'<div class="panes"><div class="pane"><h3>MuJSON</h3><pre class="code" tabindex="0" aria-label="MuJSON">{own}</pre></div><div class="other">{"".join(panes)}</div></div>'
                        f'{text.convert(table)}</section>')
    site.save(page, f'{text.drawings.glyph_table()}<main>{head}<nav class="pick" aria-label="{words["pages"]["examples"]}">{"".join(picks)}</nav>{"".join(sections)}'
                    f'<div class="cap">{text.convert(closing)}</div></main>', "compare")
