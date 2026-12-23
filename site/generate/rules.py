# SPDX-License-Identifier: MIT OR Apache-2.0
"""The derivation rules."""
import json
import re

from .markdown import Markdown, code
from .shell import Page, plain, side
from .texts import REPOSITORY, SITE, Text, article, describe, rule_link


class Rules:
    """The derivation rules: what the pages show with them, from rules.json, and what the tables of the specification say."""

    def __init__(self):
        self.all = json.loads((SITE / "rules.json").read_text(encoding="utf-8"))
        self.section, self.content = {}, []
        reads = {}
        for document in ("core", "presentation"):
            source = (REPOSITORY / f"spec/{document}.md").read_text(encoding="utf-8")
            table = source[source.index("<!-- rules -->"):].split("\n\n")[1]
            for line in table.split("\n")[2:]:
                cells = Markdown.cells(line)
                name = cells[0].strip("`")
                named = set(re.findall(r"`([a-z_.]+)`", cells[3] if document == "core" else cells[2] + cells[3]))
                self.section[name] = f"spec/{document}#rule-{name}"
                reads[name] = named - {name} - (set() if document == "core" else {"position", "duration"})  # in a definition these two are fields
                if document == "core":
                    self.content.append(name)
        if set(self.all) != set(self.section):
            raise SystemExit(f"rules.json has not the rules of the specification: {sorted(set(self.all) ^ set(self.section))}")
        known = set(self.all)
        for name, rule in self.all.items():
            if name in self.content:  # the specification has a column for them
                rule["reads"] = [other for other in self.all if other in reads[name]]
                if rule["page"] != "content" or not set(rule["reads"]) <= set(self.content):
                    raise SystemExit(f"{name}: a content rule on another page, or one that reads a presentation rule")
            elif missing := (reads[name] & known) - set(rule["reads"]) - set(rule.get("names", ())):
                raise SystemExit(f"rules.json: {name} reads {sorted(missing)} too, says the specification")
        self.pages = list(dict.fromkeys(rule["page"] for rule in self.all.values()))
        done = set()
        while rest := [name for name in self.all if name not in done]:  # no rule reads its own result
            ready = [name for name in rest if set(self.all[name]["reads"]) <= done]
            if not ready:
                raise SystemExit(f"rules.json: a circle among {rest}")
            done |= set(ready)

    def read_by(self, name):
        return [other for other, rule in self.all.items() if name in rule["reads"]]


def rule_texts(site, lang):
    """{rule: {name, gives, cases, together, captions, other, more}} of rules.md."""
    found = {}
    for part in re.split(r"(?m)^## ", site.text(lang, "rules.md"))[1:]:
        head, _, body = part.partition("\n")
        key, name = (word.strip() for word in head.split("|"))
        lines = body.strip().split("\n")
        cases = [line for line in lines if re.match(r"(\d+\.|-) ", line)]
        found[key] = {"name": name, "gives": lines[0], "cases": [re.sub(r"^(\d+\.|-) ", "", line) for line in cases], "together": cases[0].startswith("-"),
                      "captions": [line[2:] for line in lines if line.startswith("> ")], "other": next((line[3:] for line in lines if line.startswith(">> ")), None),
                      "more": "\n\n".join(line for line in lines[1:] if line and line not in cases and not line.startswith(">"))}
    if list(found) != list(site.rules.all):
        raise SystemExit(f"{lang}/rules.md has not the rules of rules.json in their order")
    return found



