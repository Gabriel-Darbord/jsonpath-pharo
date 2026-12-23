"
I make the edits that the program replay/replay.py of the repository asks for, and write what they gave, so that this program can check them. See replay/README.md.

	JSONPathReplay run: 'cases.json' to: 'results.jsonl'

I read a JSON array of cases. A case has an `id`, a `document` and `rules`. A rule has an `op`, a `path`, and the `value` of a replacement. When a replacement has no value, a block makes one from the path and the old value of the node.

I make each case three times: with what STONJSON reads by default, with what NeoJSON reads into collections that grow and keep their order, and with the names of the members as symbols, in dictionaries that compare them by identity. I write one JSON object on a line for each.
"
Class {
	#name : 'JSONPathReplay',
	#superclass : 'Object',
	#instVars : [
		'evaluations',
		'writer'
	],
	#category : 'JSONPath-Tests-Edits',
	#package : 'JSONPath-Tests',
	#tag : 'Edits'
}

{ #category : 'running' }
JSONPathReplay class >> run: aPath to: anotherPath [

	aPath asFileReference readStreamDo: [ :cases |
			anotherPath asFileReference
				ensureDelete;
				writeStreamDo: [ :results | self new runCases: cases contents on: results ] ]
]

{ #category : 'running' }
JSONPathReplay class >> runFromEnvironment [
	"Do nothing when JSONPATH_REPLAY_CASES does not name a file."

	| variables |
	variables := OSEnvironment current.
	variables at: 'JSONPATH_REPLAY_CASES' ifPresent: [ :cases | self run: cases to: (variables at: 'JSONPATH_REPLAY_RESULTS') ]
]

{ #category : 'private' }
JSONPathReplay >> add: aRule to: anEdit [

	| path |
	path := aRule at: 'path'.
	(aRule at: 'op') = 'remove' ifTrue: [ ^ anEdit remove: path ].
	aRule at: 'value' ifPresent: [ :value | ^ anEdit replace: path with: value ].
	anEdit replace: path using: [ :node |
			evaluations := evaluations + 1.
			OrderedDictionary new
				at: 'path' put: node path;
				at: 'old' put: node value;
				yourself ]
]

{ #category : 'private' }
JSONPathReplay >> edit: aValue with: rules into: aDictionary [
	"The values are written as text. STONJSON refuses to write one collection twice, and the original and the edited document share some."

	| edit plan |
	edit := JSONPathEdit new.
	rules do: [ :rule | self add: rule to: edit ].
	aDictionary at: 'matches' put: (rules collect: [ :rule | (rule at: 'path') asJSONPath pathsIn: aValue ]).
	plan := edit planFor: aValue.
	aDictionary
		at: 'outcome' put: 'result';
		at: 'preview' put: (plan changes collect: [ :change | self previewOf: change ]);
		at: 'patch' put: (writer value: plan jsonPatch);
		at: 'result' put: (writer value: plan result)
]

{ #category : 'private' }
JSONPathReplay >> previewOf: aChange [

	| preview |
	preview := OrderedDictionary new
		           at: 'path' put: aChange path;
		           at: 'operation' put: aChange operation asString;
		           at: 'old' put: (writer value: aChange oldValue);
		           yourself.
	aChange isRemoval ifFalse: [ preview at: 'new' put: (writer value: aChange newValue) ].
	^ preview
]

{ #category : 'private' }
JSONPathReplay >> resultOf: aCase [
	"The text of the document before and after tells whether the edit changed it."

	| document before result |
	document := aCase at: 'document'.
	before := writer value: document.
	evaluations := 0.
	result := OrderedDictionary new.
	result at: 'id' put: (aCase at: 'id').
	[ self edit: document with: (aCase at: 'rules') into: result ]
		on: JSONPathInvalidExpression , JSONPathEditError
		do: [ :error | self write: error into: result ].
	^ result
		  at: 'evaluations' put: evaluations;
		  at: 'original' put: (writer value: document) = before;
		  yourself
]

{ #category : 'running' }
JSONPathReplay >> runCases: aString on: aStream [

	| cases symbols |
	self
		runEach: (STONJSON fromString: aString)
		reader: 'default'
		writer: [ :value | STONJSON toString: value ]
		on: aStream.
	cases := (NeoJSONReader on: aString readStream)
		         listClass: OrderedCollection;
		         mapClass: OrderedDictionary;
		         next.
	self
		runEach: cases
		reader: 'ordered'
		writer: [ :value | NeoJSONWriter toString: value ]
		on: aStream.
	symbols := (NeoJSONReader on: aString readStream)
		           propertyNamesAsSymbols: true;
		           mapClass: OrderedIdentityDictionary;
		           next.
	cases with: symbols do: [ :case :other | case at: 'document' put: (other at: #document) ].
	self
		runEach: cases
		reader: 'symbols'
		writer: [ :value | NeoJSONWriter toString: value ]
		on: aStream
]

{ #category : 'private' }
JSONPathReplay >> runEach: cases reader: aString writer: aBlock on: aStream [

	writer := aBlock.
	cases do: [ :case |
			aStream
				nextPutAll: (NeoJSONWriter toString: ((self resultOf: case)
								  at: 'reader' put: aString;
								  yourself));
				lf ]
]

{ #category : 'private' }
JSONPathReplay >> write: anError into: aDictionary [

	anError class = JSONPathInvalidExpression ifTrue: [ ^ aDictionary at: 'outcome' put: 'invalid' ].
	anError class = JSONPathRootRemoval ifTrue: [ ^ aDictionary at: 'outcome' put: 'root' ].
	aDictionary
		at: 'outcome' put: 'conflict';
		at: 'conflicts' put: anError paths
]
