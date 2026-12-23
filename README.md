# JSONPath for Pharo

[![Pharo](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://github.com/pharo-project/Pharo)
[![CI](https://github.com/Gabriel-Darbord/pharo-jsonpath/actions/workflows/ci.yml/badge.svg?branch=main&event=push)](https://github.com/Gabriel-Darbord/pharo-jsonpath/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush)

JSONPath selects values in JSON with a short expression. This library evaluates such expressions on JSON that a Pharo program has already parsed. For each match, it gives the value and the path of the value. It can also replace or remove the matches, and answer the edited JSON.

It implements all of [RFC 9535](https://www.rfc-editor.org/rfc/rfc9535.html), the standard for JSONPath, and passes every case of the [compliance test suite](https://github.com/jsonpath-standard/jsonpath-compliance-test-suite). It depends on no other project.

```smalltalk
json := STONJSON fromString: '{"books": [
	{"title": "Emma", "price": 8},
	{"title": "Ivanhoe", "price": 12},
	{"title": "Dracula", "price": 9}]}'.

cheap := '$.books[?@.price < 10].title' asJSONPath.

cheap valuesIn: json. "#('Emma' 'Dracula')"
cheap pathsIn: json.  "#('$[''books''][0][''title'']' '$[''books''][2][''title'']')"

'$.books[?@.price > 10]' asJSONPath removeIn: json. "a new value, without Ivanhoe"
```

## Load it

In Pharo 13 or later:

```smalltalk
Metacello new
	baseline: 'JSONPath';
	repository: 'github://Gabriel-Darbord/pharo-jsonpath:main/src';
	load
```

This loads the library only. Use `load: 'Tests'` to load its tests too, together with [NeoJSON](https://github.com/svenvc/NeoJSON), which only the tests need.

## What it does not cover

- It does not read JSON text. Use a parser first, such as STONJSON, which is in Pharo, or NeoJSON.
- It does not change the JSON in place. Editing answers a new value.
- It writes changes as JSON Patch, but does not read or apply a JSON Patch.
- It has the five functions of RFC 9535, and no way to add others.
- Regular expressions are the ones of [RFC 9485](https://www.rfc-editor.org/rfc/rfc9485.html). This is a small language: `\d` and `(?:a)`, for example, are not in it.

## Documentation

- [Use the library](docs/usage.md): the messages to send, the matches, the errors, the JSON parsers.
- [Write expressions](docs/expressions.md): selectors, filters, how values are compared, functions.
- [Edit the matches](docs/edits.md): replace or remove them, see the changes first, write them as JSON Patch.
- [Regular expressions](docs/regular-expressions.md): what `match` and `search` accept.
- [Performance](docs/performance.md): how long expressions and edits take on large and deep documents.
- [Tests](docs/tests.md): how to run the tests, the compliance suite, the replay of edits and the benchmarks.
- [Changelog](CHANGELOG.md)

## License

[MIT](LICENSE). Two folders hold files from other projects, with their own licences: [`compliance`](compliance/README.md) and [`unicode`](unicode/README.md).
