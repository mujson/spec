# SPDX-License-Identifier: MIT OR Apache-2.0
"""Tests of the validator, and of the patterns of the schema. Run: python3 test_validate.py"""
from decimal import Decimal
import itertools
import json
import shutil
import subprocess
import unittest

import validate

NODE = shutil.which("node")
SCHEMA = validate.load()

# (kind of string, accepted, refused)
STRINGS = [
    ("Name", ["n1", "m.1", "Über", "scores", "\ufeff"], ["", "score", "a b", "a@b", "a\u0085", "a\u3000", "a\n", "\ufffe"]),
    ("PositiveRational", ["3", "3/2", "+3/+2", "-3/-2", "03/02"], ["0", "0/3", "-3", "3/-2", "3/0", "1.5", " 3", "3\n", "3/2/1", ""]),
    ("NonnegativeRational", ["0", "-0", "0/3", "-0/-3", "3/2"], ["-1", "0/0", "end"]),
    ("LocalCut", ["0", "end", "3/2"], ["-1/2", "m1@0"]),
    ("GlobalCut", ["m1", "m1@0", "m1@end", "m1@3/2", "scorer@1"], ["score", "score@1", "@1", "m1@", "m1@-1", "m1@@1", "m1@END"]),
    ("NoteAttack", ["n", "n@0", "n@0/2"], ["n@1", "n@end"]),
    ("NotePoint", ["n", "n@0", "n@end"], ["n@1", "score@end"]),
    ("PitchClass", ["C", "Fb", "G##"], ["c", "H", "C###", "C#b", "C4"]),
    ("MetronomeValue", ["4", "4.", "breve.."], ["4...", "measure", "3", ".", ""]),
    ("TupletRatio", ["3:2", "03:2", "64:64"], ["65:2", "0:2", "3", "3:2:1", "3/2"]),
    ("TimeSignature", ["4/4", "3+2/8", "2/4+3/8", "3+2/8+1/4", "04/04", "senza_misura", "1024/1024", "+".join(["1"] * 16) + "/4"],
     ["4", "4/3", "0/4", "4/4+3", "4/2048", "3/4 ", "+".join(["1"] * 17) + "/4", ""]),
    ("Interval", ["+P1", "-M2", "+m3", "-A4", "+dd5", "+P71", "-M02", "+" + "A" * 120 + "1"],
     ["P1", "+M4", "+P2", "+P72", "+P0", "+Ad4", "+" + "A" * 121 + "1"]),
    ("ChordSymbol", ["C", "Cmaj7(b9)/E", "N.C.", "NC", " F♯m7b5 ", "c-7", "Solmin7", "B𝄫dim7", "C°", "C7(b9, #9)", "Cmin", "CΔ9", "CmΔ", "C(add2)", "C(omit5)", "C(no3)", "C+7", "C/G"],
     ["", "H", "C7b9", "C(b9", "C()", "C(9)", "C(add02)", "C(b100)", "C/", "C/E/G", "N.C./E", "Cmin7min", "C (b9)", "dO"]),
    ("RuleSet", ["standard/1", "standard/12", "unspecified", "com.example.my-house/3"], ["standard", "standard/0", "standard/01", "house/1", "com.-a/1", "Com.example/1", "unspecified/1"]),
    ("Fingering", ["1", "1 5-4-3", "0"], ["", "6", "1  2", "1-", " 1", "1,2", "1" + " 1" * 2048]),
    ("Color", ["#a0B1c2", "#80a0B1c2"], ["#00a0b1c2", "a0b1c2", "#a0b1c", "#a0b1c2d"]),
    ("LanguageTag", ["de", "zh-Hant", "x-klingon", "i-klingon", "de-CH-1996", "zh-min-nan", "EN-gb-OED", "sgn-BE-fr", "art-lojban", "sl-rozaj-biske-1994", "en-a-bbb-x-a", "abcdefgh"],
     ["d", "x", "de_CH", "123", "de-", "de-123456789", "de-a", "de-DE-DE", "de-x", "zh-cmn-yue-hak-nan"]),
    ("PlainText", ["Piano", " a ", "a*b$c\\"], ["", " ", "\u00ad\t", "\ue000", "a\u0001"]),
    ("PrintedText", ["a", "*a* **b**", "${segno}", "$$", "\\*", "a\nb", "$${auto}", "${autopilot}"],
     ["", " ", "**", "${auto}", "a${auto}", "$", "${}", "${se gno}", "\\a", "a\\", "\ue000", "a\u0001"]),
    ("PrintedTextOrEmpty", ["", "a"], [" ", "${auto}"]),
    ("PrintedTextWithAuto", ["${auto}", "a (${auto})"], ["", "${auto", " "]),
    ("PrintedTextWithAutoOrEmpty", ["", "${auto}"], [" ", "$"]),
]


