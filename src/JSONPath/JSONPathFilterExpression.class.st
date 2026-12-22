"
I am a part of the expression of a filter. I am evaluated for one node at a time: the one `@` stands for.

I can have up to three uses, the types of RFC 9535, section 2.4.1:

- #logical: I am a condition, see #holdsFor:in:
- #value: I give a value, or JSONPathNothing when there is none, see #valueFor:in:
- #nodes: I give nodes, see #nodesFor:in:do:

The parser asks me #canBe: before it uses me as one of them. An expression that would misuse me is invalid, so I am never evaluated for a type I do not have.
"
Class {
	#name : 'JSONPathFilterExpression',
	#superclass : 'Object',
	#category : 'JSONPath-Filters',
	#package : 'JSONPath',
	#tag : 'Filters'
}

{ #category : 'testing' }
JSONPathFilterExpression class >> isAbstract [

	^ self == JSONPathFilterExpression
]

{ #category : 'testing' }
JSONPathFilterExpression >> canBe: aType [
	"The type is #logical, #value or #nodes."

	^ self subclassResponsibility
]
