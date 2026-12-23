"
I compare two values as RFC 9535 says in section 2.3.5.2.2, which is not how Pharo compares objects:

- A missing value, JSONPathNothing, equals only another missing one. It is not null.
- Two numbers are compared by what they are in JSON, whatever their classes: 1 equals 1.0, and 0.1 equals the fraction 1/10, which STONJSON gives for 1e-1. Two integers are compared exactly, any other two as IEEE 754 doubles, the numbers that JSON programs exchange.
- Two strings are compared character by character, in the order of their code points.
- Two arrays are equal when their elements are, and two objects when they have the same names with equal values. The class of the collection does not count.
- Only two numbers or two strings have an order.

	'$[?@ == 1]' asJSONPath valuesIn: #( 1 1.0 '1' nil ). ""#(1 1.0)""
"
Class {
	#name : 'JSONPathComparison',
	#superclass : 'JSONPathCondition',
	#instVars : [
		'left',
		'right'
	],
	#category : 'JSONPath-Filters',
	#package : 'JSONPath',
	#tag : 'Filters'
}

{ #category : 'testing' }
JSONPathComparison class >> isAbstract [

	^ self == JSONPathComparison
]

{ #category : 'instance creation' }
JSONPathComparison class >> left: anExpression right: anotherExpression [

	^ self new initializeLeft: anExpression right: anotherExpression
]

{ #category : 'comparing' }
JSONPathComparison >> compare: aValue with: anotherValue [

	^ self subclassResponsibility
]

{ #category : 'private' }
JSONPathComparison >> compareNumber: aNumber with: anotherNumber by: aBlock [
	"Two integers are compared exactly, any other two as doubles."

	(aNumber isInteger and: [ anotherNumber isInteger ]) ifTrue: [ ^ aBlock value: aNumber value: anotherNumber ].
	^ aBlock value: aNumber asFloat value: anotherNumber asFloat
]

{ #category : 'private' }
JSONPathComparison >> doChildrenOf: aValue equal: anotherValue pendingIn: pending [

	aValue size = anotherValue size ifFalse: [ ^ false ].
	(JSONPathNode isObject: aValue) ifTrue: [
		^ (JSONPathNode isObject: anotherValue) and: [ self doMembersOf: aValue equal: anotherValue pendingIn: pending ] ].
	(JSONPathNode isArray: anotherValue) ifFalse: [ ^ false ].
	aValue with: anotherValue do: [ :each :other | (self mayElement: each equal: other pendingIn: pending) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'private' }
JSONPathComparison >> doMembersOf: anObject equal: anotherObject pendingIn: pending [
	"The names can be strings in one object and symbols in the other. An IdentityDictionary finds only a symbol."

	anObject keysAndValuesDo: [ :name :each |
			| other |
			other := anotherObject at: name ifAbsent: [ anotherObject at: name asSymbol ifAbsent: [ ^ false ] ].
			(self mayElement: each equal: other pendingIn: pending) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'comparing' }
JSONPathComparison >> does: aValue equal: anotherValue [
	"The arrays and objects still to compare are in a collection. A recursion would keep some contexts for each of them, which costs much more in a deep value."

	| pending |
	aValue == anotherValue ifTrue: [ ^ true ].
	((JSONPathNode isStructured: aValue) and: [ JSONPathNode isStructured: anotherValue ]) ifFalse: [
		^ self doesPrimitive: aValue equal: anotherValue ].
	pending := OrderedCollection with: aValue -> anotherValue.
	[ pending isEmpty ] whileFalse: [
			| pair |
			pair := pending removeLast.
			(self doChildrenOf: pair key equal: pair value pendingIn: pending) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'comparing' }
JSONPathComparison >> does: aValue precede: anotherValue [

	(aValue isNumber and: [ anotherValue isNumber ]) ifTrue: [
		^ self compareNumber: aValue with: anotherValue by: [ :one :other | one < other ] ].
	^ aValue isString and: [ anotherValue isString and: [ aValue < anotherValue ] ]
]

{ #category : 'private' }
JSONPathComparison >> doesPrimitive: aValue equal: anotherValue [

	(aValue isNumber and: [ anotherValue isNumber ]) ifFalse: [ ^ aValue = anotherValue ].
	^ self compareNumber: aValue with: anotherValue by: [ :one :other | one = other ]
]

{ #category : 'testing' }
JSONPathComparison >> hasOnlyFixedParts [

	^ left isFixed and: [ right isFixed ]
]

{ #category : 'evaluating' }
JSONPathComparison >> holdsFor: aNode in: anEvaluation [

	^ self compare: (left valueFor: aNode in: anEvaluation) with: (right valueFor: aNode in: anEvaluation)
]

{ #category : 'initialization' }
JSONPathComparison >> initializeLeft: anExpression right: anotherExpression [

	left := anExpression.
	right := anotherExpression
]

{ #category : 'private' }
JSONPathComparison >> mayElement: aValue equal: anotherValue pendingIn: pending [
	"Answer true for two arrays or objects, and leave them for later."

	((JSONPathNode isStructured: aValue) and: [ JSONPathNode isStructured: anotherValue ]) ifFalse: [
		^ self doesPrimitive: aValue equal: anotherValue ].
	aValue == anotherValue ifFalse: [ pending addLast: aValue -> anotherValue ].
	^ true
]
