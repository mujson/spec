# SPDX-License-Identifier: MIT OR Apache-2.0
"""Markdown as the documents of this repository use it: headings, paragraphs, lists, tables, code, quotations, links,
emphasis. Anchors are those that GitHub gives the headings, so a link works in both places."""
import html
import re
from html import escape

LIST = re.compile(r"( *)([-*]|\d+\.) +(.*)")


def paint(line):
    """A line of JSON or XML with the names of its fields or elements marked."""
    text = re.sub(r'("(?:[^"\\]|\\.)*")(?=:)', r"<i>\1</i>", escape(line, quote=False))
    return re.sub(r"(&lt;/?)([a-z][\w-]*)", r"\1<i>\2</i>", text)


def code(text, language="json"):
    """A block of code. Long lines are folded under their beginning."""
    rows = []
    for line in text.rstrip("\n").split("\n"):
        body = line.lstrip(" ")
        shown = paint(body) if language in ("json", "xml") else escape(body, quote=False)
        rows.append(f'<span class="l" style="--i:{len(line) - len(body)}">{shown or "&nbsp;"}</span>')
    return f'<pre class="code" tabindex="0">{"".join(rows)}</pre>'


def anchor(heading):
    """The anchor that GitHub gives a heading (as in .github/check_links.py)."""
    text = re.sub(r"\[([^\]]*)\]\([^)]*\)", r"\1", heading).lower()
    return "".join(c for c in text if c.isalnum() or c in " -_").strip().replace(" ", "-")


