"
I check that a value nested more deeply than anything a program should meet is not a problem: neither to walk, nor to compare, nor to write the path of.
"
Class {
	#name : 'JSONPathDepthTest',
	#superclass : 'TestCase',
	#category : 'JSONPath-Tests',
	#package : 'JSONPath-Tests'
}

{ #category : 'running' }
JSONPathDepthTest >> depth [

	^ 100000
]

{ #category : 'running' }
JSONPathDepthTest >> nestedArray [

	| array |
	array := #(  ).
	self depth timesRepeat: [ array := { array } ].
	^ array
]

{ #category : 'running' }
JSONPathDepthTest >> nestedObject [

	| object |
	object := 'the end'.
	self depth timesRepeat: [ object := Dictionary with: 'a' -> object ].
	^ object
]

{ #category : 'tests' }
JSONPathDepthTest >> testComparison [

	self assert: ('$[?@ == $[0]]' asJSONPath nodesIn: {
				 self nestedArray.
				 self nestedArray.
				 { self nestedArray } }) size equals: 2.
	self assert: ('$[?@ == $[0]]' asJSONPath nodesIn: {
				 self nestedObject.
				 self nestedObject.
				 (Dictionary with: 'a' -> self nestedObject) }) size equals: 2
]

{ #category : 'tests' }
JSONPathDepthTest >> testDescendants [

	| found |
	self assert: ('$..[0]' asJSONPath nodesIn: self nestedArray) size equals: self depth.
	found := '$..[?@ == "the end"]' asJSONPath nodesIn: self nestedObject.
	self assert: found size equals: 1.
	self assert: found first path size equals: self depth * '[''a'']' size + 1
]

{ #category : 'tests' }
JSONPathDepthTest >> testExpression [

	| path depth |
	depth := 10000.
	path := ('$[?' , (String new: depth withAll: $() , '@' , (String new: depth withAll: $)) , ']') asJSONPath.
	self assert: (path valuesIn: #( 1 )) equals: #( 1 ).
	path := ('$' , (String new: depth * 2 streamContents: [ :stream | depth timesRepeat: [ stream nextPutAll: '.a' ] ])) asJSONPath.
	self assert: (path hasMatchIn: self nestedObject)
]
