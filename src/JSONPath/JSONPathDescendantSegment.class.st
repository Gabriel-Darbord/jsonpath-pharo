"
I apply my selectors to the nodes I am given and to all their descendants: `..name` or `..[...]`.
"
Class {
	#name : 'JSONPathDescendantSegment',
	#superclass : 'JSONPathSegment',
	#category : 'JSONPath-Segments',
	#package : 'JSONPath',
	#tag : 'Segments'
}

{ #category : 'evaluating' }
JSONPathDescendantSegment >> visit: aNode do: aBlock [

	aNode withDescendantsDo: aBlock
]
