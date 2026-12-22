"
I parse a JSONPath expression into segments, following the grammar of RFC 9535, appendix A.

The grammar is about ASCII digits, letters and blanks only, so I compare characters myself rather than ask them: Character>>#isDigit and the like answer for all of Unicode.

I stop at the first problem and signal it with its position.
"
Class {
	#name : 'JSONPathParser',
	#superclass : 'Object',
	#instVars : [
		'expression',
		'position'
	],
	#category : 'JSONPath-Parsing',
	#package : 'JSONPath',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
JSONPathParser class >> maximumInteger [
	"The integers of an expression are the ones an IEEE 754 double holds exactly."

	^ 2 ** 53 - 1
]

{ #category : 'instance creation' }
JSONPathParser class >> on: aString [

	^ self new initializeExpression: aString
]

{ #category : 'testing' }
JSONPathParser >> atEnd [

	^ position > expression size
]

{ #category : 'initialization' }
JSONPathParser >> initializeExpression: aString [

	expression := aString.
	position := 1
]

{ #category : 'signaling' }
JSONPathParser >> invalid: aReason [

	^ self invalid: aReason at: position
]

{ #category : 'signaling' }
JSONPathParser >> invalid: aReason at: aPosition [

	^ JSONPathInvalidExpression signal: aReason in: expression at: aPosition
]

{ #category : 'testing' }
JSONPathParser >> isAtDigit [

	^ self atEnd not and: [ self peek between: $0 and: $9 ]
]

{ #category : 'testing' }
JSONPathParser >> isAtNameCharacter [

	^ self isAtDigit or: [ self isAtNameStart ]
]

{ #category : 'testing' }
JSONPathParser >> isAtNameStart [

	| character |
	self atEnd ifTrue: [ ^ false ].
	character := self peek.
	^ (character between: $a and: $z) or: [
			  (character between: $A and: $Z) or: [
				  character = $_ or: [ character codePoint >= 16r80 and: [ self isScalarValue: character codePoint ] ] ] ]
]

{ #category : 'testing' }
JSONPathParser >> isHighSurrogate: aCodePoint [

	^ aCodePoint between: 16rD800 and: 16rDBFF
]

{ #category : 'testing' }
JSONPathParser >> isLowSurrogate: aCodePoint [

	^ aCodePoint between: 16rDC00 and: 16rDFFF
]

{ #category : 'testing' }
JSONPathParser >> isScalarValue: aCodePoint [
	"Whether it is a character of Unicode. Pharo also makes characters of surrogates, and of code points past the last one."

	^ aCodePoint <= 16r10FFFF and: [ (self isSurrogate: aCodePoint) not ]
]

{ #category : 'testing' }
JSONPathParser >> isSurrogate: aCodePoint [

	^ (self isHighSurrogate: aCodePoint) or: [ self isLowSurrogate: aCodePoint ]
]

{ #category : 'reading' }
JSONPathParser >> next [

	| character |
	character := self peek.
	position := position + 1.
	^ character
]

{ #category : 'parsing' }
JSONPathParser >> parse [
	"Answer the segments of the whole expression."

	(self peekFor: $$) ifFalse: [ ^ self invalid: 'Expected $' ].
	^ Array streamContents: [ :stream | [ self atEnd ] whileFalse: [ stream nextPut: self parseSegment ] ]
]

{ #category : 'parsing' }
JSONPathParser >> parseBracketedSelectors [

	| selectors |
	(self peekFor: $[) ifFalse: [ ^ self invalid: 'Expected . or [' ].
	selectors := OrderedCollection new.
	[
	self skipBlanks.
	selectors add: self parseSelector.
	self skipBlanks.
	self peekFor: $, ] whileTrue.
	(self peekFor: $]) ifFalse: [ ^ self invalid: 'Expected , or ]' ].
	^ selectors asArray
]

{ #category : 'parsing - strings' }
JSONPathParser >> parseEscapeQuotedBy: aQuote [
	"The backslash is read. A string can escape its own quote only."

	| start character control |
	start := position - 1.
	self atEnd ifTrue: [ ^ self invalid: 'Expected an escape' ].
	character := self next.
	(character = aQuote or: [ #( $\ $/ ) includes: character ]) ifTrue: [ ^ character ].
	character = $u ifTrue: [ ^ self parseUnicodeEscapeFrom: start ].
	control := 'bfnrt' indexOf: character ifAbsent: [ ^ self invalid: 'Unknown escape' at: start ].
	^ Character value: (#( 8 12 10 13 9 ) at: control)
]

{ #category : 'parsing - strings' }
JSONPathParser >> parseHexadecimalCode [

	| code digit |
	code := 0.
	4 timesRepeat: [
			digit := self atEnd
				         ifTrue: [ 0 ]
				         ifFalse: [ '0123456789abcdef' indexOf: self peek asLowercase ].
			digit = 0 ifTrue: [ ^ self invalid: 'Expected a hexadecimal digit' ].
			self next.
			code := code * 16 + digit - 1 ].
	^ code
]

{ #category : 'parsing' }
JSONPathParser >> parseIndexOrSlice [

	| start end step |
	start := self parseOptionalInteger.
	self skipBlanks.
	(self peekFor: $:) ifFalse: [ ^ JSONPathIndexSelector index: start ].
	self skipBlanks.
	end := self parseOptionalInteger.
	self skipBlanks.
	step := (self peekFor: $:) ifTrue: [
			        self skipBlanks.
			        self parseOptionalInteger ].
	^ JSONPathSliceSelector start: start end: end step: step
]

{ #category : 'parsing' }
JSONPathParser >> parseInteger [

	| start isNegative value |
	start := position.
	isNegative := self peekFor: $-.
	self isAtDigit ifFalse: [ ^ self invalid: 'Expected a digit' ].
	(self peekFor: $0) ifTrue: [
			isNegative ifTrue: [ ^ self invalid: '-0 is not an integer' at: start ].
			self isAtDigit ifTrue: [ ^ self invalid: 'An integer has no leading 0' at: start ].
			^ 0 ].
	value := 0.
	[ self isAtDigit ] whileTrue: [
			value := value * 10 + self next digitValue.
			value > self class maximumInteger ifTrue: [ ^ self invalid: 'Integer out of range' at: start ] ].
	^ isNegative
		  ifTrue: [ value negated ]
		  ifFalse: [ value ]
]

{ #category : 'parsing' }
JSONPathParser >> parseOptionalInteger [

	^ (self isAtDigit or: [ self peek = $- ]) ifTrue: [ self parseInteger ]
]

{ #category : 'parsing' }
JSONPathParser >> parseSegment [

	| start |
	start := position.
	self skipBlanks.
	self atEnd ifTrue: [ ^ self invalid: 'Unexpected blank after the last segment' at: start ].
	(self peekFor: $.) ifFalse: [ ^ JSONPathChildSegment selectors: self parseBracketedSelectors ].
	(self peekFor: $.) ifFalse: [ ^ JSONPathChildSegment selectors: { self parseShorthandSelector } ].
	^ JSONPathDescendantSegment selectors: (self peek = $[
			   ifTrue: [ self parseBracketedSelectors ]
			   ifFalse: [ { self parseShorthandSelector } ])
]

{ #category : 'parsing' }
JSONPathParser >> parseSelector [

	| character |
	character := self peek.
	(#( $' $" ) includes: character) ifTrue: [ ^ JSONPathNameSelector named: self parseString ].
	(self peekFor: $*) ifTrue: [ ^ JSONPathWildcardSelector new ].
	(self isAtDigit or: [ #( $- $: ) includes: character ]) ifTrue: [ ^ self parseIndexOrSlice ].
	character = $? ifTrue: [ ^ self unsupported: 'Filters are not supported' ].
	^ self invalid: 'Expected a selector'
]

{ #category : 'parsing' }
JSONPathParser >> parseShorthandSelector [
	"A name without quotes, or a wildcard."

	| start |
	(self peekFor: $*) ifTrue: [ ^ JSONPathWildcardSelector new ].
	self isAtNameStart ifFalse: [ ^ self invalid: 'Expected a name or *' ].
	start := position.
	[ self isAtNameCharacter ] whileTrue: [ self next ].
	^ JSONPathNameSelector named: (expression copyFrom: start to: position - 1)
]

{ #category : 'parsing - strings' }
JSONPathParser >> parseString [

	| start quote |
	start := position.
	quote := self next.
	^ String streamContents: [ :stream |
			  [ self peekFor: quote ] whileFalse: [
					  self atEnd ifTrue: [ ^ self invalid: 'Unclosed string' at: start ].
					  stream nextPut: (self parseStringCharacterQuotedBy: quote) ] ]
]

{ #category : 'parsing - strings' }
JSONPathParser >> parseStringCharacterQuotedBy: aQuote [

	| codePoint |
	(self peekFor: $\) ifTrue: [ ^ self parseEscapeQuotedBy: aQuote ].
	codePoint := self peek codePoint.
	(codePoint >= 16r20 and: [ self isScalarValue: codePoint ]) ifFalse: [ ^ self invalid: 'Character not allowed in a string' ].
	^ self next
]

{ #category : 'parsing - strings' }
JSONPathParser >> parseUnicodeEscapeFrom: start [
	"The backslash, at the given position, and the u are read. A character past U+FFFF takes two escapes, a high and a low surrogate, and neither goes alone."

	| high low |
	high := self parseHexadecimalCode.
	(self isSurrogate: high) ifFalse: [ ^ Character value: high ].
	((self isHighSurrogate: high) and: [ (self peekFor: $\) and: [ self peekFor: $u ] ]) ifFalse: [
		^ self invalid: 'Unpaired surrogate' at: start ].
	low := self parseHexadecimalCode.
	(self isLowSurrogate: low) ifFalse: [ ^ self invalid: 'Unpaired surrogate' at: start ].
	^ Character value: 16r10000 + ((high - 16rD800) * 16r400) + (low - 16rDC00)
]

{ #category : 'reading' }
JSONPathParser >> peek [
	"Answer nil at the end."

	^ expression at: position ifAbsent: [ nil ]
]

{ #category : 'reading' }
JSONPathParser >> peekFor: aCharacter [
	"Read the next character if it is the given one, and answer whether it was."

	self peek = aCharacter ifFalse: [ ^ false ].
	position := position + 1.
	^ true
]

{ #category : 'reading' }
JSONPathParser >> skipBlanks [

	[ self atEnd not and: [ #( 32 9 10 13 ) includes: self peek codePoint ] ] whileTrue: [ self next ]
]

{ #category : 'signaling' }
JSONPathParser >> unsupported: aReason [

	^ JSONPathUnsupportedExpression signal: aReason in: expression at: position
]
