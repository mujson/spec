# Contributing

**Questions and defects** go into an [issue](https://github.com/mujson/spec/issues). Helpful are the section, the file or a small score that shows the problem, and what you expected.

**A change of the format** begins with an issue too, before any text. It needs

1. a real score that the format cannot write, or that a rule gives a wrong result for: which work and edition, which measure, and how the page looks there. One constructed example is not enough;
2. a rule that is stated in one place and that covers the case without an exception for it. What can be derived is not written in the file;
3. tests that show the rule: a refused file, or an accepted one with its values.

A change of a record also changes the [reference implementation](https://github.com/mujson/mujson-rs), from which the schema and the tests are generated. Do not edit `schema/mujson.schema.json` or the files in the directories of `tests/` by hand; name the change in the issue or send it to mujson-rs.

Corrections of the text that change no rule can come as a pull request at once. The comments `<!-- … -->` in the documents mark the tables that a program of mujson-rs compares with the implementation; please leave them where they are.

The [Chinese translation](spec/zh/README.md) may be behind the English text; `check_translation.py` then names the sections, and the website marks them. Someone who brings a section up to date runs it once with `--record` and the name of the file. [terms.md](spec/zh/terms.md) has the Chinese terms.

The checks of this repository need only Python 3.11, and Lean for `formal/`:

```
python3 .github/check_links.py
python3 .github/check_translation.py
python3 schema/coverage.py
python3 schema/test_validate.py
(cd formal && lake build)
```

What you contribute is licensed like the part that it changes ([README.md](README.md#licences)).
