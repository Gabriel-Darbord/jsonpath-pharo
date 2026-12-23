# Edit the matches

An expression can also say what to change in a document. The library answers an edited document. It never changes the one you give.

RFC 9535 defines which values an expression selects. It says nothing about changing them. The rules of this page are the ones of this library.

## Remove personal data from a document

This example removes the expired customers, hides the emails of the others, and clears a note:

```smalltalk
json := STONJSON fromString: '{"customers": [
	{"name": "Ann", "email": "ann@example.org", "expired": false},
	{"name": "Bob", "email": "bob@example.org", "expired": true},
	{"name": "Eve", "email": "eve@example.com"}], "note": "call Ann"}'.

edit := JSONPathEdit new
	remove: '$.customers[?@.expired == true]';
	replace: '$.customers[?@.expired != true].email' using: [ :node | '***@' , (node value copyAfter: $@) ];
	replace: '$.note' with: nil;
	yourself.

plan := edit planFor: json.

plan changes collect: [ :change | change path ].
"#('$[''customers''][1]' '$[''customers''][0][''email'']' '$[''customers''][2][''email'']' '$[''note'']')"

STONJSON toString: plan result.
"{""customers"":[{""name"":""Ann"",""email"":""***@example.org"",""expired"":false},{""name"":""Eve"",""email"":""***@example.com""}],""note"":null}"

STONJSON toString: plan jsonPatch.
"the same changes, for another program"
```

The two filters are the exact opposite of each other. `?!@.expired` would not be: it asks whether the member is missing, so it leaves out a customer with `"expired": false`.

`json` is still the original document. A `Dictionary` can write its members in another order than here.

## One change

| Message | Answer |
|---|---|
| `path removeIn: json` | The document without the matches |
| `path replaceIn: json with: aValue` | The document with this value at each match |
| `path replaceIn: json using: aBlock` | The document with, at each match, what the block answers for its node |

`path` is an expression that is already parsed, such as `'$.note' asJSONPath`.

- **An expression that matches nothing changes nothing.** This is not an error.
- **`nil` is a value.** Replacing with `nil` writes `null`. To delete a member or an element, remove it.
- **The root can be replaced, but not removed.** No document would be left. Removing it signals `JSONPathRootRemoval`.

## Several changes

A `JSONPathEdit` holds rules. `remove:`, `replace:with:` and `replace:using:` each add one. They take a string or a `JSONPath`. A string that is not a valid expression signals its error there, before anything is edited. An edit can be used on many documents.

`applyTo:` answers the edited document. `planFor:` answers a plan, to look at the changes first:

| Message to the plan | Answer |
|---|---|
| `changes` | One `JSONPathChange` for each location that changes |
| `hasChanges` | Whether there is one |
| `result` | The edited document |
| `jsonPatch` | The changes as a JSON Patch |

A change has a `path`, an `operation` (`#replace` or `#remove`), an `oldValue` and, for a replacement, a `newValue`. The path is always the one in the original document, whatever the other changes do.

These are the rules:

- **All expressions are evaluated on the original document.** No rule sees what another rule does. The order of the rules only changes the order of the preview.
- **A rule changes a location once**, even when its expression matches it several times, as `$[0, 0]` does. The block is evaluated once for this location.
- **Two rules cannot change the same location**, even when they do the same thing.
- **Nothing can change both a location and one inside it.** This can happen with a single rule: `$..a` can match a value and another one inside it.

The last two are conflicts. They signal `JSONPathEditConflict`, whose `paths` are all the locations in a conflict. The library looks for conflicts before it evaluates any block.

An edit works completely or not at all. When there is a conflict, or when a block fails, you get the error and no document.

## What your blocks and values must respect

- A block gets the node, with its `value` and its `path`. It must answer a JSON value, and must not change the document.
- The new values are copied, with the objects, arrays and strings in them, and the names of their members. Each place, each `result`, each `newValue` and each `jsonPatch` gets its own copy. So you can change one of them, or the value you gave, and the plan stays the same. A block that puts the old value inside a new one copies this old value.
- **The result shares with the original the values that no change touches.** The objects and arrays that hold a change are new, and so are the names of their members. Copying the rest would cost time and memory. So do not change one of the documents in place if you still need the other. An edit without any change answers the original document itself.
- **A plan is for the document as it was when you asked for the plan.** Its `result` and its `jsonPatch` evaluate no expression and no block again. The plan keeps a copy of each object and array that holds a change, with its own names, so a later change in one of these does nothing to it. It does not copy the values that it shares. These are also in the `oldValue` of its changes. Do not change them while you use the plan, and do not use the plan for another document.

## The classes of the collections

- Dictionaries keep their class. The ones that have an order, such as `OrderedDictionary`, keep it.
- An `Array` and an `OrderedCollection` keep their class.
- When an array of another class is changed, such as an `Interval` or a `ByteArray`, it becomes an `Array`. The original class may not accept the new values.

NeoJSON writes all of them. STONJSON does not write an `OrderedCollection`.

The same collection can be at two places of a document. A change at one place does not change the other.

## JSON Patch

`jsonPatch` answers the operations of [RFC 6902](https://www.rfc-editor.org/rfc/rfc6902.html), as an array of dictionaries. Write it with a JSON writer, and any program that applies JSON Patch can make the same changes to the original document. It does not need to know JSONPath.

```smalltalk
'$[0, 1]' asJSONPath in: [ :path |
	STONJSON toString: ((JSONPathEdit new remove: path) planFor: #( 1 2 3 )) jsonPatch ].
"[{""op"":""remove"",""path"":""/1""},{""op"":""remove"",""path"":""/0""}]"
```

- The operations are only `replace` and `remove`.
- A program applies them one after the other, and removing an element moves the next ones. So the operations change an array from its end to its start. Do not change their order. It is not the order of the preview.
- The paths are pointers of [RFC 6901](https://www.rfc-editor.org/rfc/rfc6901.html), such as `/customers/1`. The empty pointer is the root. A node answers its own with `pointer`.
- The patch does not check that the document is the original one.

The library writes patches. It does not read or apply them.

python-json-patch 1.33 refuses to replace a member named `-` in an object, although RFC 6901 allows it. It removes such a member correctly.

## Other projects

- [gt4json](https://github.com/feenkcom/gt4json) has a class, [`NeoJSONPatch`](https://github.com/feenkcom/gt4json/blob/main/src/GToolkit4NeoJSON/NeoJSONPatch.class.st), that applies JSON Patch operations to values in Pharo. This library is not tested with it.
- [SJsonPath](https://github.com/mumez/SJsonPath) builds JSONPath expressions with messages. [RediStick](https://github.com/mumez/RediStick) is a client for Redis, with a package for the JSON documents that Redis stores.
- An [issue of NeoJSON](https://github.com/svenvc/NeoJSON/issues/22) asks for reading only the part of a JSON text that a path selects. This library does not do that: it needs the whole document, parsed.
