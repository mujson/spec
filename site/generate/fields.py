# SPDX-License-Identifier: MIT OR Apache-2.0
"""The records and fields of the format, from the JSON Schema."""
from html import escape
import json
import re

from .markdown import paint
from .music import play_order
from .shell import Page, plain, side
from .texts import SITE, Text, article, describe, field_target, rule_target

# The records of each page, in the order of the page. Every definition of the schema with fields or forms stands here.
PAGES = {
    "document": "Document Metadata Creator Rights PageText Music",
    "parts": "Part PartName Staff Voice Ossia OssiaStaff",
    "measures": "Measure MeasureContext Clef Key Transpose Label Barline",
    "notes": "Item Note Chord Head Tuplet Space Grace GraceNote GraceChord",
    "marks": "Mark Fermata StringNumber Trill Mordent Turn AccidentalMark OtherArticulation OtherOrnament",
    "directions": "Directions Dynamic Tempo TextDirection Rehearsal Harmony FiguredBass Figure",
    "spans": "Spans Tie Slur Glissando Slide HammerOn PullOff VoiceLeading Arpeggio NonArpeggiate Tremolo Hairpin Pedal PedalChange OctaveLine Line",
    "routes": "Routes Repeat Ending CountedEnding OpenEnding RouteTarget Jump JumpTarget Omission OmissionRange OmissionHeads",
    "lyrics": "LyricLine Syllable",
    "appearance": "Appearance GlobalStyle GlobalHarmonyStyle PartStyle HarmonyPolicy PartGroup StaffStyle PartLabelStyle PageTextStyle Font",
    "appearance-notes": "StemStyle SharedStemStyle BeamStyle CrossStaffBeamStyle HookStyle NoteheadStyle AccidentalStyle DotStyle PositionStyle RestStyle EventStyle TupletStyle",
    "appearance-signs": "MarkStyle OtherArticulationStyle FingeringStyle OrnamentAccidentalStyle DirectionStyle DisplayStaff HarmonyStyle BassFigureStyle LyricStyle "
                        "ClefStyle KeyStyle TimeFormStyle Interchangeable TimeSymbol TimeText BarlineStyle",
    "appearance-spans": "SpanStyle Segment SpanEndStyle TieStyle PedalAppearance RepeatStyle EndingStyle RouteSignStyle OssiaStyle",
}
# Fields that many rows of `appearance` have in common; they are described once.
SHARED = {"color": "NoteheadStyle", "size": "NoteheadStyle", "font": "DirectionStyle", "enclosure": "DirectionStyle",
          "line_type": "SpanStyle", "dash_length": "SpanStyle", "space_length": "SpanStyle"}


class Schema:
    def __init__(self, schema):
        self.defs = schema["$defs"]
        self.page = {name: page for page, names in PAGES.items() for name in names.split()}
        values = [name for name, form in self.defs.items() if "properties" not in form and "oneOf" not in form]
        self.page |= {name: "values" for name in self.defs if name in values or name not in self.page}
        if missing := set(self.defs) ^ set(self.page):
            raise SystemExit(f"fields.py: not on a page, or not in the schema: {sorted(missing)}")
        self.places = self.find_places()

    def fields(self, name):
        """{field: its schema}, for a record; {} for the others. The kinds of marks are the fields of `Mark`."""
        form = self.defs[name]
        if name == "Mark":
            return next(way for way in form["oneOf"] if way.get("type") == "object")["properties"]
        return form.get("properties", {})

    def forms(self, name):
        """The records between which a definition chooses."""
        return [way["$ref"].rpartition("/")[2] for way in self.defs[name].get("oneOf", ()) if "$ref" in way]

    def required(self, name, field):
        return field in self.defs[name].get("required", ())

    def reach(self, part):
        """The definitions that a schema refers to, with the brackets that a path to them needs."""
        if "$ref" in part:
            name = part["$ref"].rpartition("/")[2]
            yield name, ""
            for other in self.forms(name):
                yield other, ""
        for key, mark in (("items", "[]"), ("additionalProperties", ".<name>")):
            if isinstance(part.get(key), dict):
                yield from ((name, mark + rest) for name, rest in self.reach(part[key]))
        for way in part.get("oneOf", ()):
            yield from self.reach(way)

    def find_places(self):
        """The first place of each record in a file, as a path."""
        places, queue = {"Document": ""}, ["Document"]
        while queue:
            name = queue.pop(0)
            for field, part in self.fields(name).items():
                for other, rest in self.reach(part):
                    if other not in places and (self.fields(other) or self.forms(other)):
                        places[other] = f"{places[name]}.{field}{rest}".lstrip(".")
                        queue.append(other)
        return places

    def texts(self):
        """Every sentence of the schema that the pages show."""
        found = []

        def walk(value):
            if isinstance(value, dict):
                for key in ("description", "$comment"):
                    if isinstance(value.get(key), str):
                        found.append(value[key])
                for inner in value.values():
                    walk(inner)
            elif isinstance(value, list):
                for inner in value:
                    walk(inner)

        walk(self.defs)
        return list(dict.fromkeys(found))


