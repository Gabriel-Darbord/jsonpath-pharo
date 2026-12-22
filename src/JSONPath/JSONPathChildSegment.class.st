"
I apply my selectors to the nodes I am given: `.name` or `[...]`.
"
Class {
	#name : 'JSONPathChildSegment',
	#superclass : 'JSONPathSegment',
	#category : 'JSONPath-Segments',
	#package : 'JSONPath',
	#tag : 'Segments'
}

{ #category : 'evaluating' }
JSONPathChildSegment >> visit: aNode do: aBlock [

	aBlock value: aNode
]
