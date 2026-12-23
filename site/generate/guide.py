# SPDX-License-Identifier: MIT OR Apache-2.0
"""The pages that are one text each, and the guide."""
import re

from .markdown import Markdown
from .shell import GITHUB, Page, plain, side
from .texts import SITE, Text, article, body_of, describe

CHAPTERS = ("file", "identity", "staves", "time", "pitch", "marks", "spans", "directions", "routes", "lyrics", "appearance")


def simple(site, lang, path, name, kind="plain"):
    source = site.text(lang, f"{name}.md")
    anchors = [anchor for _, anchor in outline(site.text("en", f"{name}.md"))] if lang != "en" else None
    page = Page(site, lang, path, source.split("\n", 1)[0].removeprefix("# "), "")
    text = Text(page, anchors=anchors)
    if name == "licences":
        rows = re.sub(r"\]\((?!https?:)([^)#]+)\)", lambda m: f"]({GITHUB}/spec/{'tree' if m[1].endswith('/') else 'blob'}/main/{m[1]})", text.block("repository licences"))
        source = source.replace("{{repository licences}}", rows)
        if missing := set(re.findall(r"\]\(([^)]+)\)", rows)) - set(re.findall(r"\]\(([^)]+)\)", source)):
            raise SystemExit(f"{lang}/licences.md has not all licences of the repository: {sorted(missing)}")
    if name == "tools":
        blocks = [re.findall(r"(?ms)^```.*?^```$", words) for words in (source, site.text("en", "tools.md"))]
        if blocks[0] != blocks[1]:
            raise SystemExit(f"{lang}/tools.md has not the blocks of code of the English text")
        source = tools_blocks(source, text)
    html, headings = body_of(text, source)
    page.description = describe(html)
    if kind == "plain":
        site.save(page, f"<main>{html}</main>", "home" if name == "home" else kind)
    else:
        article(page, "<div></div>", html, headings)


def outline(source):
    """The headings of the second level of a Markdown text: (text, anchor)."""
    parts = Markdown(lambda target: target, lambda call: "", lambda call: "")
    parts.convert(re.sub(r"</?div.*", "", source))
    return [(plain(words), anchor) for level, anchor, words in parts.headings if level == 2]


def tools_blocks(source, text):
    """The directives inside blocks of code; the output of the tests is kept beside the text, as check_tools.py found it."""
    source = source.replace("{{output check}}\n", (SITE / "text/en/tools-check.txt").read_text(encoding="utf-8"))
    return re.sub(r"\{\{schema \w+\}\}", lambda m: text.inside(m[0][2:-2]), source)


def guide(site, lang):
    english = {name: site.text("en", f"guide/{name}.md") for name in CHAPTERS}
    sources = {name: site.text(lang, f"guide/{name}.md") for name in CHAPTERS}
    titles = {name: source.split("\n", 1)[0].removeprefix("# ") for name, source in sources.items()}
    words = site.words[lang]
    rows = [(f"guide/{name}", f"{number}. {titles[name]}") for number, name in enumerate(CHAPTERS, 1)]
    for number, name in enumerate(CHAPTERS):
        page = Page(site, lang, f"guide/{name}", titles[name], "")
        text = Text(page, "guide", [anchor for _, anchor in outline(english[name])] if lang != "en" else None)
        html, headings = body_of(text, sources[name])
        if text.markdown.anchors:
            raise SystemExit(f"{lang}/guide/{name}.md has not the headings of the English text")
        page.description = describe(html)
        before = f'<a rel="prev" href="{page.link(f"guide/{CHAPTERS[number - 1]}")}">← {titles[CHAPTERS[number - 1]]}</a>' if number else "<span></span>"
        after = f'<a rel="next" href="{page.link(f"guide/{CHAPTERS[number + 1]}")}">{titles[CHAPTERS[number + 1]]} →</a>' if number + 1 < len(CHAPTERS) else ""
        article(page, side(page, rows, words["chapters"]), f'{html}<p class="turn">{before}{after}</p>', headings)
    page = Page(site, lang, "guide", words["pages"]["guide"], "")
    intro = Text(page).convert(site.text(lang, "guide-intro.md"))

    def first_sentence(name):
        text = re.match(words["chapter opening"] + r"(.*?[.。])(?= |$|[^`])", sources[name].split("\n\n")[1])[1]
        return Text(page).markdown.inline(text[0].upper() + text[1:])

    page.description = describe(intro)
    list_of = "".join(f'<li><a href="{page.link(f"guide/{name}")}">{titles[name]}</a><br>{first_sentence(name)}</li>' for name in CHAPTERS)
    site.save(page, f'<main>{side(page, rows, words["chapters"])}<article>{intro}<ol class="list">{list_of}</ol></article><div></div></main>', "three")
