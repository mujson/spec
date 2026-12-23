# SPDX-License-Identifier: MIT OR Apache-2.0
"""Checks the built site: well-formed pages, links and anchors, sizes, names for readers of the screen."""
from html.parser import HTMLParser
import json
from pathlib import Path
import re
from urllib.parse import unquote, urlsplit
import xml.etree.ElementTree as ET

VOID = {"meta", "link", "br", "img", "input", "hr"}
LARGEST = 1_000_000  # bytes of a page
INLINE = {"a", "code", "em", "strong", "span", "b", "i", "sup", "sub", "button"}


class Reader(HTMLParser):
    """Elements closed in their order, ids once, links and headings."""

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.open, self.ids, self.links, self.errors, self.levels, self.lang, self.title = [], set(), [], [], [], None, ""

    def handle_starttag(self, tag, attributes):
        found = dict(attributes)
        if len(found) != len(attributes):
            self.errors.append(f"an attribute twice in <{tag}>")
        if "id" in found:
            if found["id"] in self.ids or not found["id"] or re.search(r"\s", found["id"]):
                self.errors.append(f"id {found['id']!r} twice, empty or with a space")
            self.ids.add(found["id"])
        for name in ("href", "src"):
            if name in found:
                self.links.append(found[name])
        if tag == "html":
            self.lang = found.get("lang")
        if tag == "a" and "a" in self.open:
            self.errors.append("a link in a link")
        if tag in ("p", "table", "ul", "ol", "div", "pre", "figure", "section") and self.open and self.open[-1] in INLINE | {"p"}:
            self.errors.append(f"<{tag}> in <{self.open[-1]}>")
        if re.fullmatch(r"h[1-6]", tag):
            self.levels.append(int(tag[1]))
        if tag == "svg" and "aria-label" not in found and "aria-hidden" not in found:
            self.errors.append("a drawing without a name")
        if tag == "img" and "alt" not in found:
            self.errors.append("a picture without a text")
        if tag not in VOID:
            self.open.append(tag)

    def handle_startendtag(self, tag, attributes):
        self.handle_starttag(tag, attributes)
        if tag not in VOID:
            self.open.pop()

    def handle_endtag(self, tag):
        if not self.open or self.open[-1] != tag:
            self.errors.append(f"</{tag}> closes {self.open[-1:]}, line {self.getpos()[0]}")
        while self.open and self.open.pop() != tag:
            pass

    def handle_data(self, data):
        if self.open and self.open[-1] == "title" and "svg" not in self.open:
            self.title += data
        if "<!--" in data:
            self.errors.append("a comment is shown")
        if "{{" in data and "pre" not in self.open:
            self.errors.append(f"a directive is left: {data.strip()[:80]!r}")


def check(root, files):
    """What is wrong with the site in the directory `root`."""
    errors, pages = [], {}
    for path in sorted(root.rglob("*.html")):
        reader = Reader()
        text = path.read_text(encoding="utf-8")
        reader.feed(text)
        reader.close()
        name = path.relative_to(root).as_posix()
        pages[name] = reader
        wrong = [*dict.fromkeys(reader.errors)]
        if reader.open:
            wrong.append(f"not closed: {reader.open}")
        if reader.levels.count(1) != 1 or any(b > a + 1 for a, b in zip(reader.levels, reader.levels[1:])):
            wrong.append(f"headings of the levels {reader.levels[:12]}")
        if not reader.lang or not reader.title:
            wrong.append("no language or no title")
        if (size := len(text.encode())) > LARGEST:
            wrong.append(f"{size} bytes")
        errors += [f"{name}: {what}" for what in wrong[:8]]
    titles = {}
    for name, reader in pages.items():
        if other := titles.get((reader.lang, reader.title)):
            errors.append(f"{name}: the title of {other}")
        titles[reader.lang, reader.title] = name
    count = 0
    for name, reader in pages.items():
        for link in dict.fromkeys(reader.links):
            address = urlsplit(link)
            if address.scheme or address.netloc:
                continue
            count += 1
            place = Path(name).parent / unquote(address.path) if not address.path.startswith("/") else Path(address.path[1:])
            parts = []
            for part in place.as_posix().split("/"):
                if part == "..":
                    if not parts:
                        errors.append(f"{name}: {link} leads out of the site")
                        break
                    parts.pop()
                elif part not in ("", "."):
                    parts.append(part)
            target = "/".join(parts)
            if not address.path:
                target = name
            elif address.path.endswith("/") or (root / target).is_dir():
                if files and name != "404.html":
                    errors.append(f"{name}: {link} does not work on the disk")
                target = f"{target}/index.html".lstrip("/")
            if not (root / target).is_file():
                errors.append(f"{name}: {link}: no such page or file")
            elif address.fragment and target in pages and unquote(address.fragment) not in pages[target].ids:
                errors.append(f"{name}: {link}: no such anchor")
    for path in root.rglob("*.svg"):
        ET.parse(path)
    ET.parse(root / "sitemap.xml")
    for path in (*root.rglob("*.mujson"), *root.rglob("*.json")):
        json.loads(path.read_text(encoding="utf-8"))
    print(f"{len(pages)} pages checked, {count} links; the largest page has {max(path.stat().st_size for path in root.rglob('*.html')) / 1000:.0f} kB")
    return errors