def words(name):
    """`GraceNote` as `Grace note`."""
    text = re.sub(r"(?<=[a-z])(?=[A-Z])", " ", name)
    return text[0] + text[1:].lower()



def field_type(page, part, markdown):
    """What a field holds, in words."""
    site, words = page.site, page.words

    def named(name):
        return f'<a href="{page.link(field_target(site, name))}">{markdown.inline(words["records"][name])}</a>'

    if "$ref" in part:
        name = part["$ref"].rpartition("/")[2]
        return named(name)
    if "const" in part and part.get("type") != "integer":
        return f'<code>{escape(json.dumps(part["const"]))}</code>'
    if "enum" in part:
        return words["comma"].join(f"<code>{escape(str(value))}</code>" for value in part["enum"])
    if "oneOf" in part:
        return words["or"].join(field_type(page, way, markdown) for way in part["oneOf"])
    kind = part.get("type")
    if kind == "array":
        inner = part["items"]
        if inner.get("type") == "array":
            return words["list of lists of"].format(field_type(page, inner["items"], markdown))
        if inner.get("type") == "integer":
            return words["list of"].format(field_type(page, inner, markdown).replace(words["integer"], words["integers"]))
        return words["list of"].format(field_type(page, inner, markdown))
    if kind == "object":
        if isinstance(part.get("additionalProperties"), dict):
            return words["under names"].format(field_type(page, part["additionalProperties"], markdown))
        return words["empty object"]
    if kind in ("integer", "number"):
        low, high = part.get("minimum"), part.get("maximum")
        text = words[kind]
        if "const" in part:
            return f'{text} <code>{part["const"]}</code>'
        limits = words["from to"].format(low, high) if low is not None and high is not None else words["from"].format(low) if low is not None else words["up to"].format(high) if high is not None else ""
        return f"{text} {limits}".strip()
    return words[kind]


def written_piece(example, schema, field):
    """How the example writes the field: the smallest object that shows it, or None when it is left out."""
    record, _, key = field.partition(".")
    found = []

    def search(value, name):
        """All objects of the record; they are found by walking the file along the schema."""
        for other, inner in inner_records(schema, name, value):
            if other == record and isinstance(inner, dict):
                found.append(inner)
            search(inner, other)

    search(example.score, "Document")
    if record == "Mark":
        return next((mark for mark in found_marks(example.score) if mark == key or isinstance(mark, dict) and key in mark), None)
    return [{key: item[key]} for item in found if key in item]


def inner_records(schema, name, value):
    """The records directly inside a value of the record `name`: (name, value)."""
    if not isinstance(value, dict):
        return
    for field, part in schema.fields(name).items():
        if field in value:
            yield from pieces(schema, part, value[field])


def pieces(schema, part, value):
    if "$ref" in part:
        name = part["$ref"].rpartition("/")[2]
        forms = schema.forms(name)
        if forms:
            fit = [form for form in forms if isinstance(value, dict) and set(value) <= set(schema.fields(form)) and set(schema.defs[form].get("required", ())) <= set(value)]
            name = fit[0] if fit else name
        if schema.fields(name) or forms:
            yield name, value
        return
    if isinstance(value, list) and "items" in part:
        for item in value:
            yield from pieces(schema, part["items"], item)
    elif isinstance(value, dict) and isinstance(part.get("additionalProperties"), dict):
        for item in value.values():
            yield from pieces(schema, part["additionalProperties"], item)
    elif "oneOf" in part:
        for way in part["oneOf"]:
            if isinstance(value, dict) == (way.get("type") == "object" or "$ref" in way):
                yield from pieces(schema, way, value)


