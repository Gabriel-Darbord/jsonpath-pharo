"
I hold when all my conditions do: `@.a && @.b`.

	'$[?@ > 1 && @ < 9]' asJSONPath valuesIn: #( 1 5 9 ). ""#(5)""
"
Class {
	#name : 'JSONPathAnd',
	#superclass : 'JSONPathCompoundCondition',
	#category : 'JSONPath-Filters',
	#package : 'JSONPath',
	#tag : 'Filters'
}

{ #category : 'evaluating' }
JSONPathAnd >> holdsFor: aNode in: anEvaluation [

	^ conditions allSatisfy: [ :condition | condition holdsFor: aNode in: anEvaluation ]
]
