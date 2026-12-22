"
I hold when my left value comes before my right one: `@.a < 1`. The parser swaps the values for `>`.
"
Class {
	#name : 'JSONPathLess',
	#superclass : 'JSONPathComparison',
	#category : 'JSONPath-Filters',
	#package : 'JSONPath',
	#tag : 'Filters'
}

{ #category : 'comparing' }
JSONPathLess >> compare: aValue with: anotherValue [

	^ self does: aValue precede: anotherValue
]
