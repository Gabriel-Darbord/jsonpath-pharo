"
I am what is left to match on one of the ways to match a regular expression: a node, then another agenda, or nil when nothing is left after the node.

There is only one of me for a node and a rest, see JSONPathRegexp>>#agendaWith:before:. I keep my expansion, which all the states that come to me share.

After the first character of `abc`, my node is `b`, and my rest is the agenda whose node is `c`.
"
Class {
	#name : 'JSONPathRegexpAgenda',
	#superclass : 'Object',
	#instVars : [
		'first',
		'rest',
		'expansion'
	],
	#category : 'JSONPath-Regexps',
	#package : 'JSONPath',
	#tag : 'Regexps'
}

{ #category : 'instance creation' }
JSONPathRegexpAgenda class >> first: aNode rest: anAgenda [

	^ self new initializeFirst: aNode rest: anAgenda
]

{ #category : 'comparing' }
JSONPathRegexpAgenda >> = anObject [

	^ self == anObject or: [ self species = anObject species and: [ rest == anObject rest and: [ first = anObject first ] ] ]
]

{ #category : 'accessing' }
JSONPathRegexpAgenda >> expansionIn: aRegexp [

	^ expansion ifNil: [ expansion := JSONPathRegexpExpansion of: self in: aRegexp ]
]

{ #category : 'accessing' }
JSONPathRegexpAgenda >> first [

	^ first
]

{ #category : 'initialization' }
JSONPathRegexpAgenda >> forgetExpansion [

	expansion := nil
]

{ #category : 'comparing' }
JSONPathRegexpAgenda >> hash [

	^ first hash bitXor: rest identityHash
]

{ #category : 'initialization' }
JSONPathRegexpAgenda >> initializeFirst: aNode rest: anAgenda [

	first := aNode.
	rest := anAgenda
]

{ #category : 'accessing' }
JSONPathRegexpAgenda >> rest [

	^ rest
]
