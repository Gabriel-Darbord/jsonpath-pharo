"
I am a query in a filter that starts from the root of the JSON: `$.limit`. I select the same nodes whatever the node the filter tests.
"
Class {
	#name : 'JSONPathAbsoluteQuery',
	#superclass : 'JSONPathQuery',
	#category : 'JSONPath-Filters',
	#package : 'JSONPath',
	#tag : 'Filters'
}

{ #category : 'testing' }
JSONPathAbsoluteQuery >> hasOnlyFixedParts [

	^ true
]

{ #category : 'evaluating' }
JSONPathAbsoluteQuery >> nodesFor: aNode in: anEvaluation do: aBlock [

	super nodesFor: anEvaluation root in: anEvaluation do: aBlock
]