def rule_section(text, name):
    page, site = text.page, text.site
    rule, said, words = site.rules.all[name], site.rule_words[page.lang][name], page.words
    inline = text.markdown.inline

    def figure(drawing, caption):
        example = site.example(drawing[0])
        shown = [pointer for pointer, other in example.links().items() if len(drawing) > 1 and other in drawing[1].split()]
        return (f'<figure><div class="score">{text.drawings.draw(example.path, plain(inline(caption)), 0.064, shown)}</div>'
                f"<figcaption>{inline(caption)}</figcaption></figure>")

    if len(said["captions"]) != len(rule.get("drawings", ())) or bool(said["other"]) != ("written" in rule):
        raise SystemExit(f"{page.lang}/rules.md: {name} has not a caption for each drawing")
    out = [f'<section id="{name}"><h2>{said["name"]}<code class="path">{name}</code></h2><p>{inline(said["gives"])}</p>']
    tag = "ul" if said["together"] else "ol"
    out.append(f"<p>{inline(said['cases'][0])}</p>" if len(said["cases"]) == 1 else f"<{tag}>" + "".join(f"<li>{inline(case)}</li>" for case in said["cases"]) + f"</{tag}>")
    if rule.get("drawings"):
        out.append('<div class="figs">' + "".join(map(figure, rule["drawings"], said["captions"])) + "</div>")
    if "written" in rule:
        written = rule["written"]
        if "drawing" in written and re.sub(r"\s", "", written["code"]) not in re.sub(r"\s", "", site.example(written["drawing"][0]).text):
            raise SystemExit(f"rules.json: {name}: {written['drawing'][0]} does not hold {written['code']}")
        out.append(f'<h3>{words["written"]}</h3>{code(written["code"])}')
        out.append(figure(written["drawing"], said["other"]) if "drawing" in written else f'<p class="cap">{inline(said["other"])}{words["full stop"]}</p>')
    if said["more"]:
        out.append(f'<p class="cap">{inline(said["more"])}</p>')
    reads = [words["inputs"][key] for key in rule["writes"]] + [rule_link(page, other) for other in rule["reads"]]
    after = [rule_link(page, other) for other in site.rules.read_by(name)]
    out.append(f'<dl class="dep"><dt>{words["reads"]}</dt><dd>{words["comma"].join(dict.fromkeys(reads))}</dd>'
               f'<dt>{words["read by"]}</dt><dd>{words["comma"].join(after) or words["no other rule"]}</dd></dl>'
               f'<p class="cap"><a href="{page.link(site.rules.section[name])}">{words["in the specification"]}</a></p></section>')
    return "".join(out)


def rules(site, lang):
    words = site.words[lang]
    rows = [("rules", words["all rules"]), (None, words["content level"]), ("rules/content", words["rule pages"]["content"]), (None, words["presentation level"])]
    rows += [(f"rules/{name}", words["rule pages"][name]) for name in site.rules.pages if name != "content"]

    def groups(name):
        found = {}
        for key, rule in site.rules.all.items():
            if rule["page"] == name:
                found.setdefault(rule["group"], []).append(key)
        return found

    page = Page(site, lang, "rules", words["pages"]["rules"], "")
    text = Text(page)
    html = text.convert(site.text(lang, "rules-intro.md"))
    page.description = describe(html)
    for level, names in (("content", ["content"]), ("presentation", [name for name in site.rules.pages if name != "content"])):
        html += f'<h2 id="{level}-rules">{words["level count"].format(words[level + " level"], site.count(level + " rules"))}</h2>'
        for name in names:
            html += f'<h3 id="{name}"><a href="{page.link("rules/" + name)}">{words["rule pages"][name]}</a></h3><dl class="index">'
            html += "".join(f'<dt>{words["rule groups"][group]}</dt><dd>{words["comma"].join(rule_link(page, key) for key in keys)}</dd>' for group, keys in groups(name).items()) + "</dl>"
    site.save(page, f'<main>{side(page, rows, words["chapters"])}<article>{html}</article><div></div></main>', "three")
    for name in site.rules.pages:
        page = Page(site, lang, f"rules/{name}", words["rule pages"][name], "")
        level = words["content level" if name == "content" else "presentation level"]
        page.description = f'{words["pages"]["rules"]} ({level}){words["colon"]}{words["comma"].join(site.rule_words[lang][key]["name"] for keys in groups(name).values() for key in keys)}'[:300]
        text = Text(page)
        html = f'<h1>{words["rule pages"][name]}</h1>' + "".join(rule_section(text, key) for keys in groups(name).values() for key in keys)
        headings = [(key, site.rule_words[lang][key]["name"]) for keys in groups(name).values() for key in keys]
        article(page, side(page, rows, words["chapters"]), text.drawings.glyph_table() + html, headings, "three rules")
