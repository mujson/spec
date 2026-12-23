#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Builds the website mujson.org into dist/. See README.md. Needs only Python 3.11."""
import argparse
import json
from pathlib import Path
import shutil
import sys

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from generate import check  # noqa: E402
from generate.documents import DOCUMENTS, documents  # noqa: E402
from generate.examples import compare  # noqa: E402
from generate.fields import PAGES, Schema, fields  # noqa: E402
from generate.guide import CHAPTERS, guide, simple  # noqa: E402
from generate.music import Example  # noqa: E402
from generate.rules import Rules, rule_texts, rules  # noqa: E402
from generate.shell import ADDRESS, Page  # noqa: E402

REPOSITORY = HERE.parent
INLINE = ("logo.svg", "github.svg")  # the assets that stand in the pages themselves
LANGUAGES = ("en", "zh")


class Site:
    def __init__(self, files):
        self.files = files  # whether links name the files, for reading from the disk
        self.schema_source = json.loads((REPOSITORY / "schema/mujson.schema.json").read_text(encoding="utf-8"))
        self.schema = Schema(self.schema_source)
        self.version = self.schema.defs["Document"]["properties"]["format_version"]["const"]
        self.rules = Rules()
        self.words = {lang: json.loads(self.text(lang, "words.json")) for lang in LANGUAGES}
        self.sentences = json.loads(self.text("zh", "fields.json"))
        self.logo, self.github = ((HERE / "assets" / name).read_text(encoding="utf-8").strip().replace("<svg ", '<svg aria-hidden="true" ')
                                  for name in INLINE)
        self.examples = {}
        self.output = {}  # {path in dist: str or bytes}
        both = ["", *(f"guide/{name}" for name in CHAPTERS), "guide", "fields", *(f"fields/{name}" for name in [*PAGES, "values"]),
                "rules", *(f"rules/{name}" for name in self.rules.pages), "examples", "compare"]
        self.known = {(lang, path) for lang in LANGUAGES for path in both} | {("en", path) for path in [*DOCUMENTS, "tools", "licences", "404"]}
        self.tests = sum(len(json.loads((REPOSITORY / f"tests/{name}/index.json").read_text(encoding="utf-8"))["tests"])
                         for name in ("refuse", "content", "presentation", "canonical", "findings"))
        self.spec_examples = sorted(path for path in (REPOSITORY / "spec/examples").glob("*.mujson"))
        self.untranslated = set()

    @staticmethod
    def text(lang, name):
        return (HERE / "text" / lang / name).read_text(encoding="utf-8")

    def example(self, name):
        if name not in self.examples:
            self.examples[name] = Example(HERE / "examples" / f"{name}.mujson")
            self.output[f"files/{name}.mujson"] = self.examples[name].text
        return self.examples[name]

    def sentence(self, lang, text):
        if lang == "en":
            return text
        if text not in self.sentences:
            self.untranslated.add(text)
        return self.sentences.get(text, text)

    def count(self, what):
        return {"rules": len(self.rules.all), "content rules": len(self.rules.content), "presentation rules": len(self.rules.all) - len(self.rules.content),
                "tests": self.tests, "spec examples": len(self.spec_examples)}[what]

    def save(self, page, body, kind="plain"):
        if page.path == "404":
            self.output["404.html"] = page.write(body, kind)
        else:
            self.output[page.address + "index.html"] = page.write(body, kind)


def build(files=False):
    site = Site(files)
    site.rule_words = {lang: rule_texts(site, lang) for lang in LANGUAGES}
    for lang in LANGUAGES:
        simple(site, lang, "", "home")
        guide(site, lang)
        fields(site, lang)
        rules(site, lang)
        simple(site, lang, "examples", "examples", "three")
        compare(site, lang)
    simple(site, "en", "tools", "tools", "three")
    simple(site, "en", "licences", "licences", "three")
    simple(site, "en", "404", "404")
    documents(site)
    for path in sorted((HERE / "assets").iterdir()):
        if path.name not in INLINE:
            site.output[f"assets/{path.name}"] = path.read_bytes()
    schema = site.schema_source["$id"].removeprefix(ADDRESS + "/")
    if schema != f"schema/{site.version}/mujson.schema.json":
        raise SystemExit(f"the schema has the address {site.schema_source['$id']}")
    site.output[schema] = (REPOSITORY / "schema/mujson.schema.json").read_bytes()
    site.output["CNAME"] = ADDRESS.removeprefix("https://") + "\n"
    site.output[".nojekyll"] = ""
    addresses = sorted(Page(site, lang, path, "", "").address for lang, path in site.known if path != "404")
    site.output["sitemap.xml"] = ('<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'
                                  + "".join(f"<url><loc>{ADDRESS}/{address}</loc></url>\n" for address in addresses) + "</urlset>\n")
    site.output["robots.txt"] = f"User-agent: *\nAllow: /\nSitemap: {ADDRESS}/sitemap.xml\n"
    if site.untranslated:
        print(f"{len(site.untranslated)} sentences of the schema are not in text/zh/fields.json and stand there in English:")
        print("\n".join(sorted(site.untranslated)))
    if unused := sorted(set(path.relative_to(HERE / "examples").with_suffix("").as_posix() for path in (HERE / "examples").rglob("*.mujson")) - set(site.examples)):
        print(f"examples that no page shows: {', '.join(unused)}")
    return site


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=HERE / "dist")
    parser.add_argument("--files", action="store_true", help="make links that work when the pages are opened as files on the disk")
    args = parser.parse_args()
    site = build(args.files)
    if args.out.exists():
        if any(args.out.iterdir()) and not (args.out / "CNAME").exists():
            sys.exit(f"{args.out} is not an earlier build")
        shutil.rmtree(args.out)
    for name, data in site.output.items():
        path = args.out / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data if isinstance(data, bytes) else data.encode())
    errors = check.check(args.out, args.files)
    print(f"{sum(name.endswith('.html') for name in site.output)} pages, {len(site.output)} files, {sum(len(data) for data in site.output.values()) / 1e6:.1f} MB in {args.out}")
    sys.exit("\n".join(errors) or 0)


if __name__ == "__main__":
    main()
