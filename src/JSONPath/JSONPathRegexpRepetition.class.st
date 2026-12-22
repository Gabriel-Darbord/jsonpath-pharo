"
I match my node several times, between a minimum and a maximum: `a*`, `a+`, `a?` or `a{2,5}`. The maximum is nil when there is none.

I match one time, then what a repetition with bounds one lower matches. So the bounds of an expression cost nothing until a string is long enough to reach them.

	(JSONPathRegexp parse: 'a{2,5}') matches: 'aaa'. ""true""
"
Class {
	#name : 'JSONPathRegexpRepetition',
	#superclass : 'JSONPathRegexpNode',
	#instVars : [
		'node',
		'minimum',
		'maximum'
	],
	#category : 'JSONPath-Regexps',
	#package : 'JSONPath',
	#tag : 'Regexps'
}

{ #category : 'instance creation' }
JSONPathRegexpRepetition class >> of: aNode from: aMinimum to: aMaximum [
	"A node that matches the empty string can do so as many times as the minimum asks for, so there is no minimum then."

	^ self new
		  initializeNode: aNode
		  minimum: (aNode matchesEmpty
				   ifTrue: [ 0 ]
				   ifFalse: [ aMinimum ])
		  maximum: aMaximum
]

{ #category : 'comparing' }
JSONPathRegexpRepetition >> = anObject [

	^ self species = anObject species and: [
		  node == anObject node and: [ minimum = anObject minimum and: [ maximum = anObject maximum ] ] ]
]

{ #category : 'matching' }
JSONPathRegexpRepetition >> enter: anExpansion before: anAgenda [
	"One more time without a character leads nowhere new. Ignoring it stops a repetition of a node that matches the empty string."

	| next |
	minimum = 0 ifTrue: [ anExpansion add: anAgenda ].
	maximum = 0 ifTrue: [ ^ self ].
	next := self oneLess.
	node matchesEmpty ifTrue: [ anExpansion ignore: next before: anAgenda ].
	anExpansion add: node before: (anExpansion agendaWith: next before: anAgenda)
]

{ #category : 'comparing' }
JSONPathRegexpRepetition >> hash [
	"The bounds are often equal, and would cancel each other without the multiplication."

	^ ((node hash bitXor: minimum hash) hashMultiply bitXor: maximum hash) hashMultiply
]

{ #category : 'initialization' }
JSONPathRegexpRepetition >> initializeNode: aNode minimum: aMinimum maximum: aMaximum [

	node := aNode.
	minimum := aMinimum.
	maximum := aMaximum
]

{ #category : 'testing' }
JSONPathRegexpRepetition >> matchesEmpty [

	^ minimum = 0
]

{ #category : 'accessing' }
JSONPathRegexpRepetition >> maximum [

	^ maximum
]

{ #category : 'accessing' }
JSONPathRegexpRepetition >> minimum [

	^ minimum
]

{ #category : 'accessing' }
JSONPathRegexpRepetition >> node [

	^ node
]

{ #category : 'matching' }
JSONPathRegexpRepetition >> oneLess [

	^ self class of: node from: (minimum - 1 max: 0) to: (maximum ifNotNil: [ maximum - 1 ])
]
