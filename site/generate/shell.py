# SPDX-License-Identifier: MIT OR Apache-2.0
"""What all pages share: addresses, the head with the menu, the foot."""
from html import escape
import json
import re

ADDRESS = "https://mujson.org"
GITHUB = "https://github.com/mujson"
MENU = ("guide", "fields", "rules", "examples", "tools", "compare", "spec")
ICON = "icon.svg"
LANGUAGES = {"en": "English", "zh": "中文"}  # each by its own name


class Page:
    def __init__(self, site, lang, path, title, description):
        self.site, self.lang, self.path = site, lang, path  # path: "" or "guide/time"
        self.title, self.description = title, description
        self.words = site.words[lang]
        self.targets = set()

    @property
    def address(self):
        """The path of the page on the site, with a stroke at its end."""
        return "/".join(part for part in ("" if self.lang == "en" else self.lang, self.path) if part) + ("/" if self.path or self.lang != "en" else "")

    def relative(self, address):
        """From this page to an address of the site: `guide/time/#unit`, `assets/site.css`."""
        if self.path == "404":  # shown at any address, so its links begin at the root
            return "/" + address
        place, mark, anchor = address.partition("#")
        here = self.address.split("/")[:-1]
        there = place.split("/")
        same = 0
        while same < min(len(here), len(there) - 1) and here[same] == there[same]:
            same += 1
        path = "../" * (len(here) - same) + "/".join(there[same:])
        if self.site.files and (path == "" or path.endswith("/")):
            path += "index.html"
        if place == self.address and mark:
            path = ""
        return (path or ("./" if not mark else "")) + mark + anchor

    def link(self, target):
        """The address for a link in a text: a page of the site (`site:guide/time#unit`, `site:zh/home`), or another site."""
        if re.match(r"https?://|\.", target):
            return target
        if target.startswith("#"):
            return target
        lang, target = re.fullmatch(r"(?:site:)?(?:(en|zh)/)?(.*)", target).groups()
        lang = lang or self.lang
        path, mark, anchor = target.partition("#")
        path = "" if path == "home" else path
        if (lang, path) not in self.site.known:
            lang = "en"
        if (lang, path) not in self.site.known:
            raise SystemExit(f"{self.lang}/{self.path}: a link to {target}, which is not a page")
        return self.relative("/".join(part for part in ("" if lang == "en" else lang, path) if part) + ("/" if path or lang != "en" else "") + mark + anchor)

    def menu(self):
        words = self.words
        rows = []
        for name in MENU:
            text = words["pages"][name]
            current = self.path.split("/")[0] == name
            rows.append(f'<a href="{self.link(name)}"{" aria-current=" + chr(34) + ("page" if self.path == name else "true") + chr(34) if current else ""}>{text}</a>')
        choices = []
        for lang, name in LANGUAGES.items():
            there = self.path if (lang, self.path) in self.site.known and self.path != "404" else "home"
            current = ' aria-current="page"' if lang == self.lang else ""
            choices.append(f'<a href="{self.link(f"{lang}/{there}")}" lang="{lang}" hreflang="{lang}"{current}>{name}</a>')
        language = (f'<details class="language"><summary aria-label="{words["language"]}: {LANGUAGES[self.lang]}">{LANGUAGES[self.lang]}</summary>'
                    f'<div>{"".join(choices)}</div></details>')
        theme = f'<button id="theme" type="button" data-dark="{words["dark"]}" data-light="{words["light"]}" hidden>{words["dark"]}</button>'
        return (f'<nav class="pages" aria-label="{words["menu"]}">{"".join(rows)}</nav>'
                f'<div class="more">{theme}{language}<a class="github" href="{GITHUB}" aria-label="GitHub">{self.site.github}<span>GitHub</span></a></div>')

    def write(self, body, kind="plain"):
        words, site = self.words, self.site
        home = self.link("home")
        draft = escape(words["draft"].format(version=site.version))
        note = f' {words["english only"]}' if words["english only"] else ""
        others = "".join(f'<link rel="alternate" hreflang="{lang}" href="{ADDRESS}/{Page(site, lang, self.path, "", "").address}">'
                         for lang in ("en", "zh") if (lang, self.path) in site.known and ("zh", self.path) in site.known)
        icon = self.relative("assets/" + ICON)
        part = self.path.split("/")[0]
        title = " – ".join([self.title, *([words["pages"][part]] if "/" in self.path else []), *(["MuJSON"] if "MuJSON" not in self.title else [])])
        robots = '<meta name="robots" content="noindex">' if self.path == "404" else f'<link rel="canonical" href="{ADDRESS}/{self.address}">{others}'
        return f'''<!doctype html>
<html lang="{self.lang}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="color-scheme" content="light dark">
<meta name="darkreader-lock">
<title>{escape(title, quote=False)}</title>
<meta name="description" content="{escape(self.description)}">
{robots}
<link rel="icon" href="{icon}" type="image/svg+xml">
<link rel="stylesheet" href="{self.relative("assets/site.css")}">
<script>try{{const t=localStorage.getItem("theme");if(t)document.documentElement.dataset.theme=t}}catch{{}}</script>
<script src="{self.relative("assets/site.js")}" defer></script>
</head>
<body class="{kind}">
<header><a class="logo" href="{home}" aria-label="MuJSON">{site.logo}</a>{self.menu()}<p class="draft"><a href="{self.link("spec/core#41-top-level-fields")}">{draft}</a>{note}</p></header>
{body}
<footer><a href="{self.link("licences")}">{words["pages"]["licences"]}</a><a href="{GITHUB}">github.com/mujson</a></footer>
</body>
</html>
'''


def side(page, rows, label):
    """The list of the pages of one kind, at the left: (target, text); a heading has no target."""
    items = "".join(f'<a href="{page.link(target)}"{" aria-current=" + chr(34) + "page" + chr(34) if target == page.path else ""}>{text}</a>'
                    if target else f"<b>{text}</b>" for target, text in rows)
    return f'<nav class="chapters" aria-label="{label}">{items}</nav>'


def contents(headings, label):
    """The headings of the page, at the right."""
    if len(headings) < 2:
        return "<div></div>"
    return f'<nav class="inside" aria-label="{label}"><b>{label}</b>{"".join(f"""<a href="#{anchor}">{text}</a>""" for anchor, text in headings)}</nav>'


def plain(text):
    """HTML without its elements."""
    return re.sub(r"<[^>]+>", "", re.sub(r'<a class="here".*?</a>', "", text))


def data(value):
    return json.dumps(value, ensure_ascii=False, separators=(",", ":")).replace("<", "\\u003c")
