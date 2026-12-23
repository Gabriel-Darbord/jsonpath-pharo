"
I measure how long expressions and edits take on a large document and on a deeply nested one.

	JSONPathBenchmark new run

answers a table in Markdown, the one of docs/performance.md. It takes a few minutes. Each expression is parsed and evaluated several times, and its time is the shortest one, in milliseconds.

The documents are made by a program and always the same. The large one is like this, with as many items as my size:

	{""limit"": 10, ""items"": [{""id"": 1, ""name"": ""item 1"", ""price"": 0.7, ""tags"": [""tag 1""], ""size"": {""w"": 1, ""h"": 1}}, ...]}

The deep ones are objects, or arrays, each the only child of the one before.
"
Class {
	#name : 'JSONPathBenchmark',
	#superclass : 'Object',
	#instVars : [
		'size',
		'depth',
		'runs',
		'table'
	],
	#category : 'JSONPath-Tests-Benchmarks',
	#package : 'JSONPath-Tests',
	#tag : 'Benchmarks'
}

{ #category : 'accessing' }
JSONPathBenchmark >> deepArray [

	| array |
	array := #(  ).
	depth timesRepeat: [ array := { array } ].
	^ array
]

{ #category : 'accessing' }
JSONPathBenchmark >> deepObject [

	| object |
	object := 'end'.
	depth timesRepeat: [ object := Dictionary with: 'a' -> object ].
	^ object
]

{ #category : 'accessing' }
JSONPathBenchmark >> depth: anInteger [

	depth := anInteger
]

{ #category : 'initialization' }
JSONPathBenchmark >> initialize [

	super initialize.
	size := 100000.
	depth := 1000000.
	runs := 5
]

{ #category : 'accessing' }
JSONPathBenchmark >> itemAt: anInteger [

	^ Dictionary new
		  at: 'id' put: anInteger;
		  at: 'name' put: 'item ' , anInteger printString;
		  at: 'price' put: anInteger * 7 \\ 1000 / 10.0;
		  at: 'tags' put: ((1 to: anInteger \\ 4) collect: [ :each | 'tag ' , each printString ]);
		  at: 'size' put: (Dictionary new
				   at: 'w' put: anInteger \\ 10;
				   at: 'h' put: anInteger \\ 7;
				   yourself);
		  yourself
]

{ #category : 'accessing' }
JSONPathBenchmark >> largeDocument [

	^ Dictionary new
		  at: 'limit' put: 10;
		  at: 'items' put: ((1 to: size) collect: [ :each | self itemAt: each ]);
		  yourself
]

{ #category : 'measuring' }
JSONPathBenchmark >> measure: aLabel editing: aValue with: anEdit [

	self measure: aLabel with: [
			| plan |
			plan := anEdit planFor: aValue.
			plan result.
			plan changes size ]
]

{ #category : 'measuring' }
JSONPathBenchmark >> measure: aLabel refusing: aValue with: anEdit [
	"The edit changes nothing, so its number of changes is 0."

	self measure: aLabel with: [
			[
				anEdit planFor: aValue.
				self error: 'The edit has no conflict' ]
				on: JSONPathEditConflict
				do: [ 0 ] ]
]

{ #category : 'measuring' }
JSONPathBenchmark >> measure: aLabel with: aBlock [
	"The block answers how many matches there are."

	| matches best |
	matches := 0.
	best := (1 to: runs) inject: SmallInteger maxVal into: [ :time :run |
			        Smalltalk garbageCollect.
			        time min: [ matches := aBlock value ] timeToRun asMilliSeconds ].
	table
		nextPutAll: ('| {1} | {2} | {3} |' format: {
						 aLabel.
						 matches.
						 best });
		lf
]

{ #category : 'running' }
JSONPathBenchmark >> run [

	^ String streamContents: [ :stream |
			  table := stream.
			  self writeTitle: 'Large document' unit: 'Matches'.
			  self runLarge.
			  self writeTitle: 'Deep documents' unit: 'Matches'.
			  self runDeep.
			  self writeTitle: 'Small documents' unit: 'Times'.
			  self runSmall.
			  self writeTitle: 'Edits of the large document' unit: 'Changes'.
			  self runLargeEdits.
			  self writeTitle: 'Edits of a deep document' unit: 'Changes'.
			  self runDeepEdits ]
]

{ #category : 'running' }
JSONPathBenchmark >> runDeep [

	| object array |
	array := self deepArray.
	self measure: 'Arrays, `$..*`' with: [ ('$..*' asJSONPath valuesIn: array) size ].
	array := nil.
	object := self deepObject.
	self measure: 'Objects, `$..a`' with: [ ('$..a' asJSONPath valuesIn: object) size ].
	self measure: 'Objects, `$..[?@ == "end"]`, the path of the match' with: [ ('$..[?@ == "end"]' asJSONPath pathsIn: object) size ].
	array := {
		         object.
		         self deepObject }.
	self measure: 'Two equal objects, `$[?@ == $[0]]`' with: [ ('$[?@ == $[0]]' asJSONPath valuesIn: array) size ]
]

{ #category : 'running' }
JSONPathBenchmark >> runDeepEdits [

	| object |
	object := self deepObject.
	self measure: 'Remove `$..[?@ == "end"]`' editing: object with: (JSONPathEdit new remove: '$..[?@ == "end"]').
	self measure: 'Refuse to remove `$..a`' refusing: object with: (JSONPathEdit new remove: '$..a')
]

{ #category : 'running' }
JSONPathBenchmark >> runLarge [

	| document |
	document := self largeDocument.
	#( '$.items[-1].name' '$.items[*].price' '$..price' '$..*' '$.items[?@.price < 10].name' '$.items[?@.price < $.limit].name'
	   '$.items[?@.size.w == 3 && @.size.h == 2]' '$.items[?@.tags == $.items[2].tags]' '$.items[?count(@.tags[*]) == 3]'
	   '$.items[?count($.items[*]) == @.id]' '$.items[?match(@.name, "item 1[0-9]*5")]' '$.items[?search(@.name, "99")]'
	   '$..[?@.w == 3]' ) do: [ :expression |
		self measure: ('`{1}`' format: { expression }) with: [ (expression asJSONPath valuesIn: document) size ] ].
	self measure: '`$.items[?$..price]`, first match only' with: [
			'$.items[?$..price]' asJSONPath firstValueIn: document ifNone: [ nil ].
			1 ].
	self measure: '`$..price`, paths' with: [ ('$..price' asJSONPath pathsIn: document) size ].
	self measure: '`$..price`, first match only' with: [
			'$..price' asJSONPath firstValueIn: document ifNone: [ nil ].
			1 ]
]

{ #category : 'running' }
JSONPathBenchmark >> runLargeEdits [

	| document plan |
	document := self largeDocument.
	#( '$.items[-1]' '$.items[::2]' '$.items[*].price' ) do: [ :expression |
		self measure: ('Remove `{1}`' format: { expression }) editing: document with: (JSONPathEdit new remove: expression) ].
	self measure: 'Replace `$.items[*].price`' editing: document with: (JSONPathEdit new replace: '$.items[*].price' with: 0).
	plan := (JSONPathEdit new remove: '$.items[::2]') planFor: document.
	self measure: 'Write the removal of `$.items[::2]` as JSON Patch' with: [ plan jsonPatch size ].
	self measure: 'Refuse to remove `$..*`' refusing: document with: (JSONPathEdit new remove: '$..*')
]

{ #category : 'running' }
JSONPathBenchmark >> runSmall [

	| document path count string |
	count := size.
	document := self itemAt: 7.
	self measure: 'Parse `$.items[?@.price < 10].name`' with: [
			count timesRepeat: [ '$.items[?@.price < 10].name' asJSONPath ].
			count ].
	path := '$.size.w' asJSONPath.
	self measure: 'Evaluate `$.size.w` on one item, already parsed' with: [
			count timesRepeat: [ path valuesIn: document ].
			count ].
	string := String new: 10000 withAll: $a.
	self measure: 'Match `a{10000}`, one string of 10,000 characters' with: [
			self assert: ((JSONPathRegexp parse: 'a{10000}') matches: string).
			1 ]
]

{ #category : 'accessing' }
JSONPathBenchmark >> runs: anInteger [

	runs := anInteger
]

{ #category : 'accessing' }
JSONPathBenchmark >> size: anInteger [

	size := anInteger
]

{ #category : 'writing' }
JSONPathBenchmark >> writeTitle: aString unit: anotherString [

	table
		lf;
		nextPutAll: ('| {1} | {2} | Milliseconds |' format: {
						 aString.
						 anotherString });
		lf;
		nextPutAll: '|---|---:|---:|';
		lf
]
