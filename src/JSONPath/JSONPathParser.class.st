"
I parse a JSONPath expression into a JSONPathQuery, following the grammar of RFC 9535, appendix A.

I also check what the grammar alone does not say: that each part of a filter is used for something it can be, see JSONPathFilterExpression, and that a function exists and gets the arguments it takes. An expression I accept can be evaluated on any value.

I stop at the first problem and signal it with its position.

	(JSONPathParser on: '$.books[0]') parse. ""a JSONPathQuery""
"
Class {
	#name : 'JSONPathParser',
	#superclass : 'JSONPathReader',
	#category : 'JSONPath-Parsing',
	#package : 'JSONPath',
	#tag : 'Parsing'
}

{ #category : 'accessing' }
JSONPathParser class >> maximumInteger [
	"The indices of an expression are the integers an IEEE 754 double holds exactly."

	^ 2 ** 53 - 1
]

{ #category : 'parsing - filters' }
JSONPathParser >> check: anExpression canBe: aType at: aPosition [
	"The types of RFC 9535 are checked here, once, so that no evaluation meets a wrong one."

	(anExpression canBe: aType) ifTrue: [ ^ self ].
	aType = #value ifTrue: [ ^ self invalid: 'Expected something with a single value' at: aPosition ].
	aType = #nodes ifTrue: [ ^ self invalid: 'Expected a query' at: aPosition ].
	^ self invalid: 'Expected a condition, and this is a value to compare' at: aPosition
]

{ #category : 'parsing - filters' }
JSONPathParser >> compare: anExpression with: anotherExpression by: anOperator [

	anOperator = '==' ifTrue: [ ^ JSONPathEqual left: anExpression right: anotherExpression ].
	anOperator = '!=' ifTrue: [ ^ JSONPathNot condition: (JSONPathEqual left: anExpression right: anotherExpression) onceIfFixed ].
	anOperator = '<' ifTrue: [ ^ JSONPathLess left: anExpression right: anotherExpression ].
	anOperator = '<=' ifTrue: [ ^ JSONPathLessOrEqual left: anExpression right: anotherExpression ].
	anOperator = '>' ifTrue: [ ^ JSONPathLess left: anotherExpression right: anExpression ].
	^ JSONPathLessOrEqual left: anotherExpression right: anExpression
]

{ #category : 'parsing - numbers' }
JSONPathParser >> decimal: digits scale: anInteger [
	"Answer the double nearest to the integer written with the digits, times ten to the power of the scale. A double has a decimal exponent between -324 and 308: past it, the exact number would only cost time and memory."

	| value magnitude |
	value := digits asInteger.
	value = 0 ifTrue: [ ^ 0 ].
	magnitude := digits size + anInteger.
	magnitude > 400 ifTrue: [
			digits first = $0 ifFalse: [ ^ Float infinity ].
			^ self decimal: value printString scale: anInteger ].
	magnitude < -400 ifTrue: [ ^ 0 ].
	^ (value * (10 raisedTo: anInteger)) asFloat
]

{ #category : 'testing' }
JSONPathParser >> isAtBlank [

	^ self isBlank: self peek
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
JSONPathParser >> isAtWordStart [

	^ self atEnd not and: [ self peek between: $a and: $z ]
]

{ #category : 'testing' }
JSONPathParser >> isBlank: aCharacterOrNil [

	^ aCharacterOrNil isNotNil and: [ #( 32 9 10 13 ) includes: aCharacterOrNil codePoint ]
]

{ #category : 'testing' }
JSONPathParser >> isSingular: aSegment from: start [
	"Whether the segment just read selects one node at most, and is written the way RFC 9535 asks for in a query used as a value: without blanks inside the brackets."

	aSegment isSingular ifFalse: [ ^ false ].
	(expression at: start) = $[ ifFalse: [ ^ true ].
	^ ((self isBlank: (expression at: start + 1)) or: [ self isBlank: (expression at: position - 2) ]) not
]

{ #category : 'parsing' }
JSONPathParser >> parse [
	"Answer the query of the whole expression."

	| segments |
	(self peekFor: $$) ifFalse: [ ^ self invalid: 'Expected $' ].
	segments := Array streamContents: [ :stream |
			            [ self atEnd ] whileFalse: [
					            | start |
					            start := position.
					            self skipBlanks.
					            self atEnd ifTrue: [ ^ self invalid: 'Unexpected blank after the last segment' at: start ].
					            stream nextPut: self parseSegment ] ].
	^ JSONPathQuery segments: segments isSingular: false
]

{ #category : 'parsing - functions' }
JSONPathParser >> parseArgumentOf: aFunctionClass at: anIndex [
	"The grammar also lets a condition be an argument. No function takes one, so I read an operand only."

	| start argument |
	start := position.
	anIndex > aFunctionClass parameterTypes size ifTrue: [ ^ self invalid: 'Too many arguments for ' , aFunctionClass functionName ].
	argument := self parseOperand.
	self check: argument canBe: (aFunctionClass parameterTypes at: anIndex) at: start.
	^ argument
]

{ #category : 'parsing - filters' }
JSONPathParser >> parseBasicCondition [

	| start operand |
	(self peekFor: $!) ifTrue: [
			self skipBlanks.
			^ (JSONPathNot condition: self parseNegatedCondition) onceIfFixed ].
	self peek = $( ifTrue: [ ^ self parseParenthesizedCondition ].
	start := position.
	operand := self parseOperand.
	self skipBlanks.
	^ self parseComparisonOperator
		  ifNil: [
				  self check: operand canBe: #logical at: start.
				  operand ]
		  ifNotNil: [ :operator |
				  self check: operand canBe: #value at: start.
				  self skipBlanks.
				  (self compare: operand with: self parseComparedOperand by: operator) onceIfFixed ]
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

{ #category : 'parsing - functions' }
JSONPathParser >> parseCallOf: aFunctionClass [
	"The opening parenthesis is read."

	| arguments |
	arguments := OrderedCollection new.
	self skipBlanks.
	self peek = $) ifFalse: [
			[
				self skipBlanks.
				arguments add: (self parseArgumentOf: aFunctionClass at: arguments size + 1).
				self skipBlanks.
				self peekFor: $, ] whileTrue ].
	self peek = $) ifFalse: [ ^ self invalid: 'Expected , or )' ].
	arguments size < aFunctionClass parameterTypes size ifTrue: [
		^ self invalid: 'Missing argument for ' , aFunctionClass functionName ].
	self next.
	^ (aFunctionClass arguments: arguments asArray) onceIfFixed
]

{ #category : 'parsing - filters' }
JSONPathParser >> parseComparedOperand [

	| start operand |
	start := position.
	operand := self parseOperand.
	self check: operand canBe: #value at: start.
	^ operand
]

{ #category : 'parsing - filters' }
JSONPathParser >> parseComparisonOperator [
	"Answer nil when there is none here."

	^ #( '==' '!=' '<=' '>=' '<' '>' ) detect: [ :operator | self peekForAll: operator ] ifNone: [ nil ]
]

{ #category : 'parsing - filters' }
JSONPathParser >> parseCondition [

	| conditions |
	conditions := self parseConditionsSeparatedBy: '||' with: [ self parseConjunction ].
	^ conditions size = 1
		  ifTrue: [ conditions first ]
		  ifFalse: [ (JSONPathOr conditions: conditions) onceIfFixed ]
]

{ #category : 'parsing - filters' }
JSONPathParser >> parseConditionsSeparatedBy: anOperator with: aBlock [

	^ Array streamContents: [ :stream |
			  [
				  stream nextPut: aBlock value.
				  self skipBlanks.
				  self peekForAll: anOperator ] whileTrue: [ self skipBlanks ] ]
]

{ #category : 'parsing - filters' }
JSONPathParser >> parseConjunction [

	| conditions |
	conditions := self parseConditionsSeparatedBy: '&&' with: [ self parseBasicCondition ].
	^ conditions size = 1
		  ifTrue: [ conditions first ]
		  ifFalse: [ (JSONPathAnd conditions: conditions) onceIfFixed ]
]

{ #category : 'parsing - strings' }
JSONPathParser >> parseEscapeQuotedBy: aQuote [
	"The backslash is read. A string can escape its own quote only."

	| start character control |
	start := position - 1.
	self atEnd ifTrue: [ ^ self invalid: 'Expected an escape' ].
	character := self next.
	(character = aQuote or: [ '\/' includes: character ]) ifTrue: [ ^ character ].
	character = $u ifTrue: [ ^ self parseUnicodeEscapeFrom: start ].
	control := 'bfnrt' indexOf: character ifAbsent: [ ^ self invalid: 'Unknown escape' at: start ].
	^ Character value: (#( 8 12 10 13 9 ) at: control)
]

{ #category : 'parsing - numbers' }
JSONPathParser >> parseExponent [
	"Answer 0 when there is none."

	| isNegative exponent |
	((self peekFor: $e) or: [ self peekFor: $E ]) ifFalse: [ ^ 0 ].
	isNegative := self peekFor: $-.
	isNegative ifFalse: [ self peekFor: $+ ].
	exponent := self nextDigits asInteger.
	^ isNegative
		  ifTrue: [ exponent negated ]
		  ifFalse: [ exponent ]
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
	value := self parseUnsignedIntegerFrom: start.
	(isNegative and: [ value = 0 ]) ifTrue: [ ^ self invalid: '-0 is not an integer' at: start ].
	value > self class maximumInteger ifTrue: [ ^ self invalid: 'Integer out of range' at: start ].
	^ isNegative
		  ifTrue: [ value negated ]
		  ifFalse: [ value ]
]

{ #category : 'parsing - filters' }
JSONPathParser >> parseNegatedCondition [
	"A comparison is negated in parentheses only."

	| start operand |
	self peek = $( ifTrue: [ ^ self parseParenthesizedCondition ].
	start := position.
	operand := self parseOperand.
	self check: operand canBe: #logical at: start.
	^ operand
]

{ #category : 'parsing - numbers' }
JSONPathParser >> parseNumber [
	"Answer an integer for a number written as one, else a double."

	| start isNegative integer fraction exponent value |
	start := position.
	isNegative := self peekFor: $-.
	integer := self parseUnsignedIntegerFrom: start.
	fraction := (self peekFor: $.)
		            ifTrue: [ self nextDigits ]
		            ifFalse: [ '' ].
	exponent := self parseExponent.
	value := (fraction isEmpty and: [ exponent = 0 ])
		         ifTrue: [ integer ]
		         ifFalse: [ self decimal: integer printString , fraction scale: exponent - fraction size ].
	^ isNegative
		  ifTrue: [ value negated ]
		  ifFalse: [ value ]
]

{ #category : 'parsing - filters' }
JSONPathParser >> parseOperand [
	"A literal, a query or a function."

	| character |
	character := self peek.
	('''"' includes: character) ifTrue: [ ^ JSONPathLiteral value: self parseString ].
	(self isAtDigit or: [ character = $- ]) ifTrue: [ ^ JSONPathLiteral value: self parseNumber ].
	(self peekFor: $@) ifTrue: [ ^ self parseQueryOf: JSONPathQuery ].
	(self peekFor: $$) ifTrue: [ ^ self parseQueryOf: JSONPathAbsoluteQuery ].
	self isAtWordStart ifTrue: [ ^ self parseWord ].
	^ self invalid: 'Expected a literal, a query or a function'
]

{ #category : 'parsing' }
JSONPathParser >> parseOptionalInteger [
	"Answer nil when there is none here."

	(self isAtDigit or: [ self peek = $- ]) ifFalse: [ ^ nil ].
	^ self parseInteger
]

{ #category : 'parsing - filters' }
JSONPathParser >> parseParenthesizedCondition [

	| condition |
	self expect: $(.
	self skipBlanks.
	condition := self parseCondition.
	self expect: $).
	^ condition
]

{ #category : 'parsing - filters' }
JSONPathParser >> parseQueryOf: aClass [
	"The segments of a query in a filter. What follows them tells where they end, and the blanks before it belong to neither."

	| segments isSingular start |
	isSingular := true.
	segments := Array streamContents: [ :stream |
			            [
				            self skipBlanks.
				            start := position.
				            '.[' includes: self peek ] whileTrue: [
					            | segment |
					            segment := self parseSegment.
					            isSingular := isSingular and: [ self isSingular: segment from: start ].
					            stream nextPut: segment ] ].
	^ (aClass segments: segments isSingular: isSingular) onceIfFixed
]

{ #category : 'parsing' }
JSONPathParser >> parseSegment [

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
	('''"' includes: character) ifTrue: [ ^ JSONPathNameSelector named: self parseString ].
	(self peekFor: $*) ifTrue: [ ^ JSONPathWildcardSelector new ].
	(self isAtDigit or: [ '-:' includes: character ]) ifTrue: [ ^ self parseIndexOrSlice ].
	(self peekFor: $?) ifTrue: [
			self skipBlanks.
			^ JSONPathFilterSelector condition: self parseCondition ].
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
	"The backslash, at the given position, and the u are read. A character past U+FFFF takes two escapes, a high and a low surrogate, and neither goes alone. Each of them holds ten bits of what is past U+FFFF."

	| high low |
	high := self parseHexadecimalCode.
	(self isSurrogate: high) ifFalse: [ ^ Character value: high ].
	((self isHighSurrogate: high) and: [ (self peekFor: $\) and: [ self peekFor: $u ] ]) ifFalse: [
		^ self invalid: 'Unpaired surrogate' at: start ].
	low := self parseHexadecimalCode.
	(self isLowSurrogate: low) ifFalse: [ ^ self invalid: 'Unpaired surrogate' at: start ].
	^ Character value: ((high bitAnd: 16r3FF) bitShift: 10) + (low bitAnd: 16r3FF) + 16r10000
]

{ #category : 'parsing' }
JSONPathParser >> parseUnsignedIntegerFrom: start [
	"Read the digits of an integer whose sign, if any, is at the given position."

	| digits |
	digits := self nextDigits.
	(digits size > 1 and: [ digits first = $0 ]) ifTrue: [ ^ self invalid: 'An integer has no leading 0' at: start ].
	^ digits asInteger
]

{ #category : 'parsing - filters' }
JSONPathParser >> parseWord [

	| start word |
	start := position.
	[ self isAtWordStart or: [ self isAtDigit or: [ self peek = $_ ] ] ] whileTrue: [ self next ].
	word := expression copyFrom: start to: position - 1.
	(self peekFor: $() ifTrue: [
		^ self parseCallOf: (JSONPathFunction named: word ifNone: [ ^ self invalid: 'Unknown function ' , word at: start ]) ].
	word = 'true' ifTrue: [ ^ JSONPathLiteral value: true ].
	word = 'false' ifTrue: [ ^ JSONPathLiteral value: false ].
	word = 'null' ifTrue: [ ^ JSONPathLiteral value: nil ].
	^ self invalid: 'Expected a literal, a query or a function' at: start
]

{ #category : 'reading' }
JSONPathParser >> peekForAll: aString [
	"Read the given characters if they are the next ones, and answer whether they were."

	aString doWithIndex: [ :character :index |
		(expression at: position + index - 1 ifAbsent: [ ^ false ]) = character ifFalse: [ ^ false ] ].
	position := position + aString size.
	^ true
]

{ #category : 'reading' }
JSONPathParser >> skipBlanks [

	[ self isAtBlank ] whileTrue: [ self next ]
]
