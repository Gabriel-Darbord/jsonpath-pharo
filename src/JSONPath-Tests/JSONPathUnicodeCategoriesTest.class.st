"
I check the table of JSONPathUnicodeCategories: it is the one of the file of Unicode in the repository, and leaves no character out.
"
Class {
	#name : 'JSONPathUnicodeCategoriesTest',
	#superclass : 'TestCase',
	#category : 'JSONPath-Tests-Regexps',
	#package : 'JSONPath-Tests',
	#tag : 'Regexps'
}

{ #category : 'tests' }
JSONPathUnicodeCategoriesTest >> testEveryCodePointHasOneCategory [

	| next bounds |
	bounds := OrderedCollection with: 16rD800 -> 16rDFFF.
	JSONPathUnicodeCategories ranges pairsDo: [ :name :ranges | ranges pairsDo: [ :low :high | bounds add: low -> high ] ].
	next := 0.
	(bounds asArray sort: [ :one :other | one key < other key ]) do: [ :each |
			self assert: each key equals: next.
			next := each value + 1 ].
	self assert: next equals: 16r110000
]

{ #category : 'tests' }
JSONPathUnicodeCategoriesTest >> testRangesAreTheOnesOfUnicode [

	self assert: JSONPathUnicodeCategories ranges equals: JSONPathUnicodeData ranges
]
