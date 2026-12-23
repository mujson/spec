# SPDX-License-Identifier: MIT OR Apache-2.0
"""The specification and the other documents of the repository as pages, in English and in Chinese. Both have the anchors
of the English headings; the record of the translation, spec/zh/sections.json, says which heading is which."""
import re
import sys

from .markdown import Markdown
from .shell import GITHUB, Page, plain, side
from .texts import REPOSITORY, article, describe, rule_target

sys.path.insert(0, str(REPOSITORY / ".github"))
from check_translation import FILES, ZH, changed, recorded, sections  # noqa: E402

DOCUMENTS = {  # {page: name of the Chinese file}
    "spec": "README.md", "spec/core": "core.md", "spec/presentation": "presentation.md", "spec/canonical": "canonical.md",
    "spec/choices": "choices.md", "spec/conformance": "conformance.md", "spec/schema": "schema.md", "spec/formal": "formal.md"}


def documents(site, lang):
    by_file = {file: (language, path) for path, name in DOCUMENTS.items() for language, file in (("en", FILES[name]), ("zh", ZH / name))}
    words = site.words[lang]
    anchors = {}  # {Chinese file: {its anchor: the English one}}
    if lang == "zh":
        for name, known in recorded().items():
            mine = [anchor for anchor, _ in sections(ZH / name)]
            if len(mine) != len(known):
                raise SystemExit(f"spec/zh/{name} has not the sections of sections.json; see .github/check_translation.py")
            anchors[ZH / name] = dict(zip(mine, known))

    for path, name in DOCUMENTS.items():
        file = FILES[name] if lang == "en" else ZH / name
        source = file.read_text(encoding="utf-8")
        title = plain(Markdown(lambda target: target).inline(source.split("\n", 1)[0].removeprefix("# ")))
        page = Page(site, lang, path, title, "")

        def link(target):
            if re.match(r"[a-z]+:", target):
                return target
            place, mark, anchor = target.partition("#")
            there = (file.parent / place).resolve() if place else file
            anchor = anchors.get(there, {}).get(anchor, anchor)
            if not place:
                return mark + anchor
            if there in by_file:
                return page.link("/".join(by_file[there]) + mark + anchor)
            local = there.relative_to(REPOSITORY).as_posix()
            if not there.exists():
                raise SystemExit(f"{file.relative_to(REPOSITORY)}: a link to {target}, which is not there")
            if there.parent == REPOSITORY / "spec/examples" and there.suffix in (".mujson", ".json") or there == REPOSITORY / "spec/smufl-names.txt":
                site.output[local] = there.read_text(encoding="utf-8")
                return page.relative(local)
            if local == "schema/mujson.schema.json":
                return page.relative(f"schema/{site.version}/mujson.schema.json")
            return f'{GITHUB}/spec/{"tree" if there.is_dir() else "blob"}/main/{local}{mark}{anchor}'

        table = {"kind": None}

        def row(cells):
            key = re.fullmatch(r"`([a-z_.]+)`", cells[0])
            if key and key[1] in site.rules.all and site.rules.section[key[1]].startswith(path + "#") and table["kind"] == "rules":
                return f' id="rule-{key[1]}"'
            if key and table["kind"] == "rows: Appearance":
                return f' id="table-{key[1]}"'
            return ""

        markdown = Markdown(link, row=row, anchors=list(anchors[file].values())[1:] if lang != "en" else None)
        # The comments before the tables say what a table defines; the rows of two kinds of tables get anchors by it.
        html, kept = [], re.split(r"(?m)^(<!-- .* -->)\n\n", source)
        for piece in kept:
            if mark := re.fullmatch(r"<!-- (.*) -->", piece):
                table["kind"] = mark[1]
            else:
                first, _, rest = piece.partition("\n\n")
                html.append(markdown.convert(first))
                table["kind"] = None
                html.append(markdown.convert(rest))
        html = re.sub(r'<h2 id="contents">.*?(?=<h2|\Z)', lambda m: f'<div class="narrow">{m[0]}</div>', "\n".join(html), count=1, flags=re.S)
        html = with_spec_rules(site, page, html)
        if lang != "en":
            html = re.sub(r'<h1 id="[^"]*"', f'<h1 id="{next(iter(anchors[file].values()))}"', html, count=1)
            html = with_notes(page, html, changed(name), {anchor for anchor, _ in sections(FILES[name])})
        # A translation begins with a quotation that says so.
        page.description = describe(html if lang == "en" else html.split("</blockquote>", 1)[1])
        chapters = [(anchor, text) for level, anchor, text in markdown.headings if level == 2 and anchor != "contents"]
        left = side(page, list(words["documents"].items()), words["document list"])
        article(page, left, html, [(anchor, plain(text)) for anchor, text in chapters], "three spec")


def with_spec_rules(site, page, html):
    """In the tables of the rules, a link from each rule to its explanation."""
    def explained(m):
        return f'{m[1]}<a href="{page.link(rule_target(site, m[2]))}"><code>{m[2]}</code></a></td>'

    return re.sub(r'(<tr id="rule-[a-z_.]+"><td>)<code>([a-z_.]+)</code></td>', explained, html)


def with_notes(page, html, behind, english):
    """Below the heading of each section whose English text has changed, a note with a link to it."""
    for anchor in behind:
        there = page.link(f"en/{page.path}" + (f"#{anchor}" if anchor in english else ""))
        note = f'<p class="cap">{page.words["section behind"]}<a href="{there}">{page.words["english section"]}</a></p>'
        html = re.sub(rf'<h(\d) id="{re.escape(anchor)}">.*?</h\1>', lambda m: m[0] + note, html, count=1)
    return html
