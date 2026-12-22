Class {
	#name : 'JSONPathParserTest',
	#superclass : 'TestCase',
	#category : 'JSONPath-Tests',
	#package : 'JSONPath-Tests'
}

{ #category : 'asserting' }
JSONPathParserTest >> assert: anExpression signals: anErrorClass at: aPosition [

	| error |
	error := [
	         JSONPath parse: anExpression.
	         nil ]
		         on: JSONPathError
		         do: [ :signaled | signaled return: signaled ].
	self assert: error class equals: anErrorClass.
	self assert: error expression equals: anExpression.
	self assert: error position equals: aPosition
]

{ #category : 'tests' }
JSONPathParserTest >> testCharacterPastUnicodeIsInvalid [
	"Pharo makes characters past U+10FFFF, the last one of Unicode."

	| last past |
	last := String with: (Character value: 16r10FFFF).
	past := String with: (Character value: 16r110000).
	{ '$.'. '$.a' } do: [ :start |
			JSONPath parse: start , last.
			self assert: start , past signals: JSONPathInvalidExpression at: start size + 1 ].
	#( '"' '''' ) do: [ :quote |
			JSONPath parse: '$[' , quote , last , quote , ']'.
			self assert: '$[' , quote , past , quote , ']' signals: JSONPathInvalidExpression at: 4 ]
]

{ #category : 'tests' }
JSONPathParserTest >> testErrorDescription [

	self
		should: [ JSONPath parse: '$[0' ]
		raise: JSONPathInvalidExpression
		whoseDescriptionIncludes: 'Expected , or ], at position 4 of ''$[0'''
		description: 'The description tells what is wrong and where.'
]

{ #category : 'tests' }
JSONPathParserTest >> testFilterIsNotSupported [

	{
		('$[?@.a]' -> 3).
		('$.a[0, ?@.b == 1]' -> 8).
		('$..[?count(@.*) > 1]' -> 5) } do: [ :expected |
		self assert: expected key signals: JSONPathUnsupportedExpression at: expected value ]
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
		('$["\uD800\u0041"]' -> 4) } do: [ :expected |
		self assert: expected key signals: JSONPathInvalidExpression at: expected value ]
]

{ #category : 'tests' }
JSONPathParserTest >> testOnlyASCIIDigitsMakeAnInteger [
	"An Arabic-Indic digit is a digit for Unicode. For JSONPath it is any other character, which a name may start with."

	| digit |
	digit := String with: (Character value: 16r661).
	self assert: '$[' , digit , ']' signals: JSONPathInvalidExpression at: 3.
	self assert: '$[1' , digit , ']' signals: JSONPathInvalidExpression at: 4.
	self
		assert: ((JSONPath parse: '$.' , digit) nodesIn: (Dictionary new
					  at: digit put: 1;
					  yourself)) size
		equals: 1
]

{ #category : 'tests' }
JSONPathParserTest >> testUnpairedSurrogateCharacterIsInvalid [

	| surrogate |
	surrogate := String with: (Character value: 16rD800).
	self assert: '$.' , surrogate signals: JSONPathInvalidExpression at: 3.
	self assert: '$["' , surrogate , '"]' signals: JSONPathInvalidExpression at: 4
]
