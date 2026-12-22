"
I am a part of a regular expression. I say what can be taken next when it is my turn to match.

	(JSONPathRegexpParser on: 'a*') parse matchesEmpty. ""true""
"
Class {
	#name : 'JSONPathRegexpNode',
	#superclass : 'Object',
	#category : 'JSONPath-Regexps',
	#package : 'JSONPath',
	#tag : 'Regexps'
}

{ #category : 'testing' }
JSONPathRegexpNode class >> isAbstract [

	^ self == JSONPathRegexpNode
]

{ #category : 'matching' }
JSONPathRegexpNode >> enter: anExpansion before: anAgenda [
	"Add to the expansion each way to match me and then the agenda."

	^ self subclassResponsibility
]

{ #category : 'testing' }
JSONPathRegexpNode >> matchesEmpty [
	"Whether I can match without a character."

	^ self subclassResponsibility
]
