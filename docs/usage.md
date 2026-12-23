# Use the library

The examples of this page use this value:

```smalltalk
json := STONJSON fromString: '{"books": [
	{"title": null, "price": 8},
	{"title": "Emma"},
	{"price": 12}]}'.
```

## Evaluate an expression

Send `asJSONPath` to a string, then ask the result for what you need:

```smalltalk
'$.books[*].price' asJSONPath valuesIn: json. "#(8 12)"
```

`asJSONPath` parses the expression. To evaluate an expression many times, parse it once and keep the result:

```smalltalk
titles := JSONPath parse: '$.books[*].title'.
```

`JSONPath parse: aString` and `aString asJSONPath` do the same. A `JSONPath` never changes, so several processes can use the same one.

## Ask for the matches

| Message | Answer |
|---|---|
| `titles valuesIn: json` | The values: `#(nil 'Emma')` |
| `titles pathsIn: json` | The paths: `#('$[''books''][0][''title'']' '$[''books''][1][''title'']')` |
| `titles nodesIn: json` | The nodes. A node has a `value` and a `path`. |
| `titles nodesIn: json do: aBlock` | Evaluates the block with each node, as soon as it is found |
| `titles firstValueIn: json ifNone: aBlock` | The value of the first match: `nil` here |
| `titles firstNodeIn: json ifNone: aBlock` | The node of the first match |
| `titles hasMatchIn: json` | Whether there is a match: `true` |

The last three stop at the first match. The rest of the JSON is not searched.

An expression that matches nothing is not an error. It answers an empty array.

Some rules to know:

- **A missing member is not a null member.** The first book has a null title. It matches, with `nil` as its value. The third book has no title. It does not match. This is why the messages for the first match take a block: `nil` can be a value.
- **Two matches can have equal values.** They stay two matches. The same value can also match twice, for example with `$.books[0, 0]`.
- **A path is an expression.** It is the normalized path of RFC 9535. Evaluated on the same JSON, it selects the same value and nothing else.

To replace or remove the matches, see [Edit the matches](edits.md).

## The JSON

The value can come from any parser, or from your own code. The library looks at what the objects are:

| JSON | Pharo |
|---|---|
| Object | A dictionary: `Dictionary`, `OrderedDictionary`, `NeoJSONObject`... Its keys are strings or symbols. They must be symbols in a dictionary that compares them by identity, such as `IdentityDictionary`. |
| Array | A sequenceable collection: `Array`, `OrderedCollection`... |
| String | A string or a symbol |
| Number | Any number |
| `true`, `false`, `null` | `true`, `false`, `nil` |

With NeoJSON:

```smalltalk
'$[?@.a]' asJSONPath valuesIn: (NeoJSONReader fromString: '[{"a": 1}, {"b": 2}]').
```

RFC 9535 does not define an order for the members of an object. This library follows the order of the dictionary. A `Dictionary` does not keep the order of the JSON text. An `OrderedDictionary` does, and NeoJSON can make them:

```smalltalk
(NeoJSONReader on: aString readStream)
	mapClass: OrderedDictionary;
	next
```

## Errors

An expression that RFC 9535 does not allow signals `JSONPathInvalidExpression`. The error knows the `expression` and the `position` of the problem in it. The first character has position 1:

```smalltalk
[ '$.books[0,]' asJSONPath ]
	on: JSONPathInvalidExpression
	do: [ :error | error position ]. "11"
```

Its message is `Expected a selector, at position 11 of '$.books[0,]'`.

All errors in an expression are found when it is parsed. This includes a function with a wrong argument. A valid expression can then be evaluated on any JSON without an error. [Editing](edits.md) has errors of its own.
