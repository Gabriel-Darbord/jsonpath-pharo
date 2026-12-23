"
I check that a value nested more deeply than anything a program should meet is not a problem: neither to walk, nor to compare, nor to write the path of.
"
Class {
	#name : 'JSONPathDepthTest',
	#superclass : 'TestCase',
	#category : 'JSONPath-Tests-Core',
	#package : 'JSONPath-Tests',
	#tag : 'Core'
}

{ #category : 'running' }
JSONPathDepthTest >> bottomOf: anObject [

	| value |
	value := anObject.
	[ value isDictionary ] whileTrue: [ value := value at: 'a' ].
	^ value
]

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

	self
		assert: ('$[?@ == $[0]]' asJSONPath nodesIn: {
					 self nestedArray.
					 self nestedArray.
					 { self nestedArray } }) size
		equals: 2.
	self
		assert: ('$[?@ == $[0]]' asJSONPath nodesIn: {
					 self nestedObject.
					 self nestedObject.
					 (Dictionary with: 'a' -> self nestedObject) }) size
		equals: 2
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
JSONPathDepthTest >> testEdit [
	"One change at the bottom. The original document is the same after it."

	| object plan |
	object := self nestedObject.
	plan := JSONPathEdit new
		        replace: '$..[?@ == "the end"]' with: 'changed';
		        planFor: object.
	self assert: (self bottomOf: plan result) equals: 'changed'.
	self assert: (self bottomOf: object) equals: 'the end'.
	self assert: (plan jsonPatch first at: 'path') size equals: self depth * '/a' size
]

{ #category : 'tests' }
JSONPathDepthTest >> testEditArray [
	"The deepest array holds another one, which is empty."

	| array result depth |
	array := self nestedArray.
	result := '$..[?count(@[*]) == 0]' asJSONPath removeIn: array.
	depth := 0.
	[ result isEmpty ] whileFalse: [
			result := result first.
			depth := depth + 1 ].
	self assert: depth equals: self depth - 1
]

{ #category : 'tests' }
JSONPathDepthTest >> testEditInConflict [
	"Every level is inside the one before."

	self should: [ '$..*' asJSONPath removeIn: self nestedArray ] raise: JSONPathEditConflict withExceptionDo: [ :error |
			self assert: error nodes size equals: self depth.
			self assert: (error messageText includesSubstring: '$[0], $[0][0], ') ]
]

{ #category : 'tests' }
JSONPathDepthTest >> testExpression [

	| depth path |
	depth := 10000.
	path := ('$[?{1}@{2}]' format: {
			         (String new: depth withAll: $().
			         (String new: depth withAll: $)) }) asJSONPath.
	self assert: (path valuesIn: #( 1 )) equals: #( 1 ).
	path := (String streamContents: [ :stream |
			         stream nextPut: $$.
			         depth timesRepeat: [ stream nextPutAll: '.a' ] ]) asJSONPath.
	self assert: (path hasMatchIn: self nestedObject)
]
