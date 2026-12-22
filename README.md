# JSONPath

Queries on parsed JSON for Pharo, with the JSONPath expressions of [RFC 9535](https://www.rfc-editor.org/rfc/rfc9535.html).

```smalltalk
json := STONJSON fromString: '{"books": [
	{"title": "Emma", "price": 8},
	{"title": null},
	{"price": 12}]}'.

nodes := (JSONPath parse: '$.books[*].title') nodesIn: json.

nodes collect: [ :node | node value ]. "#('Emma' nil)"
nodes collect: [ :node | node path ].  "#('$[''books''][0][''title'']' '$[''books''][1][''title'']')"
```

Each match is a node, with its value and its normalized path. The second book has a null title, which matches. The third has none, which does not. An expression that matches nothing answers an empty array.

It works on what Pharo's JSON parsers give: dictionaries, arrays, strings, numbers, booleans and nil. RFC 9535 leaves the order of the members of an object open; here it is the one of the dictionary.

## Load it

In Pharo 13 or later, from a clone of this repository:

```smalltalk
Metacello new
	baseline: 'JSONPath';
	repository: 'tonel:///path/to/JSONPath/src';
	load
```

This loads the tests too. `load: 'Core'` leaves them out. There are no dependencies.

## What it understands

| | |
|---|---|
| Names | `$.store`, `$['store']`, `$["store"]` |
| Indices | `$[0]`, `$[-1]` for the last |
| Wildcards | `$.*`, `$[*]` |
| Slices | `$[1:3]`, `$[:2]`, `$[::-1]` |
| Descendants | `$..price`, `$..[0]`, `$..*` |
| Unions | `$[0, -1, 'name', 2:4]` |

An invalid expression signals `JSONPathInvalidExpression`, which knows its `position`, counted from 1:

```smalltalk
JSONPath parse: '$.books[0,]'. "Expected a selector, at position 11 of '$.books[0,]'"
```

## What is not there yet

Filters, such as `$[?@.price < 10]`, and the functions used in them. An expression with a filter signals `JSONPathUnsupportedExpression`, at the position of the filter. What follows the filter is not read, so the expression may also be invalid.

Both errors are a `JSONPathError`.

## Checked by the compliance suite

The tests run the [JSONPath compliance test suite](https://github.com/jsonpath-standard/jsonpath-compliance-test-suite), stored in [`compliance`](compliance). Of its 753 cases, 339 pass, 0 fail and 414 are not supported: the ones with a filter. This library therefore does not comply with RFC 9535 yet.

```smalltalk
suite := JSONPathComplianceSuite run. "753 cases: 339 passed, 0 failed, 414 not supported"
suite cases.                          "each with its outcome"
```

## License

MIT. The compliance suite has [its own licence](compliance/LICENSE).
