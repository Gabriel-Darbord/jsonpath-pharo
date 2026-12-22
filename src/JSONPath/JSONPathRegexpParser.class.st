"
I parse a regular expression into JSONPathRegexpNodes, following the grammar of RFC 9485.

I accept nothing else. Other engines give a meaning to `\d`, `(?:a)` or `[a&&b]`. An expression that uses them would match by accident, or not match for a reason nobody sees, if I let them through.

	(JSONPathRegexpParser on: 'a|b') parse. ""a JSONPathRegexpChoice""
"
Class {
	#name : 'JSONPathRegexpParser',
	#superclass : 'JSONPathReader',
	#category : 'JSONPath-Regexps',
	#package : 'JSONPath',
	#tag : 'Regexps'
}

{ #category : 'testing' }
JSONPathRegexpParser >> isAtRange [
	"Whether the next character is a - that makes a range. The last one of a class stands for itself."

	^ self peek = $- and: [ (expression at: position + 1 ifAbsent: [ nil ]) ~= $] ]
]

{ #category : 'private' }
JSONPathRegexpParser >> only: aCodePoint [

	^ JSONPathRegexpCharacters from: aCodePoint to: aCodePoint
]

{ #category : 'parsing' }
JSONPathRegexpParser >> parse [

	| tree |
	tree := self parseChoice.
	self atEnd ifFalse: [ ^ self invalid: 'Unexpected )' ].
	^ tree
]

{ #category : 'parsing' }
JSONPathRegexpParser >> parseAtom [

	(self peekFor: $() ifTrue: [
			| choice |
			choice := self parseChoice.
			self expect: $).
			^ choice ].
	(self peekFor: $[) ifTrue: [ ^ self parseClass ].
	(self peekFor: $.) ifTrue: [ ^ (JSONPathRegexpCharacters ranges: #( 10 10 13 13 )) complement ].
	(self peekFor: $\) ifTrue: [ ^ self parseCategory ifNil: [ self only: self parseEscape ] ].
	('*+?{}]' includes: self peek) ifTrue: [ ^ self invalid: 'Expected a character, a class or a group' ].
	^ self only: self parseCharacter
]

{ #category : 'parsing' }
JSONPathRegexpParser >> parseBounds [
	"The opening brace is read. Answer the minimum and the maximum."

	| start minimum maximum |
	start := position.
	minimum := self nextDigits asInteger.
	maximum := (self peekFor: $,)
		           ifFalse: [ minimum ]
		           ifTrue: [ self isAtDigit ifTrue: [ self nextDigits asInteger ] ].
	self expect: $}.
	(maximum isNotNil and: [ maximum < minimum ]) ifTrue: [ ^ self invalid: 'The maximum is less than the minimum' at: start ].
	^ {
		  minimum.
		  maximum }
]

{ #category : 'parsing' }
JSONPathRegexpParser >> parseCategory [
	"The backslash is read. Answer nil when what follows is not a category."

	| isComplement start end name characters |
	isComplement := self peek = $P.
	(isComplement or: [ self peek = $p ]) ifFalse: [ ^ nil ].
	self next.
	self expect: ${.
	start := position.
	end := expression indexOf: $} startingAt: start ifAbsent: [ ^ self invalid: 'Unclosed category' ].
	name := expression copyFrom: start to: end - 1.
	characters := JSONPathUnicodeCategories charactersOf: name ifAbsent: [ ^ self invalid: 'Unknown category' ].
	position := end + 1.
	^ isComplement
		  ifTrue: [ characters complement ]
		  ifFalse: [ characters ]
]

{ #category : 'parsing' }
JSONPathRegexpParser >> parseCharacter [
	"Answer the code point of a character that stands for itself."

	(self atEnd not and: [ self isScalarValue: self peek codePoint ]) ifFalse: [ ^ self invalid: 'Expected a character' ].
	^ self next codePoint
]

{ #category : 'parsing' }
JSONPathRegexpParser >> parseChoice [

	| branches |
	branches := OrderedCollection new.
	[
		branches add: self parseSequence.
		self peekFor: $| ] whileTrue.
	^ branches size = 1
		  ifTrue: [ branches first ]
		  ifFalse: [ JSONPathRegexpChoice of: branches asArray ]
]

{ #category : 'parsing - classes' }
JSONPathRegexpParser >> parseClass [
	"The opening bracket is read. A - stands for itself at the start and at the end only."

	| isComplement parts characters |
	isComplement := self peekFor: $^.
	parts := OrderedCollection new.
	(self peekFor: $-) ifTrue: [ parts add: (self only: $- codePoint) ].
	[ parts isEmpty or: [ self peek ~= $] ] ] whileTrue: [ parts add: self parseClassPart ].
	self next.
	characters := JSONPathRegexpCharacters unionOf: parts.
	^ isComplement
		  ifTrue: [ characters complement ]
		  ifFalse: [ characters ]
]

{ #category : 'parsing - classes' }
JSONPathRegexpParser >> parseClassCharacter [

	(self peekFor: $\) ifTrue: [ ^ self parseEscape ].
	('-[]' includes: self peek) ifTrue: [ ^ self invalid: 'Character to escape in a class' ].
	^ self parseCharacter
]

{ #category : 'parsing - classes' }
JSONPathRegexpParser >> parseClassPart [

	| start low high |
	(self peek = $- and: [ self isAtRange not ]) ifTrue: [ ^ self only: self next codePoint ].
	start := position.
	(self peekFor: $\) ifTrue: [
			self parseCategory ifNotNil: [ :characters | ^ characters ].
			position := start ].
	low := self parseClassCharacter.
	self isAtRange ifFalse: [ ^ self only: low ].
	self next.
	high := self parseClassCharacter.
	high < low ifTrue: [ ^ self invalid: 'The range ends before it starts' at: start ].
	^ JSONPathRegexpCharacters from: low to: high
]

{ #category : 'parsing' }
JSONPathRegexpParser >> parseEscape [
	"The backslash is read. Answer the code point of the character it escapes."

	| index |
	index := 'nrt' indexOf: self peek.
	index > 0 ifTrue: [
			self next.
			^ #( 10 13 9 ) at: index ].
	('()*+-.?[\]^{|}' includes: self peek) ifFalse: [ ^ self invalid: 'Unknown escape' at: position - 1 ].
	^ self next codePoint
]

{ #category : 'parsing' }
JSONPathRegexpParser >> parsePiece [

	| atom bounds |
	atom := self parseAtom.
	bounds := self parseQuantifier ifNil: [ ^ atom ].
	^ JSONPathRegexpRepetition of: atom from: bounds first to: bounds second
]

{ #category : 'parsing' }
JSONPathRegexpParser >> parseQuantifier [
	"Answer the minimum and the maximum, or nil when there is no quantifier here."

	(self peekFor: $*) ifTrue: [ ^ #( 0 nil ) ].
	(self peekFor: $+) ifTrue: [ ^ #( 1 nil ) ].
	(self peekFor: $?) ifTrue: [ ^ #( 0 1 ) ].
	(self peekFor: ${) ifTrue: [ ^ self parseBounds ].
	^ nil
]

{ #category : 'parsing' }
JSONPathRegexpParser >> parseSequence [

	| pieces |
	pieces := OrderedCollection new.
	[ self atEnd or: [ '|)' includes: self peek ] ] whileFalse: [ pieces add: self parsePiece ].
	^ pieces size = 1
		  ifTrue: [ pieces first ]
		  ifFalse: [ JSONPathRegexpSequence of: pieces asArray ]
]
