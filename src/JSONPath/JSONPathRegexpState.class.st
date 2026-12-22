"
I am where the matching of a regular expression stands after some characters. I hold an agenda for each way to go on, and each of them starts with the characters it can take next. Two ways that have the same left to match are one.

I am final when one of the ways has nothing left to match, and dead when there is no way at all.

I remember the state that follows each character I met.
"
Class {
	#name : 'JSONPathRegexpState',
	#superclass : 'Object',
	#instVars : [
		'regexp',
		'agendas',
		'isFinal',
		'successors'
	],
	#category : 'JSONPath-Regexps',
	#package : 'JSONPath',
	#tag : 'Regexps'
}

{ #category : 'instance creation' }
JSONPathRegexpState class >> on: aRegexp [

	^ self new initializeRegexp: aRegexp
]

{ #category : 'comparing' }
JSONPathRegexpState >> = anObject [

	^ self species = anObject species and: [ isFinal = anObject isFinal and: [ agendas = anObject agendas ] ]
]

{ #category : 'adding' }
JSONPathRegexpState >> add: anAgenda [

	| expansion |
	anAgenda ifNil: [ ^ isFinal := true ].
	expansion := anAgenda expansionIn: regexp.
	agendas addAll: expansion agendas.
	isFinal := isFinal or: [ expansion isFinal ]
]

{ #category : 'accessing' }
JSONPathRegexpState >> after: aCharacter [

	^ successors at: aCharacter ifAbsent: [ successors at: aCharacter put: (self stateAfter: aCharacter codePoint) ]
]

{ #category : 'accessing' }
JSONPathRegexpState >> agendas [

	^ agendas
]

{ #category : 'comparing' }
JSONPathRegexpState >> hash [
	"The agendas are compared by identity, as there is only one for a node and a rest. Their own hashes would not do: the ones of `(a|b){9}` have the same rest, which would cancel out."

	^ agendas inject: agendas size into: [ :hash :agenda | hash bitXor: agenda identityHash ]
]

{ #category : 'initialization' }
JSONPathRegexpState >> initializeRegexp: aRegexp [

	regexp := aRegexp.
	agendas := IdentitySet new.
	successors := Dictionary new.
	isFinal := false
]

{ #category : 'testing' }
JSONPathRegexpState >> isDead [

	^ isFinal not and: [ agendas isEmpty ]
]

{ #category : 'testing' }
JSONPathRegexpState >> isFinal [

	^ isFinal
]

{ #category : 'accessing' }
JSONPathRegexpState >> size [

	^ agendas size
]

{ #category : 'private' }
JSONPathRegexpState >> stateAfter: aCodePoint [

	| rests |
	rests := OrderedCollection new.
	agendas do: [ :agenda | (agenda first includes: aCodePoint) ifTrue: [ rests add: agenda rest ] ].
	^ regexp stateWith: rests
]
