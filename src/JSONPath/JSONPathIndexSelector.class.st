"
I select one element of an array: `[0]` is the first, `[-1]` the last.

	'$[-1]' asJSONPath valuesIn: #( 7 8 9 ). ""#(9)""
"
Class {
	#name : 'JSONPathIndexSelector',
	#superclass : 'JSONPathSelector',
	#instVars : [
		'index'
	],
	#category : 'JSONPath-Selectors',
	#package : 'JSONPath',
	#tag : 'Selectors'
}

{ #category : 'instance creation' }
JSONPathIndexSelector class >> index: anInteger [

	^ self new initializeIndex: anInteger
]

{ #category : 'initialization' }
JSONPathIndexSelector >> initializeIndex: anInteger [

	index := anInteger
]

{ #category : 'testing' }
JSONPathIndexSelector >> isSingular [

	^ true
]

{ #category : 'evaluating' }
JSONPathIndexSelector >> selectFrom: aNode in: anEvaluation do: aBlock [

	| count position |
	count := aNode elementCount.
	position := index < 0
		            ifTrue: [ count + index ]
		            ifFalse: [ index ].
	(position between: 0 and: count - 1) ifTrue: [ aBlock value: (aNode elementAt: position) ]
]
