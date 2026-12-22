"
I am several nodes put together: `abc` or `a|b`. My subclasses say which of them have to match.

	(JSONPathRegexp parse: 'ab|c') matches: 'ab'. ""true""
"
Class {
	#name : 'JSONPathRegexpCompound',
	#superclass : 'JSONPathRegexpNode',
	#instVars : [
		'nodes'
	],
	#category : 'JSONPath-Regexps',
	#package : 'JSONPath',
	#tag : 'Regexps'
}

{ #category : 'testing' }
JSONPathRegexpCompound class >> isAbstract [

	^ self == JSONPathRegexpCompound
]

{ #category : 'instance creation' }
JSONPathRegexpCompound class >> of: aCollection [

	^ self new initializeNodes: aCollection
]

{ #category : 'initialization' }
JSONPathRegexpCompound >> initializeNodes: aCollection [

	nodes := aCollection
]
