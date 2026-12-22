"
I am a JSONPath expression, as RFC 9535 defines it, ready to be evaluated on any number of values.

	| json |
	json := STONJSON fromString: '{""books"": [{""title"": ""Emma""}, {""title"": null}]}'.
	(JSONPath parse: '$.books[*].title') nodesIn: json

I answer the matches as an Array of JSONPathNode, each with its value and its normalized path. An expression that matches nothing answers an empty Array.

The value is what a JSON parser gives: dictionaries for objects, sequenceable collections for arrays, and strings, numbers, booleans and nil.

Parsing signals JSONPathInvalidExpression for an expression that RFC 9535 does not allow, and JSONPathUnsupportedExpression for one that uses a filter, which I do not evaluate yet.
"
Class {
	#name : 'JSONPath',
	#superclass : 'Object',
	#instVars : [
		'expression',
		'segments'
	],
	#category : 'JSONPath',
	#package : 'JSONPath'
}

{ #category : 'instance creation' }
JSONPath class >> expression: aString segments: aCollection [

	^ self new initializeExpression: aString segments: aCollection
]

{ #category : 'instance creation' }
JSONPath class >> parse: aString [

	^ self expression: aString segments: (JSONPathParser on: aString) parse
]

{ #category : 'accessing' }
JSONPath >> expression [

	^ expression
]

{ #category : 'initialization' }
JSONPath >> initializeExpression: aString segments: aCollection [

	expression := aString.
	segments := aCollection
]

{ #category : 'evaluating' }
JSONPath >> nodesIn: aValue [
	"Answer the matches in the order of the expression, duplicates included."

	^ segments inject: { (JSONPathNode root: aValue) } into: [ :nodes :segment | segment selectFrom: nodes ]
]

{ #category : 'printing' }
JSONPath >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: expression;
		nextPut: $)
]
