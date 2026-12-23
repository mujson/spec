# The website mujson.org

Static pages, made from the files of this repository. No server program, no scripts or fonts of others, no cookies.

```
python3 site/build.py                                  # writes site/dist; needs only Python 3.11
python3 -m http.server --directory site/dist 8000      # look at it: http://localhost:8000
```

`python3 site/build.py --files --out DIRECTORY` makes pages whose links also work when they are opened from the disk.

## What comes from where

| Pages | Source |
| --- | --- |
| Specification | `spec/*.md`, and the READMEs of `tests/`, `schema/` and `formal/`; the Chinese pages: `spec/zh/*.md` |
| Fields | [mujson.schema.json](../schema/mujson.schema.json); which record stands on which page: `generate/fields.py`; the Chinese sentences: `text/zh/fields.json`, by the English sentence |
| Rules | the names and what the content rules read: the tables of [core.md](../spec/core.md) and [presentation.md](../spec/presentation.md); the order, the drawings and what the presentation rules read: `rules.json`; the words: `text/*/rules.md` |
| Comparison | `text/*/compare.md` and `examples/compare/` |
| the others | `text/*/*.md` |

- `text/en` and `text/zh` hold all words of the pages, one file for a page. `words.json` has the words of the menu, the headings and the records. The Chinese pages have the same headings as the English ones; the build stops when a text, a rule or a caption is missing, and names the sentences of the schema that have no translation. All pages are in both languages.
- The pages of the specification have the anchors of the English headings in both languages; the build translates the links of the Chinese files. Where the English text of a section has changed since its translation, the Chinese page says so below the heading and links to the English section. `spec/zh/sections.json` records what was translated, and `.github/check_translation.py` compares it. Other pages link to the rows of rules and tables, so a new row must be in the Chinese file too, or the build stops.
- A line `{{…}}` in a text puts something into the page: `{{score NAME}}` a drawing, `{{cut NAME "slur": [}}` the field or record of the file that begins with these characters, `{{rule NAME}}` a link. `generate/texts.py` has them all.
- Numbers, such as the version, the number of rules and tests, positions and playing orders, are computed.
- `examples/` holds complete, canonical files, each with its drawing beside it. In `examples/fields`, `Slur.from.1` and `Slur.from.2` are the drawings of the field `from` of the record `Slur`; they differ in this field only.

## Drawings

The drawings are stored, so the build needs no program that draws. They were made from the files with [Verovio](https://www.verovio.org/): stem directions and the sides of marks, curves and texts are first written out as the rules of the specification give them. Then letters become outlines, the parts of the drawing get the JSON Pointer of what they show (`data-at`), and the drawing is cut to the music. The program for this is not in this repository. Someone who changes an example can say so in the pull request; the drawing is then made anew.

## Checks

`build.py` checks what it wrote: well-formed pages, every link and anchor, one name for each thing, no page above 1 MB. Two programs check more:

| | |
| --- | --- |
| `check_layout.py [--chrome PROGRAM]` | opens every page in Chrome at three widths, light and dark: nothing beyond the edge or cut off, readable contrast, scrolling by keyboard, the scripts, and the pages without them. With `--shots DIRECTORY` it photographs the pages. |
| `check_examples.py PATH` | with a built clone of [mujson-rs](https://github.com/mujson/mujson-rs): every example is canonical, the playing orders are those of the reference, and the commands of the page Tools print what the page shows. `--write` stores the output of the tests. |

## Publishing

The workflow [pages.yml](../.github/workflows/pages.yml) builds, checks and publishes the site after each push to `main`. It does nothing while the repository is private or Pages is not switched on. To switch it on:

1. make the repository public;
2. in *Settings, Pages*, choose the source *GitHub Actions* and enter the domain `mujson.org`;
3. at the registrar of the domain, set the records that GitHub names there: for `mujson.org` the four `A` and four `AAAA` addresses of GitHub Pages, and for `www` a `CNAME` to `mujson.github.io`;
4. verify the domain in the settings of the organisation, and switch on *Enforce HTTPS* when the certificate is there;
5. run the workflow once by hand, or push.

## Licences

The programs and the style, `*.py`, `*.css` and `*.js`, are licensed under [MIT](../LICENSE-MIT) or [Apache-2.0](../LICENSE-APACHE), at your option, and the texts under [CC BY 4.0](../spec/LICENSE) by "The MuJSON authors". The files in `examples/` and their drawings are dedicated to the public domain ([CC0 1.0](../tests/LICENSE)); the three songs come from a collection that was released under CC0.
