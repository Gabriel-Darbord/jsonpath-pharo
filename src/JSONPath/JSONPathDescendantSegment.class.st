"
I apply my selectors to the node I am given and to all its descendants: `..name` or `..[...]`.

	'$..[0]' asJSONPath valuesIn: #( #( 1 2 ) 3 ). ""#(#(1 2) 1)""
"
Class {
	#name : 'JSONPathDescendantSegment',
	#superclass : 'JSONPathSegment',
	#category : 'JSONPath-Segments',
	#package : 'JSONPath',
	#tag : 'Segments'
}

{ #category : 'evaluating' }
JSONPathDescendantSegment >> selectFrom: aNode in: anEvaluation do: aBlock [

	aNode withStructuredDescendantsDo: [ :each | self applySelectorsTo: each in: anEvaluation do: aBlock ]
]
