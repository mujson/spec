# SPDX-License-Identifier: MIT OR Apache-2.0
"""The texts of text/ on their pages: Markdown with directives {{…}}, which put scores, pieces of files, computed values and
links into it. And what all pages with a text need."""
from html import unescape
import json
from pathlib import Path
import re

from .markdown import Markdown, code
from .music import Drawings, linked, midi, play_order, spans, walk
from .shell import ADDRESS, contents, plain

SITE = Path(__file__).resolve().parents[1]
REPOSITORY = SITE.parent


class Text:
    """A text of text/ on its page: Markdown with directives {{…}}."""

    def __init__(self, page, folder="", anchors=None):
        self.page, self.site, self.folder = page, page.site, folder
        self.drawings = Drawings()
        self.markdown = Markdown(page.link, self.block, self.inside, anchors=anchors)

    def convert(self, text):
        return self.markdown.convert(text)

    def example(self, name):
        return self.site.example(name if "/" in name else f"{self.folder}/{name}")

    def inside(self, call):
        name, _, rest = call.partition(" ")
        site, lang = self.page.site, self.page.lang
        if name == "rule":
            return rule_link(self.page, rest)
        if name == "count":
            return str(site.count(rest))
        if name == "version":
            return str(site.version)
        if name == "length":
            *_, (_, _, _, length) = walk([json.loads(rest)], None, "")
            return str(length)
        if name == "midi":
            return str(midi(rest))
        if name == "played":
            return site.words[lang]["comma"].join(map(str, play_order(self.example(rest).score["music"])))
        if name == "schema":
            return site.schema_source["$id"] if rest == "address" else self.page.relative(site.schema_source["$id"].removeprefix(ADDRESS + "/"))
        raise SystemExit(f"{self.page.address}: unknown directive {call!r}")

    def block(self, call):
        name, _, rest = call.partition(" ")
        words = self.page.words
        if name == "score":
            return self.score(rest)
        if name == "scores":
            return f'<div class="pair">{"".join(map(self.score, rest.split()))}</div>'
        if name == "caption":
            return f'<p class="cap">{self.markdown.inline(rest)}</p>'
        if name == "cut":
            key, _, first = rest.partition(" ")
            example, link = self.example(key), first.startswith("link ")
            first, which = re.fullmatch(r"(.*?)(?: #(\d+))?", first.removeprefix("link ")).groups()
            piece, start = example.cut(first, int(which or 0))
            if not link:
                return code(piece)
            return f'<pre class="code" tabindex="0">{linked(example.text, marks(example), start, start + piece.count(chr(10)) + 1)}</pre>'
        if name == "fields":
            links = (f'<a href="{self.page.link(field_target(self.site, field))}"><code>{field.partition(".")[2]}</code></a>' for field in rest.split())
            return f'<p>{words["fields"]}{words["colon"]}{words["comma"].join(links)}</p>'
        if name == "rules":
            return f'<p>{words["rules"]}{words["colon"]}{words["comma"].join(rule_link(self.page, rule) for rule in rest.split())}</p>'
        if name == "song":
            from .examples import song
            return song(self, *rest.split(" ", 1))
        if name == "spec":
            return "<ul>" + "".join(f'<li><a href="{self.page.relative("spec/examples/" + path.name)}">{path.name}</a></li>' for path in self.site.spec_examples) + "</ul>"
        if name == "repository":
            text = (REPOSITORY / "README.md").read_text(encoding="utf-8")
            return text[text.index("| Part | Licence |"):].split("\n\n")[0].rstrip()
        raise SystemExit(f"{self.page.address}: unknown directive {call!r}")

    def score(self, rest):
        call = re.fullmatch(r"(\S+)( link)?( positions)?( two-rows)?(?: label=(.*))?", rest)
        example = self.example(call[1])
        numbers = {at: value for at, value in example.positions().items()} if call[3] else None
        rows = {0: (2080, "v1"), 1: (2420, "v2")} if call[4] else None
        label = call[5] or f'{self.page.words["score"]}: {example.name}'
        size = ' class="score big"' if call[2] else ' class="score"'
        return f'<div{size}>{self.drawings.draw(example.path, label, 0.0865 if call[2] else 0.07, links=example.links() if call[2] else None, numbers=numbers, rows=rows)}</div>'


def marks(example):
    """The places in the text of an example that belong to something in its drawing."""
    names = example.links()
    return [(start, end, names[pointer]) for pointer, start, end in spans(example.text) if pointer in names]


def body_of(text, source):
    """The HTML of a text, with its glyphs, headings of the second level and first paragraph."""
    html = text.convert(source)
    return text.drawings.glyph_table() + html, [(anchor, plain(words)) for level, anchor, words in text.markdown.headings if level == 2]


def describe(html):
    """The first paragraph, as the description of a page."""
    words = " ".join(plain(re.search(r"<p>(.*?)</p>", html, re.S)[1]).split())
    words = unescape(words)
    return words if len(words) <= 180 else words[:177].rsplit(" ", 1)[0].rstrip(",;") + " …"


def article(page, left, html, headings, kind="three"):
    words = page.words
    page.site.save(page, f'<main>{left}<article>{html}</article>{contents(headings, words["on this page"])}</main>', kind)


def rule_link(page, name):
    return f'<a href="{page.link(rule_target(page.site, name))}">{page.site.rule_words[page.lang][name]["name"]}</a>'


def rule_target(site, name):
    return f'rules/{site.rules.all[name]["page"]}#{name}'


def field_target(site, field):
    record = field.partition(".")[0]
    return f"fields/{site.schema.page[record]}#{field}"
