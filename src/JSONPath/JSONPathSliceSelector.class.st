"
I select the elements of an array from a start, included, to an end, excluded, every step: `[start:end:step]`.

The three are optional. A negative start or end counts from the end of the array. A negative step goes backwards, and then the defaults cover the array from its last element to its first. A step of 0 selects nothing.

I follow the algorithm of RFC 9535, section 2.3.4.2.2.

	'$[1:3]' asJSONPath valuesIn: #( 7 8 9 10 ). ""#(8 9)""
	'$[::-1]' asJSONPath valuesIn: #( 7 8 9 10 ). ""#(10 9 8 7)""
"
Class {
	#name : 'JSONPathSliceSelector',
	#superclass : 'JSONPathSelector',
	#instVars : [
		'start',
		'end',
		'step'
	],
	#category : 'JSONPath-Selectors',
	#package : 'JSONPath',
	#tag : 'Selectors'
}

{ #category : 'instance creation' }
JSONPathSliceSelector class >> start: aStart end: anEnd step: aStep [
	"Each is an integer, or nil when the expression leaves it out."

	^ self new initializeStart: aStart end: anEnd step: aStep
]

{ #category : 'initialization' }
JSONPathSliceSelector >> initializeStart: aStart end: anEnd step: aStep [

	start := aStart.
	end := anEnd.
	step := aStep ifNil: [ 1 ]
]

{ #category : 'private' }
JSONPathSliceSelector >> positionOf: anInteger in: count [

	^ anInteger < 0
		  ifTrue: [ count + anInteger ]
		  ifFalse: [ anInteger ]
]

{ #category : 'evaluating' }
JSONPathSliceSelector >> selectBackwardFrom: aNode do: aBlock [

	| count first beforeLast |
	count := aNode elementCount.
	first := start ifNil: [ count - 1 ] ifNotNil: [ (self positionOf: start in: count) min: count - 1 ].
	beforeLast := end ifNil: [ -1 ] ifNotNil: [ (self positionOf: end in: count) max: -1 ].
	first to: beforeLast + 1 by: step do: [ :position | aBlock value: (aNode elementAt: position) ]
]

{ #category : 'evaluating' }
JSONPathSliceSelector >> selectForwardFrom: aNode do: aBlock [

	| count first afterLast |
	count := aNode elementCount.
	first := start ifNil: [ 0 ] ifNotNil: [ (self positionOf: start in: count) max: 0 ].
	afterLast := end ifNil: [ count ] ifNotNil: [ (self positionOf: end in: count) min: count ].
	first to: afterLast - 1 by: step do: [ :position | aBlock value: (aNode elementAt: position) ]
]

{ #category : 'evaluating' }
JSONPathSliceSelector >> selectFrom: aNode in: anEvaluation do: aBlock [

	step > 0 ifTrue: [ ^ self selectForwardFrom: aNode do: aBlock ].
	step < 0 ifTrue: [ ^ self selectBackwardFrom: aNode do: aBlock ]
]
