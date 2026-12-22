Class {
	#name : 'JSONPathTest',
	#superclass : 'TestCase',
	#category : 'JSONPath-Tests',
	#package : 'JSONPath-Tests'
}

{ #category : 'asserting' }
JSONPathTest >> assert: anExpression in: aValue selects: values at: paths [

	| nodes |
	nodes := (JSONPath parse: anExpression) nodesIn: aValue.
	self assert: (nodes collect: [ :node | node value ]) equals: values.
	self assert: (nodes collect: [ :node | node path ]) equals: paths
]

{ #category : 'running' }
JSONPathTest >> books [

	^ STONJSON fromString: '{"books": [{"title": null, "price": 8}, {"title": "Emma"}, {"price": 12}]}'
]

{ #category : 'tests - values' }
JSONPathTest >> testAnyDictionaryIsAnObject [

	{ Dictionary. OrderedDictionary. SmallDictionary } do: [ :class |
			| object |
			object := class new.
			object at: 'a' put: 1.
			self assert: '$.a' in: object selects: #( 1 ) at: #( '$[''a'']' ).
			self assert: '$.*' in: object selects: #( 1 ) at: #( '$[''a'']' ).
			self assert: '$[0]' in: object selects: #(  ) at: #(  ) ]
]

{ #category : 'tests - values' }
JSONPathTest >> testAnySequenceableCollectionIsAnArray [

	{ #( 1 2 ). (OrderedCollection with: 1 with: 2) } do: [ :array |
			self assert: '$[1]' in: array selects: #( 2 ) at: #( '$[1]' ).
			self assert: '$.*' in: array selects: #( 1 2 ) at: #( '$[0]' '$[1]' ).
			self assert: '$[::-1]' in: array selects: #( 2 1 ) at: #( '$[1]' '$[0]' ) ]
]

{ #category : 'tests - use' }
JSONPathTest >> testAsJSONPath [

	self assert: ('$.books[1].title' asJSONPath valuesIn: self books) equals: #( 'Emma' ).
	self should: [ 'books' asJSONPath ] raise: JSONPathInvalidExpression
]

{ #category : 'tests - selectors' }
JSONPathTest >> testDescendantsVisitParentsFirst [

	self
		assert: '$..[0]'
		in: #( #( 1 #( 2 ) ) 3 )
		selects: #( #( 1 #( 2 ) ) 1 2 )
		at: #( '$[0]' '$[0][0]' '$[0][1][0]' )
]

{ #category : 'tests - values' }
JSONPathTest >> testEqualValuesAreSeparateMatches [

	self assert: '$[*]' in: #( 7 7 ) selects: #( 7 7 ) at: #( '$[0]' '$[1]' ).
	self assert: '$[0, 0]' in: #( 7 7 ) selects: #( 7 7 ) at: #( '$[0]' '$[0]' )
]

{ #category : 'tests - use' }
JSONPathTest >> testExpressionIsReusable [

	| path |
	path := JSONPath parse: '$[?@ == $[0]]'.
	self assert: path expression equals: '$[?@ == $[0]]'.
	#( 1 2 ) do: [ :each | self assert: (path valuesIn: { each. 3 }) equals: { each } ]
]

{ #category : 'tests - use' }
JSONPathTest >> testFirstMatch [

	| titles |
	titles := '$.books[*].title' asJSONPath.
	self assert: (titles firstValueIn: self books ifNone: [ #none ]) equals: nil.
	self assert: (titles firstNodeIn: self books ifNone: [ #none ]) path equals: '$[''books''][0][''title'']'.
	self assert: (titles firstValueIn: 1 ifNone: [ #none ]) equals: #none.
	self assert: (titles firstNodeIn: 1 ifNone: [ #none ]) equals: #none
]

{ #category : 'tests - use' }
JSONPathTest >> testHasMatch [

	self assert: ('$.books[0].title' asJSONPath hasMatchIn: self books).
	self deny: ('$.books[2].title' asJSONPath hasMatchIn: self books)
]

{ #category : 'tests - selectors' }
JSONPathTest >> testIndexOutOfBounds [

	#( '$[2]' '$[-3]' ) do: [ :expression | self assert: expression in: #( 1 2 ) selects: #(  ) at: #(  ) ]
]

{ #category : 'tests - use' }
JSONPathTest >> testMatchesAreGivenAsTheyAreFound [
	"The first match is enough to answer, however long the rest would take. The last value is a fraction without a numerator, which cannot be compared."

	| array path |
	array := {
		         (Dictionary with: 'a' -> 1).
		         (Dictionary with: 'a' -> Fraction new) }.
	path := '$..[?@ >= 1]' asJSONPath.
	self should: [ path valuesIn: array ] raise: Error.
	self assert: (path firstValueIn: array ifNone: [ nil ]) equals: 1.
	self assert: (path hasMatchIn: array)
]

{ #category : 'tests - values' }
JSONPathTest >> testMissingMemberIsNotNull [

	| object |
	object := Dictionary new
		          at: 'null' put: nil;
		          yourself.
	self assert: '$.null' in: object selects: #( nil ) at: #( '$[''null'']' ).
	self assert: '$.missing' in: object selects: #(  ) at: #(  ).
	self assert: '$.null.a' in: object selects: #(  ) at: #(  )
]

{ #category : 'tests - selectors' }
JSONPathTest >> testNamesAreComparedByCharacter [
	"One character, or a letter and a combining accent: the same text, two names."

	| object composed decomposed |
	composed := String with: (Character value: 16rE9).
	decomposed := String with: $e with: (Character value: 16r301).
	object := Dictionary new
		          at: composed put: 1;
		          at: decomposed put: 2;
		          yourself.
	self assert: '$.' , composed in: object selects: #( 1 ) at: { ('$[''' , composed , ''']') }.
	self assert: '$["e\u0301"]' in: object selects: #( 2 ) at: { ('$[''' , decomposed , ''']') }
]

{ #category : 'tests - use' }
JSONPathTest >> testNodesValuesAndPaths [

	| path nodes |
	path := '$.books[*].price' asJSONPath.
	nodes := OrderedCollection new.
	path nodesIn: self books do: [ :node | nodes add: node ].
	self assert: (path valuesIn: self books) equals: #( 8 12 ).
	self assert: (path pathsIn: self books) equals: #( '$[''books''][0][''price'']' '$[''books''][2][''price'']' ).
	self assert: ((path nodesIn: self books) collect: [ :node | node path -> node value ]) equals: (nodes asArray collect: [ :node |
			 node path -> node value ]).
	self assert: ('$.none' asJSONPath nodesIn: self books) equals: #(  )
]

{ #category : 'tests - paths' }
JSONPathTest >> testNormalizedPathEscapes [

	| name path |
	name := String withAll: (#( 8 9 10 12 13 39 92 11 31 34 47 127 ) collect: [ :code | Character value: code ]).
	path := '$[''\b\t\n\f\r\''\\\u000b\u001f"/' , (String with: (Character value: 127)) , ''']'.
	self
		assert: '$.*'
		in: (Dictionary new
				 at: name put: 1;
				 yourself)
		selects: #( 1 )
		at: { path }
]

{ #category : 'tests - paths' }
JSONPathTest >> testNormalizedPathSelectsItsNode [

	| json |
	json := STONJSON fromString: '{"a\n''\"\\\u0001": [1, {"é𝄞": [null, []]}], "": {" ": 2}}'.
	((JSONPath parse: '$..*') nodesIn: json) do: [ :node |
			| found |
			found := (JSONPath parse: node path) nodesIn: json.
			self assert: found size equals: 1.
			self assert: found first value identicalTo: node value.
			self assert: found first path equals: node path ]
]

{ #category : 'tests' }
JSONPathTest >> testRoot [

	{ nil. 1. 'a'. #(  ). Dictionary new } do: [ :value |
		self assert: '$' in: value selects: { value } at: #( '$' ) ]
]

{ #category : 'tests - selectors' }
JSONPathTest >> testSlices [

	{
		('$[1:3]' -> #( 1 2 )).
		('$[-2:]' -> #( 3 4 )).
		('$[:-3]' -> #( 0 1 )).
		('$[-9:9:2]' -> #( 0 2 4 )).
		('$[9:-9:-2]' -> #( 4 2 0 )).
		('$[::-2]' -> #( 4 2 0 )).
		('$[3:0:-1]' -> #( 3 2 1 )).
		('$[3:1]' -> #(  )).
		('$[1:3:-1]' -> #(  )).
		('$[::0]' -> #(  )) } do: [ :expected |
			self
				assert: expected key
				in: #( 0 1 2 3 4 )
				selects: expected value
				at: (expected value collect: [ :index | '$[' , index printString , ']' ]) ]
]

{ #category : 'tests - values' }
JSONPathTest >> testStringsHaveNoChildren [

	#( '$[0]' '$[*]' '$[:]' '$[::-1]' '$.size' '$..*' ) do: [ :expression |
			self assert: expression in: 'abc' selects: #(  ) at: #(  ).
			self assert: expression in: #abc selects: #(  ) at: #(  ) ]
]

{ #category : 'tests - selectors' }
JSONPathTest >> testUnionKeepsTheOrderOfTheExpression [

	self
		assert: '$[2, 0:2, -1]'
		in: #( 10 20 30 )
		selects: #( 30 10 20 30 )
		at: #( '$[2]' '$[0]' '$[1]' '$[2]' )
]
