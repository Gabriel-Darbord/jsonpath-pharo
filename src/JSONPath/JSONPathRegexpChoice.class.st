"
I match one of my nodes: `a|b`.

	(JSONPathRegexp parse: 'a|b') matches: 'b'. ""true""
"
Class {
	#name : 'JSONPathRegexpChoice',
	#superclass : 'JSONPathRegexpCompound',
	#category : 'JSONPath-Regexps',
	#package : 'JSONPath',
	#tag : 'Regexps'
}

{ #category : 'matching' }
JSONPathRegexpChoice >> enter: anExpansion before: anAgenda [

	nodes do: [ :node | anExpansion add: node before: anAgenda ]
]

{ #category : 'testing' }
JSONPathRegexpChoice >> matchesEmpty [

	^ nodes anySatisfy: [ :node | node matchesEmpty ]
]
