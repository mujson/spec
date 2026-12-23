# SPDX-License-Identifier: MIT OR Apache-2.0
"""The specification and the other documents of the repository as pages."""
import re

from .markdown import Markdown
from .shell import GITHUB, Page, plain, side
from .texts import REPOSITORY, article, describe, rule_target

DOCUMENTS = {
    "spec": ("spec/README.md", "Overview"), "spec/core": ("spec/core.md", "Core"), "spec/presentation": ("spec/presentation.md", "Presentation"),
    "spec/canonical": ("spec/canonical.md", "Canonical writing"), "spec/choices": ("spec/choices.md", "Choices"),
    "spec/conformance": ("tests/README.md", "Conformance tests"), "spec/schema": ("schema/README.md", "JSON Schema"), "spec/formal": ("formal/README.md", "Formal model")}


def documents(site):
    by_file = {(REPOSITORY / name).resolve(): path for path, (name, _) in DOCUMENTS.items()}

    for path, (name, _) in DOCUMENTS.items():
        file = REPOSITORY / name
        source = file.read_text(encoding="utf-8")
        title = plain(Markdown(lambda target: target).inline(source.split("\n", 1)[0].removeprefix("# ")))
        page = Page(site, "en", path, title, "")

        def link(target):
            if re.match(r"[a-z]+:", target):
                return target
            place, mark, anchor = target.partition("#")
            if not place:
                return target
            there = (file.parent / place).resolve()
            if there in by_file:
                return page.link(by_file[there] + mark + anchor)
            local = there.relative_to(REPOSITORY).as_posix()
            if not there.exists():
                raise SystemExit(f"{name}: a link to {target}, which is not there")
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

        markdown = Markdown(link, row=row)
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
        page.description = describe(html)
        chapters = [(anchor, words) for level, anchor, words in markdown.headings if level == 2 and anchor != "contents"]
        rows = [(other, short) for other, (_, short) in DOCUMENTS.items()]
        left = side(page, rows, "Documents")
        article(page, left, html, [(anchor, plain(words)) for anchor, words in chapters], "three spec")


def with_spec_rules(site, page, html):
    """In the tables of the rules, a link from each rule to its explanation."""
    def explained(m):
        return f'{m[1]}<a href="{page.link(rule_target(site, m[2]))}"><code>{m[2]}</code></a></td>'

    return re.sub(r'(<tr id="rule-[a-z_.]+"><td>)<code>([a-z_.]+)</code></td>', explained, html)
