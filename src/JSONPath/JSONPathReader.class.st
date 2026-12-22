"
I read an expression one character at a time, and signal what is wrong in it with its position.

The grammars I am for are about ASCII digits, letters and blanks only, so I compare characters myself rather than ask them: Character>>#isDigit and the like answer for all of Unicode.

My subclasses are the parsers:

	(JSONPathParser on: '$.a') parse. ""a JSONPathQuery""
	(JSONPathRegexpParser on: 'a|b') parse. ""a JSONPathRegexpChoice""
"
Class {
	#name : 'JSONPathReader',
	#superclass : 'Object',
	#instVars : [
		'expression',
		'position'
	],
	#category : 'JSONPath-Parsing',
	#package : 'JSONPath',
	#tag : 'Parsing'
}

{ #category : 'testing' }
JSONPathReader class >> isAbstract [

	^ self == JSONPathReader
]

{ #category : 'instance creation' }
JSONPathReader class >> on: aString [

	^ self new initializeExpression: aString
]

{ #category : 'testing' }
JSONPathReader >> atEnd [

	^ position > expression size
]

{ #category : 'reading' }
JSONPathReader >> expect: aCharacter [

	(self peekFor: aCharacter) ifFalse: [ ^ self invalid: 'Expected ' , aCharacter asString ]
]

{ #category : 'initialization' }
JSONPathReader >> initialize [

	super initialize.
	position := 1
]

{ #category : 'initialization' }
JSONPathReader >> initializeExpression: aString [

	expression := aString
]

{ #category : 'signaling' }
JSONPathReader >> invalid: aReason [

	^ self invalid: aReason at: position
]

{ #category : 'signaling' }
JSONPathReader >> invalid: aReason at: aPosition [

	^ JSONPathInvalidExpression signal: aReason in: expression at: aPosition
]

{ #category : 'testing' }
JSONPathReader >> isAtDigit [

	^ self atEnd not and: [ self peek between: $0 and: $9 ]
]

{ #category : 'testing' }
JSONPathReader >> isHighSurrogate: aCodePoint [

	^ aCodePoint between: 16rD800 and: 16rDBFF
]

{ #category : 'testing' }
JSONPathReader >> isLowSurrogate: aCodePoint [

	^ aCodePoint between: 16rDC00 and: 16rDFFF
]

{ #category : 'testing' }
JSONPathReader >> isScalarValue: aCodePoint [
	"Whether it is a character of Unicode. Pharo also makes characters of surrogates, and of code points past the last one."

	^ aCodePoint <= 16r10FFFF and: [ (self isSurrogate: aCodePoint) not ]
]

{ #category : 'testing' }
JSONPathReader >> isSurrogate: aCodePoint [

	^ (self isHighSurrogate: aCodePoint) or: [ self isLowSurrogate: aCodePoint ]
]

{ #category : 'reading' }
JSONPathReader >> next [

	| character |
	character := self peek.
	position := position + 1.
	^ character
]

{ #category : 'reading' }
JSONPathReader >> nextDigits [
	"Read one digit or more, and answer them as a string."

	| start |
	start := position.
	[ self isAtDigit ] whileTrue: [ self next ].
	position = start ifTrue: [ ^ self invalid: 'Expected a digit' ].
	^ expression copyFrom: start to: position - 1
]

{ #category : 'parsing' }
JSONPathReader >> parse [
	"Read the whole expression."

	^ self subclassResponsibility
]

{ #category : 'reading' }
JSONPathReader >> peek [
	"Answer nil at the end."

	self atEnd ifTrue: [ ^ nil ].
	^ expression at: position
]

{ #category : 'reading' }
JSONPathReader >> peekFor: aCharacter [
	"Read the next character if it is the given one, and answer whether it was."

	self peek = aCharacter ifFalse: [ ^ false ].
	position := position + 1.
	^ true
]
