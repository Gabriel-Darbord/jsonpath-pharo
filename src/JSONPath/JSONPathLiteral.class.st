"
I am a number, a string, true, false or null written in the expression.

	'$[?@ == null]' asJSONPath pathsIn: #( 1 nil ). ""#('$[1]')""
"
Class {
	#name : 'JSONPathLiteral',
	#superclass : 'JSONPathFilterExpression',
	#instVars : [
		'value'
	],
	#category : 'JSONPath-Filters',
	#package : 'JSONPath',
	#tag : 'Filters'
}

{ #category : 'instance creation' }
JSONPathLiteral class >> value: aValue [

	^ self new initializeValue: aValue
]

{ #category : 'testing' }
JSONPathLiteral >> canBe: aType [

	^ aType = #value
]

{ #category : 'initialization' }
JSONPathLiteral >> initializeValue: aValue [

	value := aValue
]

{ #category : 'testing' }
JSONPathLiteral >> isFixed [

	^ true
]

{ #category : 'evaluating' }
JSONPathLiteral >> valueFor: aNode in: anEvaluation [

	^ value
]
