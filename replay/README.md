# Replay

This folder checks the edits of the library with programs that share no code with it. Continuous integration runs it. The library does not need it.

1. `replay.py generate` writes edits to make, each with a document and the paths that its expressions match.
2. `JSONPathReplay`, in Pharo, makes these edits. It writes the matches, the preview, the edited document, the JSON Patch, or the error.
3. `replay.py check` works out what each edit should give, and compares.

## Run it

You need Python 3.10 or later, and an image with the group `Tests` of the library.

```sh
python -m venv venv
venv/bin/pip install --require-hashes -r replay/requirements.txt
venv/bin/python replay/replay.py generate cases.json
```

Then, in Pharo, with the full paths of the files:

```smalltalk
JSONPathReplay run: '/path/to/cases.json' to: '/path/to/results.jsonl'
```

And last:

```sh
venv/bin/python replay/replay.py check cases.json results.jsonl
```

`generate` takes a `--seed` and a `--count` of random edits. The same seed gives the same edits.

## The edits

- **Each case of the compliance suite**, replaced and removed. The suite says which paths each expression matches, so nothing here depends on another implementation. The paths must be one of the lists that the suite accepts, with its repetitions. The invalid expressions must be refused.
- **Random edits**, of one to four rules, on random documents. [jsonpath-rfc9535](https://pypi.org/project/jsonpath-rfc9535/) finds their matches. `check` fails when a kind of case that matters is missing, such as a slice that goes backwards, several removals in one array, or a filter that reads a value that another rule changes.
- **A few written by hand**, for the controls below and for members named `-`.

Pharo makes each edit three times, on what these readers give:

- `default`: STONJSON, with an `Array` and a `Dictionary`.
- `ordered`: NeoJSON, with an `OrderedCollection` and an `OrderedDictionary`.
- `symbols`: NeoJSON, with an `Array` and an `OrderedIdentityDictionary`, whose keys are symbols.

For the last two, the order of the members is compared too.

## The comparison

- `replay.py` walks the original document once, and keeps, replaces or leaves out each value at its original place. The result of the library must be the same, and `1`, `1.0` and `true` are different.
- [jsonpatch](https://pypi.org/project/jsonpatch/), with [jsonpointer](https://pypi.org/project/jsonpointer/), applies the JSON Patch to the original document. This must give the same document again.
- When an edit has a conflict, or removes the root, the error must name the right locations, and no block may have run.
- The original document must be the same after the edit.

Two controls show that the comparison finds mistakes. They take good patches and put the removals of an array in the wrong order, or spoil the escapes of a pointer. The comparison must refuse both.

## Members named `-`

jsonpatch 1.33 refuses to replace a member named `-` in an object. RFC 6901 gives a meaning to `-` only in an array, so the patch is right. For these edits, `replay.py` checks that jsonpatch still refuses, and applies the patch with a few lines of its own. The output counts them on a separate line.
