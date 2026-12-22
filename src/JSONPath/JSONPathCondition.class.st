"
I hold for a node or not, and have no other use.
"
Class {
	#name : 'JSONPathCondition',
	#superclass : 'JSONPathFilterExpression',
	#category : 'JSONPath-Filters',
	#package : 'JSONPath',
	#tag : 'Filters'
}

{ #category : 'testing' }
JSONPathCondition class >> isAbstract [

	^ self == JSONPathCondition
]

{ #category : 'testing' }
JSONPathCondition >> canBe: aType [

	^ aType = #logical
]

{ #category : 'evaluating' }
JSONPathCondition >> holdsFor: aNode in: anEvaluation [

	^ self subclassResponsibility
]
