"
I hold when my two values are equal: `@.a == 1`.
"
Class {
	#name : 'JSONPathEqual',
	#superclass : 'JSONPathComparison',
	#category : 'JSONPath-Filters',
	#package : 'JSONPath',
	#tag : 'Filters'
}

{ #category : 'comparing' }
JSONPathEqual >> compare: aValue with: anotherValue [

	^ self does: aValue equal: anotherValue
]