def found_marks(value):
    if isinstance(value, dict):
        yield from value.get("marks", ())
        value = value.values()
    if isinstance(value, (list, type({}.values()))):
        for inner in value:
            yield from found_marks(inner)


def field_drawings(text, field):
    """The drawings of a field, each with what the file writes there."""
    page, site = text.page, text.site
    names = [f"fields/{path.stem}" for path in sorted((SITE / "examples/fields").glob(f"{field}.*.mujson"), key=lambda path: int(path.stem.rpartition(".")[2]))]
    if not names:
        return ""
    examples = [site.example(name) for name in names]
    pieces_of = [written_piece(example, site.schema, field) for example in examples]
    key = field.partition(".")[2]
    shown = []
    alike = all(isinstance(found, list) for found in pieces_of) and len({len(found) for found in pieces_of}) == 1
    for example, found in zip(examples, pieces_of):
        if isinstance(found, list) and len(examples) > 1:  # only what is not the same in all of them
            others = [other for other in pieces_of if other is not found]
            found = ([item for i, item in enumerate(found) if any(other[i] != item for other in others)] if alike else
                     [item for item in found if not all(isinstance(other, list) and item in other for other in others)])
        if isinstance(found, list) and len(found) > 1 and all(item == found[0] for item in found):
            found = found[:1]
        writing = ", ".join(json.dumps(item, ensure_ascii=False)[1:-1] for item in found) if isinstance(found, list) else json.dumps(found, ensure_ascii=False)
        label = f"<code>{paint(writing)}</code>" if writing else f'<span class="not">{page.words["not written"]}</span>'
        order = ""
        if field.startswith(("Repeat.", "Jump.", "CountedEnding.", "RouteTarget.")) and field.endswith((".measures", ".at", ".times", ".rounds")):
            played = " ".join(map(str, play_order(example.score["music"])))
            order = f'<br>{page.words["played"]}{page.words["colon"]}{played}'
        drawing = text.drawings.draw(example.path, f"{key}{page.words['colon']}{plain(label)}", 0.052 if example.name.startswith(("Page", "PartGroup", "Appearance", "OssiaStyle")) else 0.05 if len(names) > 4 else 0.06)
        shown.append(f'<figure><div class="score">{drawing}</div><figcaption>{label}{order} <a class="file" href="{page.relative(f"files/{names[examples.index(example)]}.mujson")}">{page.words["file"]}</a></figcaption></figure>')
    return f'<div class="figs">{"".join(shown)}</div>'


def field_block(text, record, field, part):
    page, site = text.page, text.site
    words, schema = page.words, site.schema
    name = f"{record}.{field}"
    facts = [field_type(page, part, text.markdown)]
    if schema.required(record, field):
        facts.append(f'<b>{words["required"]}</b>')
    elif "default" in part:
        facts.append(f'{words["default"]} <code>{escape(json.dumps(part["default"], ensure_ascii=False))}</code>')
    sentence = f'<p>{with_rules(page, text.markdown.inline(site.sentence(page.lang, part["description"])))}</p>' if "description" in part else ""
    if record == "Mark":
        facts = [f'{words["parameters"]}{words["colon"]}{facts[0]}'] if "$ref" in part else []
    return f'<div class="f" id="{name}"><h3><code>{field}</code> <span>{" · ".join(facts)}</span></h3>{sentence}{field_drawings(text, name)}</div>'


def with_rules(page, html):
    """The names of rules in a sentence as links."""
    rules_known = page.site.rules.all
    return re.sub(r"<code>([a-z_.]+)</code>", lambda m: f'<a href="{page.link(rule_target(page.site, m[1]))}">{m[0]}</a>' if m[1] in rules_known and
                  html[:m.start()].rstrip().endswith(page.words["rule"]) else m[0], html)


