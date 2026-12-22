"
I am a regular expression as RFC 9485 defines it, an I-Regexp. It is a small language, with Unicode categories, that means the same everywhere. I am not Pharo's String>>#asRegex, nor PCRE: `^`, `$` and `\d` for example have no special meaning or are not allowed.

	(JSONPathRegexp parse: '[A-Z]\p{L}*') matches: 'Émile'. ""false""
	(JSONPathRegexp parse: '\p{Lu}\p{L}*') matches: 'Émile'. ""true""
	(JSONPathRegexp parse: '19[0-9]{2}') isFoundIn: 'May 1974'. ""true""

I check the whole expression: JSONPathRegexp class>>#parse: signals JSONPathInvalidExpression for one that is not an I-Regexp. The functions `match` and `search` of a filter do not hold then. Parse the expression with me to know why.

I read a string once, from left to right, and never go back in it. I follow all the ways to match at the same time: a JSONPathRegexpState is what is left to match on each of them. An expression such as `(a*)*b`, which takes other engines a time exponential in the size of the string, is not a problem.

I build the states as strings need them, and keep them for the next strings, up to a limit. Two processes cannot share me for that reason.
"
Class {
	#name : 'JSONPathRegexp',
	#superclass : 'Object',
	#instVars : [
		'tree',
		'matchStart',
		'searchStart',
		'agendas',
		'states',
		'weight'
	],
	#category : 'JSONPath-Regexps',
	#package : 'JSONPath',
	#tag : 'Regexps'
}

{ #category : 'accessing' }
JSONPathRegexp class >> maximumWeight [
	"How much to keep, counted in states and in what they hold. It is a few megabytes at most."

	^ 50000
]

{ #category : 'instance creation' }
JSONPathRegexp class >> parse: aString [

	^ self new initializeTree: (JSONPathRegexpParser on: aString) parse
]

{ #category : 'private' }
JSONPathRegexp >> agendaWith: aNode before: anAgenda [
	"Answer the same agenda for the same arguments, so that agendas can be compared by identity."

	| agenda |
	agenda := JSONPathRegexpAgenda first: aNode rest: anAgenda.
	^ agendas like: agenda ifAbsent: [
			  weight := weight + 1.
			  agendas add: agenda ]
]

{ #category : 'private' }
JSONPathRegexp >> forgetStates [
	"An agenda can still be reached from the state being used. Without its expansion, it does not lead to all the others."

	agendas ifNotNil: [ agendas do: [ :agenda | agenda forgetExpansion ] ].
	agendas := Set new.
	states := Set new.
	matchStart := searchStart := nil.
	weight := 0
]

{ #category : 'initialization' }
JSONPathRegexp >> initialize [

	super initialize.
	self forgetStates
]

{ #category : 'initialization' }
JSONPathRegexp >> initializeTree: aNode [

	tree := aNode
]

{ #category : 'matching' }
JSONPathRegexp >> isFoundIn: aString [
	"Whether some part of the string matches, the empty one included."

	| state |
	state := self searchStart.
	^ state isFinal or: [
			  aString anySatisfy: [ :character |
					  state := state after: character.
					  state isFinal ] ]
]

{ #category : 'private' }
JSONPathRegexp >> matchStart [

	^ matchStart ifNil: [ matchStart := self stateWith: { (self agendaWith: tree before: nil) } ]
]

{ #category : 'matching' }
JSONPathRegexp >> matches: aString [
	"Whether the whole string matches. A dead state stays dead, so there is no need to read the rest."

	| state |
	state := self matchStart.
	^ (aString allSatisfy: [ :character |
			   state := state after: character.
			   state isDead not ]) and: [ state isFinal ]
]

{ #category : 'private' }
JSONPathRegexp >> searchStart [
	"A search is a match that can skip any characters first."

	^ searchStart ifNil: [
			  | skip |
			  skip := JSONPathRegexpRepetition of: JSONPathRegexpCharacters all from: 0 to: nil.
			  searchStart := self stateWith: { (self agendaWith: skip before: (self agendaWith: tree before: nil)) } ]
]

{ #category : 'private' }
JSONPathRegexp >> stateWith: someAgendas [
	"Answer the same state for the same agendas. Too many states are forgotten together: the one being used goes on with new ones."

	| state |
	weight > self class maximumWeight ifTrue: [ self forgetStates ].
	state := JSONPathRegexpState on: self startingWith: someAgendas.
	weight := weight + 1 + state size.
	^ states like: state ifAbsent: [ states add: state ]
]
