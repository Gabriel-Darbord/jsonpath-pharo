"
I read the general categories of Unicode from the file `unicode/DerivedGeneralCategory.txt` of the repository.

	JSONPathUnicodeData updateLibrary

writes the table of JSONPathUnicodeCategories again, after a newer version of the file replaced this one.
"
Class {
	#name : 'JSONPathUnicodeData',
	#superclass : 'Object',
	#category : 'JSONPath-Tests-Resources',
	#package : 'JSONPath-Tests',
	#tag : 'Resources'
}

{ #category : 'private' }
JSONPathUnicodeData class >> codePointFrom: aString [

	^ Integer readFrom: aString readStream base: 16
]

{ #category : 'accessing' }
JSONPathUnicodeData class >> ranges [
	"Answer each category followed by its ranges, as JSONPathUnicodeCategories class>>#ranges does. The surrogates, Cs, are left out: they are not characters, and an I-Regexp cannot name them."

	| rangesByCategory |
	rangesByCategory := Dictionary new.
	(JSONPathRepository fileAt: #( 'unicode' 'DerivedGeneralCategory.txt' )) readStreamDo: [ :stream |
			[ stream atEnd ] whileFalse: [
					| fields |
					fields := (stream nextLine copyUpTo: $#) substrings: ' ;.'.
					fields ifNotEmpty: [
							(rangesByCategory at: fields last ifAbsentPut: [ OrderedCollection new ])
								add: (self codePointFrom: fields first);
								add: (self codePointFrom: (fields at: fields size - 1)) ] ] ].
	rangesByCategory removeKey: 'Cs'.
	^ Array streamContents: [ :stream |
			  rangesByCategory keys sort do: [ :category |
					  stream
						  nextPut: category;
						  nextPut: (rangesByCategory at: category) asArray ] ]
]

{ #category : 'updating' }
JSONPathUnicodeData class >> updateLibrary [

	| source |
	source := String streamContents: [ :stream |
			          stream nextPutAll: 'ranges
	"Each category followed by its ranges, first and last code points. Generated: see the comment of the class."

	^ #('.
			          self ranges pairsDo: [ :category :ranges |
					          stream
						          cr;
						          tab;
						          print: category;
						          nextPutAll: ' #('.
					          ranges do: [ :codePoint |
							          stream
								          space;
								          print: codePoint ].
					          stream nextPutAll: ' )' ].
			          stream nextPutAll: ' )' ].
	JSONPathUnicodeCategories class compile: source classified: 'private'
]
