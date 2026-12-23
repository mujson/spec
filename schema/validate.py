#!/usr/bin/env python3
# SPDX-License-Identifier: MIT OR Apache-2.0
"""A validator for the keywords of JSON Schema (draft 2020-12) that mujson.schema.json uses. See README.md.

    validate.py FILE...    prints the first errors of each file; exit status 1 if there are any
"""
import decimal
import itertools
import json
from pathlib import Path
import re
import sys

SCHEMA = Path(__file__).with_name("mujson.schema.json")
# Keywords that say nothing about validity.
ANNOTATIONS = {"$schema", "$id", "$comment", "$defs", "title", "description", "default"}
# Keywords that another one reads.
PARTNERS = {"then": "if", "else": "if", "minContains": "contains", "maxContains": "contains"}
TYPES = {
    "object": lambda value: isinstance(value, dict),
    "array": lambda value: isinstance(value, list),
    "string": lambda value: isinstance(value, str),
    "boolean": lambda value: isinstance(value, bool),
    "number": lambda value: is_number(value),
    "integer": lambda value: is_number(value) and (isinstance(value, int) or value == value.to_integral_value()),
}

sys.set_int_max_str_digits(0)


def is_annotation(word):
    return word in ANNOTATIONS or word.startswith("x-")


def is_number(value):
    return isinstance(value, (int, decimal.Decimal)) and not isinstance(value, bool)


def constant(word):
    raise ValueError(f"{word} is not JSON")


def parse(data):
    """The value of a JSON text; numbers are exact."""
    return json.loads(data.decode("utf-8"), parse_float=decimal.Decimal, parse_constant=constant)


def key(value):
    """A hashable form that is equal for equal JSON values: 1 is 1.0 and is not true."""
    if isinstance(value, dict):
        return "object", frozenset((name, key(member)) for name, member in value.items())
    if isinstance(value, list):
        return "array", tuple(map(key, value))
    return isinstance(value, bool), value


def python_pattern(pattern):
    """`$` is the very end of the string in ECMAScript, in Python also a place before a line feed."""
    tokens = r"\\.|\[(?:\\.|[^\]\\])*\]|\$"
    return re.compile(re.sub(tokens, lambda token: r"\Z" if token[0] == "$" else token[0], pattern))


def step(at, name):
    return f"{at}/{str(name).replace('~', '~0').replace('/', '~1')}"


