"
I am several conditions put together: `@.a && @.b`. My subclasses say how many of them must hold.

	'$[?@ > 1 && @ < 9]' asJSONPath valuesIn: #( 1 5 9 ). ""#(5)""
"
Class {
	#name : 'JSONPathCompoundCondition',
	#superclass : 'JSONPathCondition',
	#instVars : [
		'conditions'
	],
	#category : 'JSONPath-Filters',
	#package : 'JSONPath',
	#tag : 'Filters'
}

{ #category : 'instance creation' }
JSONPathCompoundCondition class >> conditions: aCollection [

	^ self new initializeConditions: aCollection
]

{ #category : 'testing' }
JSONPathCompoundCondition class >> isAbstract [

	^ self == JSONPathCompoundCondition
]

{ #category : 'testing' }
JSONPathCompoundCondition >> hasOnlyFixedParts [

	^ conditions allSatisfy: [ :condition | condition isFixed ]
]

{ #category : 'initialization' }
JSONPathCompoundCondition >> initializeConditions: aCollection [

	conditions := aCollection
]
