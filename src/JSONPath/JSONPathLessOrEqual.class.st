"
I hold when my left value comes before my right one, or equals it: `@.a <= 1`. The parser swaps the values for `>=`.

Two values without an order can still be equal: `null <= null` holds, and so does a comparison of two missing values.

	'$[?@ <= 2]' asJSONPath valuesIn: #( 1 2 3 ). ""#(1 2)""
"
Class {
	#name : 'JSONPathLessOrEqual',
	#superclass : 'JSONPathComparison',
	#category : 'JSONPath-Filters',
	#package : 'JSONPath',
	#tag : 'Filters'
}

{ #category : 'comparing' }
JSONPathLessOrEqual >> compare: aValue with: anotherValue [

	^ (self does: aValue precede: anotherValue) or: [ self does: aValue equal: anotherValue ]
]
