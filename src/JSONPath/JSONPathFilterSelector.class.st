"
I select the members of an object and the elements of an array for which my condition holds: `?@.price < 10`.

	'$[?@ < 10]' asJSONPath valuesIn: #( 8 12 ). ""#(8)""
"
Class {
	#name : 'JSONPathFilterSelector',
	#superclass : 'JSONPathSelector',
	#instVars : [
		'condition'
	],
	#category : 'JSONPath-Selectors',
	#package : 'JSONPath',
	#tag : 'Selectors'
}

{ #category : 'instance creation' }
JSONPathFilterSelector class >> condition: aFilterExpression [

	^ self new initializeCondition: aFilterExpression
]

{ #category : 'initialization' }
JSONPathFilterSelector >> initializeCondition: aFilterExpression [

	condition := aFilterExpression
]

{ #category : 'evaluating' }
JSONPathFilterSelector >> selectFrom: aNode in: anEvaluation do: aBlock [

	aNode childrenDo: [ :child | (condition holdsFor: child in: anEvaluation) ifTrue: [ aBlock value: child ] ]
]
