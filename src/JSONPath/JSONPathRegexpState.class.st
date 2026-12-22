"
I am where the matching of a regular expression stands after some characters. I hold an agenda for each way to go on, and each of them starts with the characters it can take next. Two ways that have the same left to match are one.

I am final when one of the ways has nothing left to match, and dead when there is no way at all.

I remember the state that follows each character I met.

	((JSONPathRegexp parse: 'ab') matchStart after: $a) isFinal. ""false""
	((JSONPathRegexp parse: 'ab') matchStart after: $b) isDead. ""true""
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
JSONPathRegexpState class >> on: aRegexp startingWith: someAgendas [
	"An agenda is nil when nothing is left to match."

	^ self new initializeRegexp: aRegexp agendas: someAgendas
]

{ #category : 'comparing' }
JSONPathRegexpState >> = anObject [

	^ self species = anObject species and: [ isFinal = anObject isFinal and: [ agendas = anObject agendas ] ]
]

{ #category : 'accessing' }
JSONPathRegexpState >> after: aCharacter [

	^ successors at: aCharacter ifAbsentPut: [ self stateAfter: aCharacter codePoint ]
]

{ #category : 'accessing' }
JSONPathRegexpState >> agendas [

	^ agendas
]

{ #category : 'private' }
JSONPathRegexpState >> expand: anAgenda [
	"Hold what the agenda leads to."

	| expansion |
	anAgenda ifNil: [ ^ isFinal := true ].
	expansion := anAgenda expansionIn: regexp.
	agendas addAll: expansion agendas.
	isFinal := isFinal or: [ expansion isFinal ]
]

{ #category : 'comparing' }
JSONPathRegexpState >> hash [
	"The agendas are compared by identity, as there is only one for a node and a rest. Their own hashes would not do: the ones of `(a|b){9}` have the same rest, which would cancel out."

	^ agendas inject: agendas size into: [ :hash :agenda | hash bitXor: agenda identityHash ]
]

{ #category : 'initialization' }
JSONPathRegexpState >> initialize [

	super initialize.
	agendas := IdentitySet new.
	successors := Dictionary new.
	isFinal := false
]

{ #category : 'initialization' }
JSONPathRegexpState >> initializeRegexp: aRegexp agendas: someAgendas [

	regexp := aRegexp.
	someAgendas do: [ :agenda | self expand: agenda ]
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
	agendas select: [ :agenda | agenda first includes: aCodePoint ] thenDo: [ :agenda | rests add: agenda rest ].
	^ regexp stateWith: rests
]
