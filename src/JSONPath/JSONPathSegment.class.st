"
I am one step of a path. I take the nodes the previous step selected, and answer the ones my selectors select from them.

My subclasses say which nodes the selectors apply to.
"
Class {
	#name : 'JSONPathSegment',
	#superclass : 'Object',
	#instVars : [
		'selectors'
	],
	#category : 'JSONPath-Segments',
	#package : 'JSONPath',
	#tag : 'Segments'
}

{ #category : 'testing' }
JSONPathSegment class >> isAbstract [

	^ self == JSONPathSegment
]

{ #category : 'instance creation' }
JSONPathSegment class >> selectors: aCollection [

	^ self new initializeSelectors: aCollection
]

{ #category : 'initialization' }
JSONPathSegment >> initializeSelectors: aCollection [

	selectors := aCollection
]

{ #category : 'evaluating' }
JSONPathSegment >> selectFrom: nodes [

	^ Array streamContents: [ :stream |
			  nodes do: [ :node |
					  self visit: node do: [ :visited |
							  selectors do: [ :selector | selector selectFrom: visited do: [ :selected | stream nextPut: selected ] ] ] ] ]
]

{ #category : 'evaluating' }
JSONPathSegment >> visit: aNode do: aBlock [
	"Evaluate the block with each node to apply the selectors to."

	^ self subclassResponsibility
]
