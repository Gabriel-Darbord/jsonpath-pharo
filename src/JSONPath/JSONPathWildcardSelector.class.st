"
I select every member of an object and every element of an array: `*`.

RFC 9535 leaves the order of members open. I follow the one of the dictionary.

	'$.*' asJSONPath valuesIn: #( 7 8 ). ""#(7 8)""
"
Class {
	#name : 'JSONPathWildcardSelector',
	#superclass : 'JSONPathSelector',
	#category : 'JSONPath-Selectors',
	#package : 'JSONPath',
	#tag : 'Selectors'
}

{ #category : 'evaluating' }
JSONPathWildcardSelector >> selectFrom: aNode in: anEvaluation do: aBlock [

	aNode childrenDo: aBlock
]
