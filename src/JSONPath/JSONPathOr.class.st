"
I hold when one of my conditions does: `@.a || @.b`.

	'$[?@ < 2 || @ > 8]' asJSONPath valuesIn: #( 1 5 9 ). ""#(1 9)""
"
Class {
	#name : 'JSONPathOr',
	#superclass : 'JSONPathCompoundCondition',
	#category : 'JSONPath-Filters',
	#package : 'JSONPath',
	#tag : 'Filters'
}

{ #category : 'evaluating' }
JSONPathOr >> holdsFor: aNode in: anEvaluation [

	^ conditions anySatisfy: [ :condition | condition holdsFor: aNode in: anEvaluation ]
]
