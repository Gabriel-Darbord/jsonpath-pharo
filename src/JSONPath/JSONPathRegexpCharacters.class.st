"
I match one character of a set: `a`, `.`, `[a-z]` or `\p{Lu}`.

I hold the ranges of code points of the set in increasing order, as an Array of bounds: `#( 48 57 65 65 )` is `[0-9A]`.

	(JSONPathRegexpCharacters ranges: #( 48 57 65 65 )) includes: $7 codePoint. ""true""
"
Class {
	#name : 'JSONPathRegexpCharacters',
	#superclass : 'JSONPathRegexpNode',
	#instVars : [
		'ranges'
	],
	#category : 'JSONPath-Regexps',
	#package : 'JSONPath',
	#tag : 'Regexps'
}

{ #category : 'instance creation' }
JSONPathRegexpCharacters class >> all [

	^ self from: 0 to: self lastCodePoint
]

{ #category : 'instance creation' }
JSONPathRegexpCharacters class >> from: aCodePoint to: anotherCodePoint [

	^ self ranges: {
			  aCodePoint.
			  anotherCodePoint }
]

{ #category : 'accessing' }
JSONPathRegexpCharacters class >> lastCodePoint [

	^ 16r10FFFF
]

{ #category : 'instance creation' }
JSONPathRegexpCharacters class >> ranges: anArray [

	^ self new initializeRanges: anArray
]

{ #category : 'instance creation' }
JSONPathRegexpCharacters class >> unionOf: aCollection [
	"Answer the characters of any of the sets."

	| pairs ranges |
	pairs := OrderedCollection new.
	aCollection do: [ :set | set rangesDo: [ :low :high | pairs add: low -> high ] ].
	ranges := OrderedCollection new.
	(pairs asArray sort: [ :one :other | one key <= other key ]) do: [ :pair |
			(ranges isNotEmpty and: [ pair key <= (ranges last + 1) ])
				ifTrue: [ ranges at: ranges size put: (ranges last max: pair value) ]
				ifFalse: [
						ranges
							add: pair key;
							add: pair value ] ].
	^ self ranges: ranges asArray
]

{ #category : 'operations' }
JSONPathRegexpCharacters >> complement [
	"Answer all the other characters."

	| others next |
	others := OrderedCollection new.
	next := 0.
	self rangesDo: [ :low :high |
			low > next ifTrue: [
					others
						add: next;
						add: low - 1 ].
			next := high + 1 ].
	next <= self class lastCodePoint ifTrue: [
			others
				add: next;
				add: self class lastCodePoint ].
	^ self class ranges: others asArray
]

{ #category : 'matching' }
JSONPathRegexpCharacters >> enter: anExpansion before: anAgenda [

	anExpansion addCharacters: self before: anAgenda
]

{ #category : 'testing' }
JSONPathRegexpCharacters >> includes: aCodePoint [

	| low high middle |
	low := 1.
	high := ranges size // 2.
	[ low <= high ] whileTrue: [
			middle := low + high // 2.
			aCodePoint < (ranges at: middle * 2 - 1)
				ifTrue: [ high := middle - 1 ]
				ifFalse: [
						aCodePoint <= (ranges at: middle * 2) ifTrue: [ ^ true ].
						low := middle + 1 ] ].
	^ false
]

{ #category : 'initialization' }
JSONPathRegexpCharacters >> initializeRanges: anArray [

	ranges := anArray
]

{ #category : 'testing' }
JSONPathRegexpCharacters >> matchesEmpty [

	^ false
]

{ #category : 'accessing' }
JSONPathRegexpCharacters >> ranges [

	^ ranges
]

{ #category : 'enumerating' }
JSONPathRegexpCharacters >> rangesDo: aBlock [

	1 to: ranges size by: 2 do: [ :index | aBlock value: (ranges at: index) value: (ranges at: index + 1) ]
]