def record_section(text, record):
    page, site = text.page, text.site
    words, schema = page.words, site.schema
    form = schema.defs[record]
    inline = text.markdown.inline
    title = words["records"][record]
    place = schema.places.get(record)
    out = [f'<section id="{record}"><h2>{inline(title)}<code class="path">{escape(place or record)}</code></h2>']
    if "description" in form:
        out.append(f'<p>{with_rules(page, inline(site.sentence(page.lang, form["description"])))}</p>')
    if forms := schema.forms(record):
        links = words["comma"].join(f'<a href="{page.link(field_target(site, other))}">{words["records"][other]}</a>' for other in forms)
        out.append(f'<p>{words["one of"]}{words["colon"]}{links}</p>')
    common = []
    order = form.get("x-key-order") or list(schema.fields(record))
    for field in order:
        part = schema.fields(record)[field]
        home = SHARED.get(field)
        if home and home != record and schema.page[record].startswith("appearance") and not (record in ("Font", "OssiaStyle") and field == "size"):
            common.append(field)
        else:
            out.append(field_block(text, record, field, part))
    if common:
        links = words["comma"].join(f'<a id="{record}.{field}" href="{page.link(field_target(site, f"{SHARED[field]}.{field}"))}"><code>{field}</code></a>' for field in common)
        out.append(f'<p class="common">{words["shared fields"]}{words["colon"]}{links}</p>')
    return "".join(out) + "</section>"


def value_section(text, name):
    page, site = text.page, text.site
    form, words = site.schema.defs[name], page.words
    inline = text.markdown.inline
    out = [f'<section id="{name}"><h2>{inline(words["records"][name])}</h2>']
    if "$comment" in form:
        out.append(f'<p>{inline(site.sentence(page.lang, form["$comment"]))}</p>')
    if "enum" in form:
        out.append('<p class="vals">' + " ".join(f"<code>{escape(str(value))}</code>" for value in form["enum"]) + "</p>")
    elif "$comment" not in form:
        out.append(f"<p>{field_type(page, form, text.markdown)}</p>")
    return "".join(out) + "</section>"


def fields(site, lang):
    words, schema = site.words[lang], site.schema
    pages = [*PAGES, "values"]
    rows = [("fields", words["all fields"])] + [(f"fields/{name}", words["field pages"][name]) for name in pages]
    values = [name for name, where in schema.page.items() if where == "values"]
    for name in pages:
        page = Page(site, lang, f"fields/{name}", words["field pages"][name], "")
        text = Text(page)
        records = PAGES[name].split() if name != "values" else values
        html = "".join(record_section(text, record) if name != "values" else value_section(text, record) for record in records)
        page.description = f'{words["pages"]["fields"]}{words["colon"]}{words["comma"].join(plain(text.markdown.inline(words["records"][record])) for record in records)}'[:300]
        headings = [(record, text.markdown.inline(words["records"][record])) for record in records]
        article(page, side(page, rows, words["chapters"]), f'{text.drawings.glyph_table()}<h1>{words["field pages"][name]}</h1>{html}', headings, "three fields")
    page = Page(site, lang, "fields", words["pages"]["fields"], "")
    text = Text(page)
    html = text.convert(site.text(lang, "fields-intro.md"))
    page.description = describe(html)
    html += f'<p class="find" hidden><input type="search" id="find" placeholder="{words["filter"]}" aria-label="{words["filter"]}"></p><p class="nothing" hidden>{words["nothing found"]}</p>'
    for name in pages:
        html += f'<h2 id="{name}"><a href="{page.link("fields/" + name)}">{words["field pages"][name]}</a></h2><dl class="index">'
        for record in PAGES[name].split() if name != "values" else values:
            links = " ".join(f'<a href="{page.link(field_target(site, f"{record}.{field}"))}"><code>{field}</code></a>' for field in (schema.defs[record].get("x-key-order") or schema.fields(record)))
            links = links or (words["comma"].join(words["records"][other] for other in schema.forms(record)) if name != "values" else "")
            html += f'<div><dt><a href="{page.link(field_target(site, record))}">{text.markdown.inline(words["records"][record])}</a></dt><dd>{links}</dd></div>'
        html += "</dl>"
    site.save(page, f'<main>{side(page, rows, words["chapters"])}<article>{html}</article><div></div></main>', "three")
