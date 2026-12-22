"
I check which expressions are invalid, and the position of what is wrong in each of them:

	self assert: '$[0' isInvalidAt: 4
"
Class {
	#name : 'JSONPathParserTest',
	#superclass : 'TestCase',
	#category : 'JSONPath-Tests-Parsing',
	#package : 'JSONPath-Tests',
	#tag : 'Parsing'
}

{ #category : 'asserting' }
JSONPathParserTest >> assert: anExpression isInvalidAt: aPosition [
	"What is found is nil when the expression is accepted."

	| found |
	found := [
		         JSONPath parse: anExpression.
		         nil ]
		         on: JSONPathInvalidExpression
		         do: [ :error | error return: error expression -> error position ].
	self assert: found equals: anExpression -> aPosition
]

{ #category : 'tests' }
JSONPathParserTest >> testCharacterPastUnicodeIsInvalid [
	"Pharo makes characters past U+10FFFF, the last one of Unicode."

	| last past |
	last := String with: (Character value: 16r10FFFF).
	past := String with: (Character value: 16r110000).
	{
		('$.{1}' -> 3).
		('$.a{1}' -> 4).
		('$["{1}"]' -> 4).
		('$[''{1}'']' -> 4) } do: [ :expected |
			JSONPath parse: (expected key format: { last }).
			self assert: (expected key format: { past }) isInvalidAt: expected value ]
]

{ #category : 'tests' }
JSONPathParserTest >> testErrorDescription [

	self
		should: [ JSONPath parse: '$[0' ]
		raise: JSONPathInvalidExpression
		whoseDescriptionIncludes: 'Expected , or ], at position 4 of ''$[0'''
		description: 'The description tells what is wrong and where.'
]

{ #category : 'tests - filters' }
JSONPathParserTest >> testInvalidFilterPositions [

	{
		('$[?]' -> 4).
		('$[? ]' -> 5).
		('$[?@.a' -> 7).
		('$[?@.a ]x' -> 9).
		('$[?@.a = 1]' -> 8).
		('$[?@.a == ]' -> 11).
		('$[?@.a == 1 == 1]' -> 13).
		('$[?@.a & @.b]' -> 8).
		('$[?@.a && ]' -> 11).
		('$[?@.a || || @.b]' -> 11).
		('$[?@.a and @.b]' -> 8).
		('$[?(@.a]' -> 8).
		('$[?@.a)]' -> 7).
		('$[?()]' -> 5).
		('$[?!!@.a]' -> 5).
		('$[?!@.a == 1]' -> 9).
		('$[?(@.a) == 1]' -> 10).
		('$[?@.a == (1)]' -> 11).
		('$[?a]' -> 4).
		('$[?True == 1]' -> 4).
		('$[?@.a == nulls]' -> 11).
		('$[?@.a == [1]]' -> 11).
		('$[?@.a == {}]' -> 11).
		('$[?@.a[]]' -> 8) } do: [ :expected | self assert: expected key isInvalidAt: expected value ]
]

{ #category : 'tests - filters' }
JSONPathParserTest >> testInvalidFunctionPositions [

	{
		('$[?size(@) == 1]' -> 4).
		('$[?length (@) == 1]' -> 4).
		('$[?length(@ == 1]' -> 13).
		('$[?length() == 1]' -> 11).
		('$[?length(@, 1) == 1]' -> 14).
		('$[?length(@.*) == 1]' -> 11).
		('$[?length(@) && @.a]' -> 4).
		('$[?!length(@)]' -> 5).
		('$[?count(1) == 1]' -> 10).
		('$[?count(@.a || @.b) == 1]' -> 14).
		('$[?count(!@.a) == 1]' -> 10).
		('$[?value(value(@.a)) == 1]' -> 10).
		('$[?match(@.a) ]' -> 13).
		('$[?match(@.a, "a") == true]' -> 4).
		('$[?1 == match(@.a, "a")]' -> 9).
		('$[?match(@..a, "a")]' -> 10) } do: [ :expected | self assert: expected key isInvalidAt: expected value ]
]

{ #category : 'tests - filters' }
JSONPathParserTest >> testInvalidNumberPositions [

	{
		('$[?@ == 01]' -> 9).
		('$[?@ == -]' -> 10).
		('$[?@ == +1]' -> 9).
		('$[?@ == .5]' -> 9).
		('$[?@ == 1.]' -> 11).
		('$[?@ == 1e]' -> 11).
		('$[?@ == 1e+]' -> 12).
		('$[?@ == 0x1]' -> 10) } do: [ :expected | self assert: expected key isInvalidAt: expected value ]
]

{ #category : 'tests' }
JSONPathParserTest >> testInvalidPositions [

	{
		('' -> 1).
		(' $' -> 1).
		('$ ' -> 2).
		('$.a  ' -> 4).
		('$a' -> 2).
		('$.' -> 3).
		('$..' -> 4).
		('$. a' -> 3).
		('$.. [0]' -> 4).
		('$.a.length()' -> 11).
		('$[' -> 3).
		('$[]' -> 3).
		('$[0' -> 4).
		('$[0,]' -> 5).
		('$[0 1]' -> 5).
		('$[1.0]' -> 4).
		('$[length(@)]' -> 3).
		('$[-]' -> 4).
		('$[ -0]' -> 4).
		('$[1:02]' -> 5).
		('$[9007199254740992]' -> 3).
		('$[1:2:3:4]' -> 8).
		('$[''a]' -> 3).
		('$["a\q"]' -> 5).
		('$["\' -> 5).
		('$["\u12x4"]' -> 8).
		('$["a\uD800"]' -> 5).
		('$["\uD800\u0041"]' -> 4) } do: [ :expected | self assert: expected key isInvalidAt: expected value ]
]

{ #category : 'tests - filters' }
JSONPathParserTest >> testNumbersOutOfRange [
	"Their exact value would take a gigabyte."

	| bigger smaller |
	bigger := '$[?@ == 1e999999999]' asJSONPath.
	smaller := '$[?@ == 1e-999999999]' asJSONPath.
	self
		assert: (bigger valuesIn: {
					 1.
					 Float fmax.
					 Float infinity })
		equals: { Float infinity }.
	self assert: (smaller valuesIn: #( 0 1 )) equals: #( 0 ).
	self assert: ('$[?@ == 0e999999999]' asJSONPath valuesIn: #( 0 1 )) equals: #( 0 ).
	self assert: ('$[?@ == -1.5E+2]' asJSONPath valuesIn: #( 150 -150 )) equals: #( -150 )
]

{ #category : 'tests' }
JSONPathParserTest >> testOnlyASCIIDigitsMakeAnInteger [
	"An Arabic-Indic digit is a digit for Unicode. For JSONPath it is any other character, which a name may start with."

	| digit |
	digit := String with: (Character value: 16r661).
	self assert: ('$[{1}]' format: { digit }) isInvalidAt: 3.
	self assert: ('$[1{1}]' format: { digit }) isInvalidAt: 4.
	self assert: (('$.{1}' format: { digit }) asJSONPath valuesIn: (Dictionary with: digit -> 1)) equals: #( 1 )
]

{ #category : 'tests - filters' }
JSONPathParserTest >> testOnlySingularQueriesHaveAValue [

	#( '@' '@.a' '@["a"]' '@[-1]' '@.a [0] .b' '$' '$.a' ) do: [ :query |
			JSONPath parse: ('$[?{1} == 1]' format: { query }).
			JSONPath parse: ('$[?1 == {1}]' format: { query }) ].
	#( '@.*' '@..a' '@[0, 0]' '@[0:1]' '@[?@]' '@[ 0]' '@["a" ]' '$.*' '@.*.a' ) do: [ :query |
			self assert: ('$[?{1} == 1]' format: { query }) isInvalidAt: 4.
			self assert: ('$[?1 == {1}]' format: { query }) isInvalidAt: 9.
			JSONPath parse: ('$[?{1}]' format: { query }) ]
]

{ #category : 'tests' }
JSONPathParserTest >> testUnpairedSurrogateCharacterIsInvalid [

	| surrogate |
	surrogate := String with: (Character value: 16rD800).
	self assert: ('$.{1}' format: { surrogate }) isInvalidAt: 3.
	self assert: ('$["{1}"]' format: { surrogate }) isInvalidAt: 4
]
