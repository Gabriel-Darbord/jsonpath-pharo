"
I match my nodes one after the other: `abc`. I can have none, and then match the empty string.
"
Class {
	#name : 'JSONPathRegexpSequence',
	#superclass : 'JSONPathRegexpNode',
	#instVars : [
		'nodes'
	],
	#category : 'JSONPath-Regexps',
	#package : 'JSONPath',
	#tag : 'Regexps'
}

{ #category : 'instance creation' }
JSONPathRegexpSequence class >> of: aCollection [

	^ self new initializeNodes: aCollection
]

{ #category : 'matching' }
JSONPathRegexpSequence >> enter: anExpansion before: anAgenda [

	anExpansion add: (nodes reverse inject: anAgenda into: [ :agenda :node | anExpansion agendaWith: node before: agenda ])
]

{ #category : 'initialization' }
JSONPathRegexpSequence >> initializeNodes: aCollection [

	nodes := aCollection
]

{ #category : 'testing' }
JSONPathRegexpSequence >> matchesEmpty [

	^ nodes allSatisfy: [ :node | node matchesEmpty ]
]
