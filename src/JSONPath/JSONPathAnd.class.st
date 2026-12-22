"
I hold when all my conditions do: `@.a && @.b`.
"
Class {
	#name : 'JSONPathAnd',
	#superclass : 'JSONPathCondition',
	#instVars : [
		'conditions'
	],
	#category : 'JSONPath-Filters',
	#package : 'JSONPath',
	#tag : 'Filters'
}

{ #category : 'instance creation' }
JSONPathAnd class >> conditions: aCollection [

	^ self new initializeConditions: aCollection
]

{ #category : 'testing' }
JSONPathAnd >> hasOnlyFixedParts [

	^ conditions allSatisfy: [ :condition | condition isFixed ]
]

{ #category : 'evaluating' }
JSONPathAnd >> holdsFor: aNode in: anEvaluation [

	^ conditions allSatisfy: [ :condition | condition holdsFor: aNode in: anEvaluation ]
]

{ #category : 'initialization' }
JSONPathAnd >> initializeConditions: aCollection [

	conditions := aCollection
]
