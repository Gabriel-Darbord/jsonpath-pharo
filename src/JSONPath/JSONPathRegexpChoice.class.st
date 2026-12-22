"
I match one of my nodes: `a|b`.
"
Class {
	#name : 'JSONPathRegexpChoice',
	#superclass : 'JSONPathRegexpNode',
	#instVars : [
		'nodes'
	],
	#category : 'JSONPath-Regexps',
	#package : 'JSONPath',
	#tag : 'Regexps'
}

{ #category : 'instance creation' }
JSONPathRegexpChoice class >> of: aCollection [

	^ self new initializeNodes: aCollection
]

{ #category : 'matching' }
JSONPathRegexpChoice >> enter: anExpansion before: anAgenda [

	nodes do: [ :node | anExpansion add: node before: anAgenda ]
]

{ #category : 'initialization' }
JSONPathRegexpChoice >> initializeNodes: aCollection [

	nodes := aCollection
]

{ #category : 'testing' }
JSONPathRegexpChoice >> matchesEmpty [

	^ nodes anySatisfy: [ :node | node matchesEmpty ]
]
