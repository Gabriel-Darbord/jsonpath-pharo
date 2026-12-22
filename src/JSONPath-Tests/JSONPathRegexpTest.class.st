"
I check the regular expressions. Most of my tests give strings that a pattern matches, or finds something in, and strings for which it does not:

	self assert: 'a{2}' matches: #( 'aa' ) butNot: #( 'a' 'aaa' )
"
Class {
	#name : 'JSONPathRegexpTest',
	#superclass : 'TestCase',
	#category : 'JSONPath-Tests-Regexps',
	#package : 'JSONPath-Tests',
	#tag : 'Regexps'
}

{ #category : 'asserting' }
JSONPathRegexpTest >> assert: aPattern finds: strings butNot: otherStrings [

	| regexp |
	regexp := JSONPathRegexp parse: aPattern.
	self assert: aPattern -> (strings , otherStrings select: [ :string | regexp isFoundIn: string ]) equals: aPattern -> strings
]

{ #category : 'asserting' }
JSONPathRegexpTest >> assert: aPattern isInvalidAt: aPosition [
	"What is found is nil when the pattern is accepted."

	| found |
	found := [
		         JSONPathRegexp parse: aPattern.
		         nil ]
		         on: JSONPathInvalidExpression
		         do: [ :error | error return: error expression -> error position ].
	self assert: found equals: aPattern -> aPosition
]

{ #category : 'asserting' }
JSONPathRegexpTest >> assert: aPattern matches: strings butNot: otherStrings [

	| regexp |
	regexp := JSONPathRegexp parse: aPattern.
	self assert: aPattern -> (strings , otherStrings select: [ :string | regexp matches: string ]) equals: aPattern -> strings
]

{ #category : 'asserting' }
JSONPathRegexpTest >> assertMostlyDifferent: hashes of: aString [
	"There are 1000 hashes. A few can be the same by accident."

	self assert: hashes size > 990 description: [
			'{1} different hashes of 1000 for {2}' format: {
					hashes size.
					aString } ]
]

{ #category : 'tests' }
JSONPathRegexpTest >> testBounds [

	self assert: 'a{2}' matches: #( 'aa' ) butNot: #( '' 'a' 'aaa' ).
	self assert: 'a{2,}' matches: #( 'aa' 'aaaa' ) butNot: #( 'a' ).
	self assert: 'a{1,3}' matches: #( 'a' 'aa' 'aaa' ) butNot: #( '' 'aaaa' ).
	self assert: 'a{0}' matches: #( '' ) butNot: #( 'a' ).
	self assert: '(ab|c){2}d' matches: #( 'abcd' 'ccd' ) butNot: #( 'abd' 'abababd' ).
	self assert: '(a{2}){2}' matches: #( 'aaaa' ) butNot: #( 'aa' 'aaa' 'aaaaaa' ).
	self assert: '(a{2}){0,2}' matches: #( '' 'aa' 'aaaa' ) butNot: #( 'a' 'aaa' )
]

{ #category : 'tests' }
JSONPathRegexpTest >> testBoundsCostNothingUntilReached [

	self assert: '(a{1000000000}){1000000000}' matches: #(  ) butNot: #( '' 'aaa' 'b' ).
	self assert: '((a?){1000000000}){1000000000}b' matches: #( 'b' 'aaab' ) butNot: #( 'aaa' )
]

{ #category : 'tests' }
JSONPathRegexpTest >> testCategories [

	self assert: '\p{Lu}' matches: #( 'A' 'É' ) butNot: #( 'a' '1' 'AA' ).
	self assert: '\P{Lu}' matches: #( 'a' '1' ) butNot: #( 'A' 'É' '' ).
	self assert: '\p{L}+' matches: #( 'aÉ漢' ) butNot: #( 'a1' ).
	self assert: '[\p{Nd}\P{N}]' matches: #( '1' 'a' '٣' ) butNot: #( '½' ).
	self assert: '[^\p{L}]' matches: #( '1' ) butNot: #( 'a' '漢' )
]

{ #category : 'tests' }
JSONPathRegexpTest >> testCategoryNames [

	#( '\p{L}' '\p{Ll}' '\p{Lm}' '\p{Lo}' '\p{Lt}' '\p{Lu}' '\p{M}' '\p{Mc}' '\p{Me}' '\p{Mn}' '\p{N}' '\p{Nd}' '\p{Nl}' '\p{No}'
	   '\p{P}' '\p{Pc}' '\p{Pd}' '\p{Pe}' '\p{Pf}' '\p{Pi}' '\p{Po}' '\p{Ps}' '\p{Z}' '\p{Zl}' '\p{Zp}' '\p{Zs}' '\p{S}' '\p{Sc}'
	   '\p{Sk}' '\p{Sm}' '\p{So}' '\p{C}' '\p{Cc}' '\p{Cf}' '\p{Cn}' '\p{Co}' ) do: [ :pattern |
		self assert: pattern matches: #(  ) butNot: #( '' ) ].
	#( '\p{Cs}' '\p{X}' '\p{Lx}' '\p{l}' '\p{}' '\p{Lu }' '\p{^Lu}' '\p{IsBasicLatin}' '\p{Letter}' ) do: [ :pattern |
		self assert: pattern isInvalidAt: 4 ]
]

{ #category : 'tests' }
JSONPathRegexpTest >> testClasses [

	self assert: '[a-c]' matches: #( 'a' 'b' 'c' ) butNot: #( 'd' '-' '' 'ab' ).
	self assert: '[^a-c]' matches: #( 'd' '-' ) butNot: #( 'a' 'b' 'c' '' ).
	self assert: '[-a]' matches: #( '-' 'a' ) butNot: #( 'b' ).
	self assert: '[a-]' matches: #( '-' 'a' ) butNot: #( 'b' ).
	self assert: '[--]' matches: #( '-' ) butNot: #( 'b' ).
	self assert: '[^-]' matches: #( 'a' ) butNot: #( '-' ).
	self assert: '[a^]' matches: #( 'a' '^' ) butNot: #( 'b' ).
	self assert: '[.*+?(){}|$]' matches: #( '.' '*' '+' '?' '(' ')' '{' '}' '|' '$' ) butNot: #( 'a' ).
	self
		assert: '[\[\]\\\-\^\n]'
		matches: {
				'['.
				']'.
				'\'.
				'-'.
				'^'.
				String lf }
		butNot: #( 'n' )
]

{ #category : 'tests' }
JSONPathRegexpTest >> testDotIsAnyCharacterButTheEndsOfALine [

	self assert: 'a.b' matches: #( 'a.b' 'a𝄞b' 'a b' ) butNot: {
			'ab'.
			('a{1}b' format: { String lf }).
			('a{1}b' format: { String cr }) }.
	self
		assert: '.'
		matches: {
				(String with: (Character value: 16r2028)).
				(String with: (Character value: 0)) }
		butNot: #(  )
]

{ #category : 'tests' }
JSONPathRegexpTest >> testEscapes [

	self assert: '\(\)\*\+\-\.\?\[\\\]\^\{\|\}' matches: #( '()*+-.?[\]^{|}' ) butNot: #(  ).
	self assert: '\n\r\t' matches: { (String with: Character lf with: Character cr with: Character tab) } butNot: #( 'nrt' )
]

{ #category : 'tests' }
JSONPathRegexpTest >> testGroupsAndChoices [

	self assert: 'ab|cd' matches: #( 'ab' 'cd' ) butNot: #( 'abd' 'acd' 'abcd' ).
	self assert: 'a(b|c)d' matches: #( 'abd' 'acd' ) butNot: #( 'ad' 'abcd' ).
	self assert: 'a(|b)' matches: #( 'a' 'ab' ) butNot: #( 'b' ).
	self assert: '|a' matches: #( '' 'a' ) butNot: #( 'b' ).
	self assert: '()' matches: #( '' ) butNot: #( 'a' ).
	self assert: '' matches: #( '' ) butNot: #( 'a' )
]

{ #category : 'tests' }
JSONPathRegexpTest >> testHashesOfRepetitionsDiffer [
	"There is one repetition, one agenda and one state for each count left. With the same hash, looking them up takes a time quadratic in the count."

	| repetitions |
	#( 'a{1000}' '(a|b){1000}' '(ab?){1000}' ) do: [ :pattern |
			| state hashes |
			state := (JSONPathRegexp parse: pattern) matchStart.
			hashes := Set new.
			1000 timesRepeat: [
					hashes add: state hash.
					state := state after: $a ].
			self assert: state isFinal.
			self assertMostlyDifferent: hashes of: pattern ].
	repetitions := (1 to: 1000) collect: [ :count | JSONPathRegexpRepetition of: JSONPathRegexpCharacters all from: count to: count ].
	self assertMostlyDifferent: (repetitions collect: [ :each | each hash ] as: Set) of: 'repetitions'
]

{ #category : 'tests' }
JSONPathRegexpTest >> testInvalidPositions [

	{
		('a)' -> 2).
		('(a' -> 3).
		('*' -> 1).
		('a**' -> 3).
		('a+?' -> 3).
		('a|*' -> 3).
		('(?:a)' -> 2).
		('a{' -> 3).
		('a{,2}' -> 3).
		('a{2,1}' -> 3).
		('a{2' -> 4).
		('a}' -> 2).
		('a]' -> 2).
		('[' -> 2).
		('[]' -> 2).
		('[^]' -> 3).
		('[a' -> 3).
		('[a-' -> 4).
		('[b-a]' -> 2).
		('[a-b-c]' -> 5).
		('[--a]' -> 3).
		('[a[b]]' -> 3).
		('[a-\p{L}]' -> 4).
		('[\p{L}-a]' -> 7).
		('[a&&[b]]' -> 5).
		('[a-z-[b]]' -> 5).
		('\' -> 1).
		('\d' -> 1).
		('a\w' -> 2).
		('\b' -> 1).
		('\$' -> 1).
		('\/' -> 1).
		('\u0041' -> 1).
		('\1' -> 1).
		('[\d]' -> 2).
		('\p' -> 3).
		('\pL' -> 3).
		('\p{L' -> 4) } do: [ :expected | self assert: expected key isInvalidAt: expected value ].
	self assert: (String with: (Character value: 16rD800)) isInvalidAt: 1.
	self assert: (String with: $[ with: (Character value: 16r110000) with: $]) isInvalidAt: 2
]

{ #category : 'tests' }
JSONPathRegexpTest >> testManyStates [
	"More than a regexp keeps. It forgets them on the way, and the answer stays right."

	| regexp random string |
	regexp := JSONPathRegexp parse: '(a|b)*a(a|b){300}'.
	random := Random seed: 9535.
	string := String new: 3000 streamContents: [ :stream | 3000 timesRepeat: [ stream nextPut: ('ab' atRandom: random) ] ].
	string at: 2700 put: $a.
	self assert: (regexp matches: string).
	string at: 2700 put: $b.
	self deny: (regexp matches: string)
]

{ #category : 'tests' }
JSONPathRegexpTest >> testNoAnchorsNorShorthands [

	self assert: '^a$' matches: #( '^a$' ) butNot: #( 'a' ).
	self assert: 'a' matches: #( 'a' ) butNot: {
			'ba'.
			('a' , String lf) }
]

{ #category : 'tests' }
JSONPathRegexpTest >> testNoExponentialTime [
	"Engines that try one way after the other take a time that doubles with each character."

	| string longer |
	string := String new: 5000 withAll: $a.
	longer := string copyWith: $b.
	#( '(a*)*b' '(a|a)*b' '(a|aa)+b' '(.*)(.*)(.*)(.*)b' ) do: [ :pattern |
			self assert: pattern matches: { longer } butNot: { string }.
			self assert: pattern finds: { longer } butNot: { string } ]
]

{ #category : 'tests' }
JSONPathRegexpTest >> testRepetitions [

	self assert: 'ab*' matches: #( 'a' 'abbb' ) butNot: #( '' 'abab' ).
	self assert: 'ab+' matches: #( 'ab' 'abbb' ) butNot: #( 'a' ).
	self assert: 'ab?' matches: #( 'a' 'ab' ) butNot: #( 'abb' ).
	self assert: '(ab)*' matches: #( '' 'abab' ) butNot: #( 'aba' ).
	self assert: '(a*b*)*c' matches: #( 'c' 'abbac' ) butNot: #( 'ab' ).
	self assert: '(a?b?){2}' matches: #( '' 'a' 'abab' 'ba' 'bb' ) butNot: #( 'aaa' 'bba' 'c' )
]

{ #category : 'tests' }
JSONPathRegexpTest >> testSearch [

	self assert: 'b+' finds: #( 'b' 'abbc' 'ab' ) butNot: #( '' 'ac' ).
	self assert: 'b*' finds: #( '' 'ac' ) butNot: #(  ).
	self assert: 'aab' finds: #( 'aaab' ) butNot: #( 'aba' ).
	self assert: '[^a]' finds: { ('a' , String lf) } butNot: #( 'aa' )
]
