"
I match my nodes one after the other: `abc`. I can have none, and then match the empty string.

	(JSONPathRegexp parse: 'abc') matches: 'abc'. ""true""
"
Class {
	#name : 'JSONPathRegexpSequence',
	#superclass : 'JSONPathRegexpCompound',
	#category : 'JSONPath-Regexps',
	#package : 'JSONPath',
	#tag : 'Regexps'
}

{ #category : 'matching' }
JSONPathRegexpSequence >> enter: anExpansion before: anAgenda [

	anExpansion add: (nodes reverse inject: anAgenda into: [ :agenda :node | anExpansion agendaWith: node before: agenda ])
]

{ #category : 'testing' }
JSONPathRegexpSequence >> matchesEmpty [

	^ nodes allSatisfy: [ :node | node matchesEmpty ]
]
