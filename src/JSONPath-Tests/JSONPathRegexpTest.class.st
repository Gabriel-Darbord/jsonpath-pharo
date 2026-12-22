Class {
	#name : 'JSONPathRegexpTest',
	#superclass : 'TestCase',
	#category : 'JSONPath-Tests',
	#package : 'JSONPath-Tests'
}

{ #category : 'asserting' }
JSONPathRegexpTest >> assert: aPattern finds: strings butNot: otherStrings [

	| regexp |
	regexp := JSONPathRegexp parse: aPattern.
	strings do: [ :string | self assert: (regexp isFoundIn: string) description: [ aPattern , ' in ' , string ] ].
	otherStrings do: [ :string | self deny: (regexp isFoundIn: string) description: [ aPattern , ' not in ' , string ] ]
]

{ #category : 'asserting' }
JSONPathRegexpTest >> assert: aPattern isInvalidAt: aPosition [

	self
		should: [ JSONPathRegexp parse: aPattern ]
		raise: JSONPathInvalidExpression
		withExceptionDo: [ :error | self assert: aPattern -> error position equals: aPattern -> aPosition ]
]

{ #category : 'asserting' }
JSONPathRegexpTest >> assert: aPattern matches: strings butNot: otherStrings [

	| regexp |
	regexp := JSONPathRegexp parse: aPattern.
	strings do: [ :string | self assert: (regexp matches: string) description: [ aPattern , ' for ' , string ] ].
	otherStrings do: [ :string | self deny: (regexp matches: string) description: [ aPattern , ' not for ' , string ] ]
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

	#( 'L' 'Ll' 'Lm' 'Lo' 'Lt' 'Lu' 'M' 'Mc' 'Me' 'Mn' 'N' 'Nd' 'Nl' 'No' 'P' 'Pc' 'Pd' 'Pe' 'Pf' 'Pi' 'Po' 'Ps' 'Z' 'Zl' 'Zp' 'Zs' 'S'
	   'Sc' 'Sk' 'Sm' 'So' 'C' 'Cc' 'Cf' 'Cn' 'Co' ) do: [ :name |
		self deny: ((JSONPathRegexp parse: '\p{' , name , '}') matches: '') ].
	#( 'Cs' 'X' 'Lx' 'l' '' 'Lu ' '^Lu' 'IsBasicLatin' 'Letter' ) do: [ :name |
		self assert: '\p{' , name , '}' isInvalidAt: 4 ]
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
	self assert: '[\[\]\\\-\^\n]' matches: { '['. ']'. '\'. '-'. '^'. String lf } butNot: #( 'n' )
]

{ #category : 'tests' }
JSONPathRegexpTest >> testDotIsAnyCharacterButTheEndsOfALine [

	self assert: 'a.b' matches: #( 'a.b' 'a𝄞b' 'a b' ) butNot: { 'ab'. ('a' , String lf , 'b'). ('a' , String cr , 'b') }.
	self assert: '.' matches: {
			(String with: (Character value: 16r2028)).
			(String with: (Character value: 0)) } butNot: #(  )
]

{ #category : 'tests' }
JSONPathRegexpTest >> testEscapes [

	self assert: '\(\)\*\+\-\.\?\[\\\]\^\{\|\}' matches: #( '()*+-.?[\]^{|}' ) butNot: #(  ).
	self assert: '\n\r\t' matches: {
			(String
				 with: Character lf
				 with: Character cr
				 with: Character tab) } butNot: #( 'nrt' )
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

	#( 'a{1000}' '(a|b){1000}' '(ab?){1000}' ) do: [ :pattern |
			| state hashes |
			state := (JSONPathRegexp parse: pattern) matchStart.
			hashes := Set new.
			1000 timesRepeat: [
					hashes add: state hash.
					state := state after: $a ].
			self assert: state isFinal.
			self assert: hashes size > 990 description: pattern ].
	self assert: ((1 to: 1000) collect: [ :count |
			 (JSONPathRegexpRepetition of: JSONPathRegexpCharacters all from: count to: count) hash ]) asSet size > 990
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

	| regexp string |
	regexp := JSONPathRegexp parse: '(a|b)*a(a|b){300}'.
	string := String new: 3000 streamContents: [ :stream | 3000 timesRepeat: [ stream nextPut: 'ab' atRandom ] ].
	string at: 2700 put: $a.
	self assert: (regexp matches: string).
	string at: 2700 put: $b.
	self deny: (regexp matches: string)
]

{ #category : 'tests' }
JSONPathRegexpTest >> testNoAnchorsNorShorthands [

	self assert: '^a$' matches: #( '^a$' ) butNot: #( 'a' ).
	self assert: 'a' matches: #( 'a' ) butNot: { 'ba'. ('a' , String lf) }
]

{ #category : 'tests' }
JSONPathRegexpTest >> testNoExponentialTime [

	"Engines that try one way after the other take a time that doubles with each character."

	| string |
	string := String new: 5000 withAll: $a.
	#( '(a*)*b' '(a|a)*b' '(a|aa)+b' '(.*)(.*)(.*)(.*)b' ) do: [ :pattern |
			self assert: pattern matches: { (string , 'b') } butNot: { string }.
			self assert: pattern finds: { (string , 'b') } butNot: { string } ]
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