class Markdown:
    """Turns a text into HTML. `link` gives the address for the target of a link; `directive` the HTML of a line {{…}};
    `span` that of {{…}} inside a line; `row` may give the attributes of a table row."""

    def __init__(self, link, directive=None, span=None, row=None, anchors=None):
        self.link, self.directive, self.span, self.row = link, directive, span, row
        self.anchors = list(anchors) if anchors else None  # those of the English text below its title, for a translation
        self.seen = {}
        self.headings = []  # (level, anchor, HTML)

    # --- inside a line ---------------------------------------------------------------------

    def inline(self, text):
        kept = []

        def keep(value):
            kept.append(value)
            return f"\0{len(kept) - 1}\0"

        text = re.sub(r"\{\{(.+?)\}\}(?!\})", lambda m: keep(self.span(m[1])), text) if self.span else text
        text = re.sub(r"(`+)(.+?)\1", lambda m: keep(f"<code>{escape(m[2].strip() if len(m[1]) > 1 else m[2], quote=False)}</code>"), text)
        text = re.sub(r"\\([\\`*_{}\[\]()#+.!|<>-])", lambda m: keep(escape(m[1], quote=False)), text)
        text = re.sub(r"</?(?:sup|sub|br)>", lambda m: keep(m[0]), text)
        text = re.sub(r"<(https?://[^>\s]+)>", lambda m: keep(self.anchor_tag(m[1], escape(m[1]))), text)
        text = escape(text, quote=False)
        text = re.sub(r"\[((?:[^\[\]]|\[[^\]]*\])*)\]\(([^)\s]*)\)", lambda m: keep(self.anchor_tag(html.unescape(m[2]), self.emphasis(m[1]))), text)
        text = self.emphasis(text)
        while "\0" in text:
            text = re.sub(r"\0(\d+)\0", lambda m: kept[int(m[1])], text)
        return text

    @staticmethod
    def emphasis(text):
        text = re.sub(r"\*\*(?=\S)(.+?)(?<=\S)\*\*", r"<strong>\1</strong>", text)
        return re.sub(r"(?<![\w*])\*(?=[^\s*])(.+?)(?<=[^\s*])\*(?![A-Za-z0-9*])", r"<em>\1</em>", text)

    def anchor_tag(self, target, inner):
        address = self.link(target)
        return f'<a href="{escape(address)}">{inner}</a>' if address is not None else inner

    # --- blocks ----------------------------------------------------------------------------

    def convert(self, text):
        return "\n".join(self.blocks(re.sub(r"(?m)^<!--.*?-->\n|<!--.*?-->", "", text).split("\n")))

    def heading(self, level, text):
        if self.anchors is not None and level > 1:
            name = self.anchors.pop(0)
        else:
            name = anchor(text)
            count = self.seen[name] = self.seen.get(name, -1) + 1
            name = f"{name}-{count}" if count else name
        body = self.inline(text)
        self.headings.append((level, name, body))
        mark = "" if level == 1 else f'<a class="here" href="#{name}" aria-label="#">#</a>'
        return f'<h{level} id="{name}">{body}{mark}</h{level}>'

    def blocks(self, lines):
        out, i = [], 0
        while i < len(lines):
            line = lines[i]
            if not line.strip():
                i += 1
            elif fence := re.match(r"( *)```(\w*)", line):
                end = next(k for k in range(i + 1, len(lines)) if lines[k].strip() == "```")
                body = "\n".join(row.removeprefix(fence[1]) for row in lines[i + 1:end])
                out.append(code(body, fence[2]))
                i = end + 1
            elif self.directive and (call := re.fullmatch(r"\{\{(.+)\}\}", line.strip())):
                out.append(self.directive(call[1]))
                i += 1
            elif self.directive and re.fullmatch(r"</?div[^>]*>", line.strip()):
                out.append(line.strip())
                i += 1
            elif head := re.match(r"(#{1,6}) +(.*)", line):
                out.append(self.heading(len(head[1]), head[2].strip()))
                i += 1
            elif re.fullmatch(r"-{3,}", line.strip()):
                i += 1  # the headings already have a line above them
            elif line.startswith(">"):
                end = next((k for k in range(i, len(lines)) if not lines[k].startswith(">")), len(lines))
                out.append("<blockquote>" + "\n".join(self.blocks([row[1:].removeprefix(" ") for row in lines[i:end]])) + "</blockquote>")
                i = end
            elif line.startswith("|") and i + 1 < len(lines) and re.fullmatch(r"\|[\s:|-]+\|", lines[i + 1].strip()):
                end = next((k for k in range(i, len(lines)) if not lines[k].startswith("|")), len(lines))
                out.append(self.table(lines[i:end]))
                i = end
            elif LIST.match(line):
                i, block = self.list(lines, i)
                out.append(block)
            else:
                end = i + 1
                while end < len(lines) and lines[end].strip() and not re.match(r"```|#{1,6} |\||>|\{\{|</?div", lines[end]) and not LIST.match(lines[end]):
                    end += 1
                out.append(f"<p>{self.inline(' '.join(row.strip() for row in lines[i:end]))}</p>")
                i = end
        return out

    def list(self, lines, i):
        first = LIST.match(lines[i])
        indent, ordered = len(first[1]), first[2][0].isdigit()
        items, loose = [], False
        while i < len(lines):
            match = LIST.match(lines[i])
            if not match or len(match[1]) != indent or match[2][0].isdigit() != ordered:
                break
            width = len(match[0]) - len(match[3])
            body, i = [match[3]], i + 1
            while i < len(lines) and (not lines[i].strip() or len(lines[i]) - len(lines[i].lstrip()) > indent):
                if not lines[i].strip() and not (i + 1 < len(lines) and len(lines[i + 1]) - len(lines[i + 1].lstrip()) > indent):
                    break
                body.append(lines[i][min(width, len(lines[i]) - len(lines[i].lstrip())):])
                i += 1
            items.append(self.blocks(body))
            if i < len(lines) and not lines[i].strip() and i + 1 < len(lines) and LIST.match(lines[i + 1]) and len(LIST.match(lines[i + 1])[1]) == indent:
                loose, i = True, i + 1
        tag = "ol" if ordered else "ul"
        shown = "".join("<li>" + "\n".join(re.sub(r"^<p>(.*)</p>$", r"\1", block, flags=re.S) if n == 0 and not loose else block
                                           for n, block in enumerate(item)) + "</li>" for item in items)
        return i, f"<{tag}>{shown}</{tag}>"

    @staticmethod
    def cells(line):
        line = re.sub(r"`[^`]*`", lambda m: m[0].replace("\\|", "\1"), line.strip().strip("|"))
        return [cell.strip().replace("\1", "|") for cell in re.split(r"(?<!\\)\|", line)]

    def table(self, lines):
        head, rows = self.cells(lines[0]), [self.cells(line) for line in lines[2:]]
        top = "<thead><tr>" + "".join(f"<th>{self.inline(cell)}</th>" for cell in head) + "</tr></thead>" if any(head) else ""
        body = "".join(f'<tr{self.row(row) if self.row else ""}>' + "".join(f"<td>{self.inline(cell)}</td>" for cell in row) + "</tr>" for row in rows)
        return f'<div class="wide" tabindex="0"><table class="c{len(head)}">{top}<tbody>{body}</tbody></table></div>'
