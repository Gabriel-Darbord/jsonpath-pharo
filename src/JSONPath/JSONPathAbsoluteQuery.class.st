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

{ #category : 'evaluating' }
JSONPathAbsoluteQuery >> nodesFor: aNode in: anEvaluation do: aBlock [

	| nodes |
	nodes := anEvaluation nodesOf: self from: [
			         Array streamContents: [ :stream |
					         super nodesFor: anEvaluation root in: anEvaluation do: [ :node | stream nextPut: node ] ] ].
	nodes do: aBlock
]
