"
I am the segments of a path, applied one after the other from the node I am evaluated for. The whole expression is one, evaluated for the root, and so is `@.price` in a filter.

I give each node as soon as I find it, before looking for the next one. Whoever needs only the first can stop there.

In a filter I am a condition, which holds when I select a node, whatever its value. I am a value only when I am singular: written so that I cannot select two nodes.

	'$[?@[0]]' asJSONPath valuesIn: #( #( nil ) #( ) ). ""#(#(nil))""
"
Class {
	#name : 'JSONPathQuery',
	#superclass : 'JSONPathFilterExpression',
	#instVars : [
		'segments',
		'isSingular'
	],
	#category : 'JSONPath-Filters',
	#package : 'JSONPath',
	#tag : 'Filters'
}

{ #category : 'instance creation' }
JSONPathQuery class >> segments: aCollection isSingular: aBoolean [

	^ self new initializeSegments: aCollection isSingular: aBoolean
]

{ #category : 'testing' }
JSONPathQuery >> canBe: aType [

	^ aType ~= #value or: [ isSingular ]
]

{ #category : 'evaluating' }
JSONPathQuery >> holdsFor: aNode in: anEvaluation [

	self nodesFor: aNode in: anEvaluation do: [ :node | ^ true ].
	^ false
]

{ #category : 'initialization' }
JSONPathQuery >> initializeSegments: aCollection isSingular: aBoolean [

	segments := aCollection.
	isSingular := aBoolean
]

{ #category : 'evaluating' }
JSONPathQuery >> nodesFor: aNode in: anEvaluation do: aBlock [

	self
		selectFrom: aNode
		segment: 1
		in: anEvaluation
		do: aBlock
]

{ #category : 'private' }
JSONPathQuery >> selectFrom: aNode segment: anIndex in: anEvaluation do: aBlock [

	anIndex > segments size ifTrue: [ ^ aBlock value: aNode ].
	(segments at: anIndex) selectFrom: aNode in: anEvaluation do: [ :selected |
			self
				selectFrom: selected
				segment: anIndex + 1
				in: anEvaluation
				do: aBlock ]
]

{ #category : 'evaluating' }
JSONPathQuery >> valueFor: aNode in: anEvaluation [

	self nodesFor: aNode in: anEvaluation do: [ :node | ^ node value ].
	^ JSONPathNothing uniqueInstance
]
