"
I check the functions of filters. Most of my tests say which values an expression selects in some JSON:

	self assert: '$[?length(@) == 1]' selects: #( 'a' ) in: '[""a"", ""ab""]'
"
Class {
	#name : 'JSONPathFunctionTest',
	#superclass : 'TestCase',
	#category : 'JSONPath-Tests-Functions',
	#package : 'JSONPath-Tests',
	#tag : 'Functions'
}

{ #category : 'asserting' }
JSONPathFunctionTest >> assert: anExpression selects: someValues in: someJSON [

	self assert: (anExpression asJSONPath valuesIn: (STONJSON fromString: someJSON)) equals: someValues
]

{ #category : 'tests' }
JSONPathFunctionTest >> testArgumentCanBeAFunction [

	self assert: '$[?length(value(@..name)) == 3]..name' selects: #( 'abc' ) in: '[{"name": "abc"}, {"a": {"name": "ab"}}]'
]

{ #category : 'tests' }
JSONPathFunctionTest >> testCount [

	self assert: '$[?count(@.*) == 2]' selects: #( #( 1 1 ) ) in: '[[1], [1, 1], [], "ab", 2]'.
	self assert: '$[?count(@.a) == 0]' selects: #( 1 ) in: '[{"a": null}, 1]'.
	self assert: '$[?count(@[0, 0]) == 2]' selects: #( #( 1 ) ) in: '[[1], []]'
]

{ #category : 'tests' }
JSONPathFunctionTest >> testLength [

	self
		assert: '$[?length(@) == 2]'
		selects: {
				'𝄞a'.
				#( 1 null ).
				(Dictionary with: 'a' -> 1 with: 'b' -> 2) }
		in: '["𝄞a", [1, "null"], {"a": 1, "b": 2}, 2, null, true, "a", [], 22]'
]

{ #category : 'tests' }
JSONPathFunctionTest >> testManyPatterns [
	"More than an evaluation keeps."

	| json |
	json := (1 to: 250) collect: [ :each |
			        {
				        each printString.
				        (each \\ 125) printString } ].
	self assert: ('$[?match(@[0], @[1])]' asJSONPath nodesIn: json) size equals: 124
]

{ #category : 'tests' }
JSONPathFunctionTest >> testMissingLengthIsNothing [
	"Nothing equals a missing value, and is not null."

	self assert: '$[?length(@) == @.missing]' selects: #( 1 nil true ) in: '[1, null, true, "", [], {}]'.
	self assert: '$[?length(@.a) == null]' selects: #(  ) in: '[{"a": 1}, {"a": null}, {}]'
]

{ #category : 'tests' }
JSONPathFunctionTest >> testPatternFromTheJSON [

	| json |
	json := STONJSON fromString:
		        '[{"p": "a+", "s": "aa"}, {"p": "b", "s": "aa"}, {"p": "\\d", "s": "1"}, {"p": 1, "s": "1"}, {"s": ""}]'.
	self assert: ('$[?match(@.s, @.p)]' asJSONPath pathsIn: json) equals: #( '$[0]' )
]

{ #category : 'tests' }
JSONPathFunctionTest >> testRegexpFunctionsNeedTwoStrings [

	#( 'match' 'search' ) do: [ :function |
			self assert: ('$[?{1}(@, "1")]' format: { function }) selects: #( '1' ) in: '["1", 1, null, ["1"], {"1": "1"}]'.
			self assert: ('$[?{1}("1", @)]' format: { function }) selects: #( '1' ) in: '["1", 1, null, ["1"]]'.
			self assert: ('$[?{1}(@.a, @.a)]' format: { function }) selects: #(  ) in: '[{}]' ]
]

{ #category : 'tests' }
JSONPathFunctionTest >> testValue [

	self assert: '$[?value(@.*) == 1]' selects: #( #( 1 ) ) in: '[[1], [1, 1], [], 1]'.
	self assert: '$[?value(@.*) == null]' selects: #( #( nil ) ) in: '[[null], [null, null], []]'.
	self assert: '$[?value(@.*) == @.missing]' selects: #( #( 1 1 ) #(  ) ) in: '[[1], [1, 1], []]'
]
