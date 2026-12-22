"
I apply my selectors to the node I am given: `.name` or `[...]`.

	'$[0, 2]' asJSONPath valuesIn: #( 7 8 9 ). ""#(7 9)""
"
Class {
	#name : 'JSONPathChildSegment',
	#superclass : 'JSONPathSegment',
	#category : 'JSONPath-Segments',
	#package : 'JSONPath',
	#tag : 'Segments'
}

{ #category : 'testing' }
JSONPathChildSegment >> isSingular [

	^ selectors size = 1 and: [ selectors first isSingular ]
]

{ #category : 'evaluating' }
JSONPathChildSegment >> selectFrom: aNode in: anEvaluation do: aBlock [

	self applySelectorsTo: aNode in: anEvaluation do: aBlock
]