def pitches():
    """Every spelling of these octaves, with whether its key number is from 0 to 127."""
    steps = dict(C=0, D=2, E=4, F=5, G=7, A=9, B=11)
    for (letter, step), (sign, alteration), octave in itertools.product(
            steps.items(), {"": 0, "#": 1, "##": 2, "b": -1, "bb": -2}.items(), range(-4, 13)):
        fits = 0 <= 12 * (octave + 1) + step + alteration <= 127
        yield f"{letter}{sign}{octave}", fits
        yield f"{letter}{sign}{str(octave).replace('-', '-0') if octave < 0 else f'0{octave}'}", fits


def samples():
    for kind, accepted, refused in STRINGS:
        yield from ((kind, text, True) for text in accepted)
        yield from ((kind, text, False) for text in refused)
    for text, fits in pitches():
        yield "Pitch", text, fits
        yield "PitchOrRest", text, fits
        if "#" not in text and "b" not in text:
            yield "NaturalPitch", text, fits


class Keywords(unittest.TestCase):
    def assert_schema(self, schema, accepted, refused):
        validator = validate.Validator(schema)
        for value in accepted:
            self.assertEqual(list(validator.errors(value)), [], (schema, value))
        for value in refused:
            self.assertTrue(list(validator.errors(value)), (schema, value))

    def test_types(self):
        self.assert_schema({"type": "integer"}, [1, 10**400, Decimal("1.0")], [Decimal("1.5"), True, "1", None])
        self.assert_schema({"type": "number"}, [1, Decimal("1.5")], [True, "1"])
        self.assert_schema({"type": "boolean"}, [True], [1, 0])
        self.assert_schema({"type": "object"}, [{}], [[]])
        self.assert_schema({"type": "array"}, [[]], [{}])
        self.assert_schema({"type": "string"}, [""], [1])

    def test_equality(self):
        self.assert_schema({"const": 1}, [1, Decimal("1.0")], [True, "1", 2])
        self.assert_schema({"enum": ["a", False]}, ["a", False], [0, "b"])
        self.assert_schema({"uniqueItems": True}, [[1, True, "1"], [{"a": 1}, {"a": 2}], 1],
                           [[1, Decimal("1.0")], [{"a": 1, "b": 2}, {"b": 2, "a": 1}]])

    def test_numbers(self):
        self.assert_schema({"minimum": 1, "maximum": 3}, [1, 3, "0"], [0, 4])
        self.assert_schema({"exclusiveMinimum": 0}, [Decimal("1e-400")], [0, -1])

    def test_patterns_search_and_end_at_the_end(self):
        self.assert_schema({"pattern": "b"}, ["abc", 1], ["ac"])
        self.assert_schema({"pattern": "^a$"}, ["a"], ["a\n"])
        self.assert_schema({"pattern": r"^[$]\$$"}, ["$$"], ["$", "$$\n"])

    def test_arrays(self):
        self.assert_schema({"minItems": 1, "maxItems": 2}, [[1], [1, 2], "abc"], [[], [1, 2, 3]])
        self.assert_schema({"prefixItems": [{"const": 1}], "items": {"const": 2}}, [[], [1], [1, 2, 2]], [[2], [1, 1]])
        self.assert_schema({"contains": {"const": 1}}, [[2, 1]], [[], [2]])
        self.assert_schema({"contains": {"const": 1}, "minContains": 0, "maxContains": 1}, [[], [1]], [[1, 1]])

    def test_objects(self):
        self.assert_schema({"required": ["a"]}, [{"a": 1}, []], [{}])
        self.assert_schema({"dependentRequired": {"a": ["b"]}}, [{}, {"b": 1}, {"a": 1, "b": 1}], [{"a": 1}])
        self.assert_schema({"properties": {"a": {"const": 1}}, "additionalProperties": False}, [{}, {"a": 1}], [{"a": 2}, {"b": 1}])
        self.assert_schema({"propertyNames": {"pattern": "^a"}, "additionalProperties": {"type": "integer"}}, [{"ab": 1}], [{"b": 1}, {"a": "1"}])
        self.assert_schema({"minProperties": 1, "maxProperties": 1}, [{"a": 1}, []], [{}, {"a": 1, "b": 1}])

    def test_combinations(self):
        self.assert_schema({"oneOf": [{"minimum": 1}, {"maximum": 2}]}, [0, 3], [1, 2])
        self.assert_schema({"anyOf": [{"const": 1}, {"const": 2}]}, [1, 2], [3])
        self.assert_schema({"allOf": [{"minimum": 1}, {"maximum": 2}]}, [1, 2], [0, 3])
        self.assert_schema({"not": {"const": 1}}, [2], [1])
        self.assert_schema({"if": {"const": 1}, "then": False, "else": {"const": 2}}, [2], [1, 3])
        self.assert_schema({"if": {"const": 1}, "then": True}, [1, 5], [])

    def test_references(self):
        tree = {"$ref": "#/$defs/tree", "$defs": {"tree": {"additionalProperties": {"$ref": "#/$defs/tree"}, "type": "object"}}}
        self.assert_schema(tree, [{"a": {"b": {}}}], [{"a": {"b": 1}}])

    def test_the_place_of_an_error(self):
        validator = validate.Validator({"properties": {"a/b": {"items": {"type": "string"}}}})
        self.assertEqual([at for at, _ in validator.errors({"a/b": ["", 1]})], ["/a~1b/1"])

    def test_what_it_does_not_know_is_refused(self):
        for schema in [{"format": "date"}, {"items": {"multipleOf": 2}}, {"then": True}, {"maxContains": 1},
                       {"type": "null"}, {"$ref": "other.json"}, {"properties": {"a": 1}}]:
            with self.assertRaises((ValueError, KeyError)):
                validate.Validator(schema)
        validate.Validator({"x-anything": 1, "description": ""})


class Patterns(unittest.TestCase):
    def test_strings(self):
        for kind, text, accepted in samples():
            self.assertEqual(SCHEMA.valid(text, SCHEMA.references[f"#/$defs/{kind}"]), accepted, (kind, text))

    def test_every_kind_of_string_has_samples(self):
        kinds = {name for name, schema in SCHEMA.document["$defs"].items() if "pattern" in schema}
        self.assertEqual(kinds - {kind for kind, _, _ in samples()}, {"Text", "GlyphName"})

    @unittest.skipUnless(NODE, "no node")
    def test_strings_in_ecmascript(self):
        rows = [[SCHEMA.document["$defs"][kind]["pattern"], text, accepted] for kind, text, accepted in samples()]
        script = """const rows = JSON.parse(require("fs").readFileSync(0, "utf8"));
            for (const flags of ["", "u"])
              for (const [pattern, text, accepted] of rows)
                if (new RegExp(pattern, flags).test(text) !== accepted) console.log(flags, JSON.stringify(text), pattern);"""
        done = subprocess.run([NODE, "-e", script], input=json.dumps(rows).encode(), stdout=subprocess.PIPE, check=True)
        self.assertEqual(done.stdout.decode(), "")


if __name__ == "__main__":
    unittest.main()