class Validator:
    def __init__(self, document):
        self.document = document
        self.patterns = {}
        self.references = {}
        self.vocabularies = {}
        self.check(document, "#")

    def check(self, schema, at):
        """Refuses a schema that this program would not apply completely."""
        if isinstance(schema, bool):
            return
        if not isinstance(schema, dict):
            raise ValueError(f"{at}: not a schema")
        for word, argument in schema.items():
            place = step(at, word)
            if word in PARTNERS:
                if PARTNERS[word] not in schema:
                    raise ValueError(f"{place}: without {PARTNERS[word]}")
            elif not is_annotation(word) and not hasattr(self, method(word)):
                raise ValueError(f"{place}: unknown keyword")
            if word in ("properties", "$defs"):
                for name, member in argument.items():
                    self.check(member, step(place, name))
            elif word in ("oneOf", "anyOf", "allOf", "prefixItems"):
                for i, member in enumerate(argument):
                    self.check(member, step(place, i))
            elif word in ("additionalProperties", "propertyNames", "items", "contains", "not", "if", "then", "else"):
                self.check(argument, place)
            elif word == "$ref":
                self.references[argument] = self.resolve(argument)
            elif word == "pattern":
                self.patterns[argument] = python_pattern(argument)
            elif word == "enum":
                self.vocabularies[id(argument)] = {key(value) for value in argument}
            elif word == "type" and argument not in TYPES:
                raise ValueError(f"{place}: unknown type")

    def resolve(self, reference):
        if not reference.startswith("#/"):
            raise ValueError(f"{reference}: only references within the schema are supported")
        target = self.document
        for name in reference[2:].split("/"):
            target = target[name.replace("~1", "/").replace("~0", "~")]
        return target

    def errors(self, value, schema=None, at=""):
        """(JSON Pointer, message) for the breaches found, lazily."""
        schema = self.document if schema is None else schema
        if schema is True:
            return
        if schema is False:
            yield at, "is not allowed"
            return
        for word, argument in schema.items():
            if word not in PARTNERS and not is_annotation(word):
                yield from getattr(self, method(word))(argument, value, at, schema)

    def valid(self, value, schema=None):
        return next(self.errors(value, schema), None) is None

    # Keywords for every type.

    def word_ref(self, argument, value, at, _):
        yield from self.errors(value, self.references[argument], at)

    def word_type(self, argument, value, at, _):
        if not TYPES[argument](value):
            yield at, f"is not of type {argument}"

    def word_const(self, argument, value, at, _):
        if key(value) != key(argument):
            yield at, f"is not {json.dumps(argument)}"

    def word_enum(self, argument, value, at, _):
        if key(value) not in self.vocabularies[id(argument)]:
            yield at, f"is none of {', '.join(map(json.dumps, argument))}"

    def word_oneOf(self, argument, value, at, _):
        matches = sum(self.valid(value, schema) for schema in argument)
        if matches != 1:
            yield at, f"matches {matches} of the {len(argument)} forms, not one"

    def word_anyOf(self, argument, value, at, _):
        if not any(self.valid(value, schema) for schema in argument):
            yield at, "matches no form"

    def word_allOf(self, argument, value, at, _):
        for schema in argument:
            yield from self.errors(value, schema, at)

    def word_not(self, argument, value, at, _):
        if self.valid(value, argument):
            yield at, f"must not match {json.dumps(argument)}"

    def word_if(self, argument, value, at, schema):
        branch = "then" if self.valid(value, argument) else "else"
        yield from self.errors(value, schema.get(branch, True), at)

    # Numbers.

    def word_minimum(self, argument, value, at, _):
        if is_number(value) and value < argument:
            yield at, f"is less than {argument}"

    def word_maximum(self, argument, value, at, _):
        if is_number(value) and value > argument:
            yield at, f"is greater than {argument}"

    def word_exclusiveMinimum(self, argument, value, at, _):
        if is_number(value) and value <= argument:
            yield at, f"is not greater than {argument}"

    # Strings.

    def word_pattern(self, argument, value, at, _):
        if isinstance(value, str) and not self.patterns[argument].search(value):
            yield at, f"does not match {argument}"

    # Arrays.

    def word_items(self, argument, value, at, schema):
        if isinstance(value, list):
            for i in range(len(schema.get("prefixItems", ())), len(value)):
                yield from self.errors(value[i], argument, f"{at}/{i}")

    def word_prefixItems(self, argument, value, at, _):
        if isinstance(value, list):
            for i, (item, schema) in enumerate(zip(value, argument)):
                yield from self.errors(item, schema, f"{at}/{i}")

    def word_contains(self, argument, value, at, schema):
        if isinstance(value, list):
            low, high = schema.get("minContains", 1), schema.get("maxContains", len(value))
            count = sum(self.valid(item, argument) for item in value)
            if not low <= count <= high:
                yield at, f"has {count} items that match {json.dumps(argument)}"

    def word_minItems(self, argument, value, at, _):
        if isinstance(value, list) and len(value) < argument:
            yield at, f"has fewer than {argument} items"

    def word_maxItems(self, argument, value, at, _):
        if isinstance(value, list) and len(value) > argument:
            yield at, f"has more than {argument} items"

    def word_uniqueItems(self, argument, value, at, _):
        if argument and isinstance(value, list) and len(set(map(key, value))) < len(value):
            yield at, "has equal items"

    # Objects.

    def word_required(self, argument, value, at, _):
        if isinstance(value, dict):
            for name in argument:
                if name not in value:
                    yield at, f"lacks {name}"

    def word_dependentRequired(self, argument, value, at, _):
        if isinstance(value, dict):
            for name, others in argument.items():
                if name in value:
                    yield from self.word_required(others, value, at, _)

    def word_properties(self, argument, value, at, _):
        if isinstance(value, dict):
            for name, member in value.items():
                if name in argument:
                    yield from self.errors(member, argument[name], step(at, name))

    def word_additionalProperties(self, argument, value, at, schema):
        if isinstance(value, dict):
            for name, member in value.items():
                if name not in schema.get("properties", ()):
                    yield from self.errors(member, argument, step(at, name))

    def word_propertyNames(self, argument, value, at, _):
        if isinstance(value, dict):
            for name in value:
                yield from self.errors(name, argument, step(at, name))

    def word_minProperties(self, argument, value, at, _):
        if isinstance(value, dict) and len(value) < argument:
            yield at, f"has fewer than {argument} fields"

    def word_maxProperties(self, argument, value, at, _):
        if isinstance(value, dict) and len(value) > argument:
            yield at, f"has more than {argument} fields"


def method(word):
    return f"word_{word.lstrip('$')}"


def load(path=SCHEMA):
    return Validator(json.loads(Path(path).read_text("utf-8")))


def main():
    validator, failed = load(), False
    for name in sys.argv[1:]:
        try:
            found = list(itertools.islice(validator.errors(parse(Path(name).read_bytes())), 5))
        except ValueError as why:
            found = [("", f"is not JSON: {why}")]
        failed |= bool(found)
        print(f"{name}: {'does not validate' if found else 'validates'}")
        for at, message in found:
            print(f"  {at or 'the file'} {message}")
    return failed


if __name__ == "__main__":
    sys.exit(main())
