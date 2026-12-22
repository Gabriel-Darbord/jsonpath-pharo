"
I am how an agenda can go on: the agendas it leads to without taking a character, each of which starts with the characters it can take next. I am final when the agenda can also stop there, with nothing left to match.

The start of `a*b` leads to two agendas: one takes an `a`, the other takes a `b`.
"
Class {
	#name : 'JSONPathRegexpExpansion',
	#superclass : 'Object',
	#instVars : [
		'regexp',
		'agendas',
		'visited',
		'isFinal'
	],
	#category : 'JSONPath-Regexps',
	#package : 'JSONPath',
	#tag : 'Regexps'
}

{ #category : 'instance creation' }
JSONPathRegexpExpansion class >> of: anAgenda in: aRegexp [

	^ self new initializeAgenda: anAgenda regexp: aRegexp
]

{ #category : 'adding' }
JSONPathRegexpExpansion >> add: anAgenda [
	"Go through the agenda until the characters it can take next."

	anAgenda ifNil: [ ^ isFinal := true ].
	(visited includes: anAgenda) ifTrue: [ ^ self ].
	visited add: anAgenda.
	anAgenda first enter: self before: anAgenda rest
]

{ #category : 'adding' }
JSONPathRegexpExpansion >> add: aNode before: anAgenda [

	self add: (self agendaWith: aNode before: anAgenda)
]

{ #category : 'adding' }
JSONPathRegexpExpansion >> addCharacters: aNode before: anAgenda [

	agendas add: (self agendaWith: aNode before: anAgenda)
]

{ #category : 'accessing' }
JSONPathRegexpExpansion >> agendaWith: aNode before: anAgenda [

	^ regexp agendaWith: aNode before: anAgenda
]

{ #category : 'accessing' }
JSONPathRegexpExpansion >> agendas [

	^ agendas
]

{ #category : 'adding' }
JSONPathRegexpExpansion >> ignore: aNode before: anAgenda [
	"What the agenda leads to is covered by another one."

	visited add: (self agendaWith: aNode before: anAgenda)
]

{ #category : 'initialization' }
JSONPathRegexpExpansion >> initialize [

	super initialize.
	agendas := OrderedCollection new.
	visited := Set new.
	isFinal := false
]

{ #category : 'initialization' }
JSONPathRegexpExpansion >> initializeAgenda: anAgenda regexp: aRegexp [
	"The agendas visited are of no use afterwards."

	regexp := aRegexp.
	self add: anAgenda.
	visited := nil
]

{ #category : 'testing' }
JSONPathRegexpExpansion >> isFinal [

	^ isFinal
]
