"
I hold when my condition does not: `!@.a`. I am also what `!=` is to `==`.

	'$[?!(@ == 1)]' asJSONPath valuesIn: #( 1 2 ). ""#(2)""
"
Class {
	#name : 'JSONPathNot',
	#superclass : 'JSONPathCondition',
	#instVars : [
		'condition'
	],
	#category : 'JSONPath-Filters',
	#package : 'JSONPath',
	#tag : 'Filters'
}

{ #category : 'instance creation' }
JSONPathNot class >> condition: aFilterExpression [

	^ self new initializeCondition: aFilterExpression
]

{ #category : 'testing' }
JSONPathNot >> hasOnlyFixedParts [

	^ condition isFixed
]

{ #category : 'evaluating' }
JSONPathNot >> holdsFor: aNode in: anEvaluation [

	^ (condition holdsFor: aNode in: anEvaluation) not
]

{ #category : 'initialization' }
JSONPathNot >> initializeCondition: aFilterExpression [

	condition := aFilterExpression
]
