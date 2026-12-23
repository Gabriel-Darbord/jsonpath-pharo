"
I am a JSONPath expression, as RFC 9535 defines it. Parse me once, from a string, and evaluate me on any number of values:

	| json titles |
	json := STONJSON fromString: '{""books"": [{""title"": ""Emma"", ""price"": 8}, {""title"": null}]}'.
	titles := JSONPath parse: '$.books[*].title'.
	titles valuesIn: json. ""#('Emma' nil)""
	titles pathsIn: json. ""#('$[''books''][0][''title'']' '$[''books''][1][''title'']')""

For an expression used only once, String>>#asJSONPath is shorter:

	'$.books[?@.price < 10].title' asJSONPath valuesIn: json. ""#('Emma')""

A match is a JSONPathNode, which knows its value and its path. I give all the matches as an Array, in the order of RFC 9535, or only the first one. Asking for the first one, or whether there is one, stops at it:

	titles nodesIn: json.
	titles firstValueIn: json ifNone: [ 'no title' ]. ""'Emma'""
	titles hasMatchIn: json. ""true""

I can also answer an edited document, and leave the original one as it is. For several changes at once, or to see them first, use a JSONPathEdit:

	'$.books[?@.title == null]' asJSONPath removeIn: json.
	'$.books[*].price' asJSONPath replaceIn: json using: [ :node | node value * 2 ].

The value to evaluate me on is what a JSON parser gives: dictionaries for objects, sequenceable collections for arrays, and strings, numbers, booleans and nil.

Parsing signals JSONPathInvalidExpression for an expression that RFC 9535 does not allow. Evaluating signals nothing: an expression that does not fit the value has no match.

Evaluating does not change me, so that several processes can share me.
"
Class {
	#name : 'JSONPath',
	#superclass : 'Object',
	#instVars : [
		'expression',
		'query'
	],
	#category : 'JSONPath-Core',
	#package : 'JSONPath',
	#tag : 'Core'
}

{ #category : 'instance creation' }
JSONPath class >> expression: aString query: aQuery [

	^ self new initializeExpression: aString query: aQuery
]

{ #category : 'instance creation' }
JSONPath class >> parse: aString [

	^ self expression: aString query: (JSONPathParser on: aString) parse
]

{ #category : 'converting' }
JSONPath >> asJSONPath [
	"A JSONPathEdit takes an expression or its string."

	^ self
]

{ #category : 'accessing' }
JSONPath >> expression [

	^ expression
]

{ #category : 'evaluating' }
JSONPath >> firstNodeIn: aValue ifNone: aBlock [

	self nodesIn: aValue do: [ :node | ^ node ].
	^ aBlock value
]

{ #category : 'evaluating' }
JSONPath >> firstValueIn: aValue ifNone: aBlock [
	"The value of the first match can be nil, for null. Only the block tells that there is no match."

	self nodesIn: aValue do: [ :node | ^ node value ].
	^ aBlock value
]

{ #category : 'evaluating' }
JSONPath >> hasMatchIn: aValue [

	self nodesIn: aValue do: [ :node | ^ true ].
	^ false
]

{ #category : 'initialization' }
JSONPath >> initializeExpression: aString query: aQuery [

	expression := aString.
	query := aQuery
]

{ #category : 'evaluating' }
JSONPath >> nodesIn: aValue [
	"Answer the matches in the order of the expression, duplicates included."

	^ self nodesIn: aValue collect: [ :node | node ]
]

{ #category : 'private' }
JSONPath >> nodesIn: aValue collect: aBlock [

	^ Array streamContents: [ :stream | self nodesIn: aValue do: [ :node | stream nextPut: (aBlock value: node) ] ]
]

{ #category : 'evaluating' }
JSONPath >> nodesIn: aValue do: aBlock [
	"Evaluate the block with each match, as soon as it is found."

	| root |
	root := JSONPathNode root: aValue.
	query nodesFor: root in: (JSONPathEvaluation on: root) do: aBlock
]

{ #category : 'evaluating' }
JSONPath >> pathsIn: aValue [
	"Answer the normalized path of each match."

	^ self nodesIn: aValue collect: [ :node | node path ]
]

{ #category : 'printing' }
JSONPath >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: expression;
		nextPut: $)
]

{ #category : 'editing' }
JSONPath >> removeIn: aValue [
	"Answer the document without my matches. See JSONPathEdit>>#remove:."

	^ JSONPathEdit new
		  remove: self;
		  applyTo: aValue
]

{ #category : 'editing' }
JSONPath >> replaceIn: aValue using: aBlock [
	"Answer the document with each of my matches replaced by what the block answers for its node. See JSONPathEdit>>#replace:using:."

	^ JSONPathEdit new
		  replace: self using: aBlock;
		  applyTo: aValue
]

{ #category : 'editing' }
JSONPath >> replaceIn: aValue with: aNewValue [
	"Answer the document with each of my matches replaced by the new value. See JSONPathEdit>>#replace:with:."

	^ JSONPathEdit new
		  replace: self with: aNewValue;
		  applyTo: aValue
]

{ #category : 'evaluating' }
JSONPath >> valuesIn: aValue [

	^ self nodesIn: aValue collect: [ :node | node value ]
]
