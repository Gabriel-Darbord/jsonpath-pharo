"
I hold when one of my conditions does: `@.a || @.b`.
"
Class {
	#name : 'JSONPathOr',
	#superclass : 'JSONPathCondition',
	#instVars : [
		'conditions'
	],
	#category : 'JSONPath-Filters',
	#package : 'JSONPath',
	#tag : 'Filters'
}

{ #category : 'instance creation' }
JSONPathOr class >> conditions: aCollection [

	^ self new initializeConditions: aCollection
]

{ #category : 'testing' }
JSONPathOr >> hasOnlyFixedParts [

	^ conditions allSatisfy: [ :condition | condition isFixed ]
]

{ #category : 'evaluating' }
JSONPathOr >> holdsFor: aNode in: anEvaluation [

	^ conditions anySatisfy: [ :condition | condition holdsFor: aNode in: anEvaluation ]
]

{ #category : 'initialization' }
JSONPathOr >> initializeConditions: aCollection [

	conditions := aCollection
]
