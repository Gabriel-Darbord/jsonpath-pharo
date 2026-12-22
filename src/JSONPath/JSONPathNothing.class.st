"
I am the value of a query that selects no node, and of a function that has no result. I am not null, which is nil, and equal only myself.

RFC 9535 calls me Nothing. I stay inside filters: no match ever has me as its value.

A number has no members, so here both values are missing:

	'$[?@.a == @.b]' asJSONPath valuesIn: #( 7 ). ""#(7)""
"
Class {
	#name : 'JSONPathNothing',
	#superclass : 'Object',
	#classInstVars : [
		'uniqueInstance'
	],
	#category : 'JSONPath-Filters',
	#package : 'JSONPath',
	#tag : 'Filters'
}

{ #category : 'instance creation' }
JSONPathNothing class >> new [

	^ self error: 'There is only one of me: use #uniqueInstance'
]

{ #category : 'instance creation' }
JSONPathNothing class >> uniqueInstance [

	^ uniqueInstance ifNil: [ uniqueInstance := self basicNew initialize ]
]
