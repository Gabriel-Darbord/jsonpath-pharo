"
I am one step of a path. I apply my selectors to a node the previous step selected, or to more: my subclasses say which.

This path has two steps:

	'$.a[0]' asJSONPath valuesIn: (Dictionary with: 'a' -> #( 7 8 )). ""#(7)""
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

{ #category : 'private' }
JSONPathSegment >> applySelectorsTo: aNode in: anEvaluation do: aBlock [

	selectors do: [ :selector | selector selectFrom: aNode in: anEvaluation do: aBlock ]
]

{ #category : 'initialization' }
JSONPathSegment >> initializeSelectors: aCollection [

	selectors := aCollection
]

{ #category : 'testing' }
JSONPathSegment >> isSingular [
	"Whether I select one node at most."

	^ false
]

{ #category : 'evaluating' }
JSONPathSegment >> selectFrom: aNode in: anEvaluation do: aBlock [
	"Evaluate the block with each node I select, in order."

	^ self subclassResponsibility
]
