"
I am a dictionary that counts how many of its members are read one after the other. A test uses me as a JSON object, to check that an expression does no needless work. JSONPathWatchedArray does the same for arrays.
"
Class {
	#name : 'JSONPathWatchedDictionary',
	#superclass : 'OrderedDictionary',
	#instVars : [
		'reads'
	],
	#category : 'JSONPath-Tests-Resources',
	#package : 'JSONPath-Tests',
	#tag : 'Resources'
}

{ #category : 'initialization' }
JSONPathWatchedDictionary >> initialize: aCapacity [

	super initialize: aCapacity.
	reads := 0
]

{ #category : 'enumerating' }
JSONPathWatchedDictionary >> keysAndValuesDo: aBlock [

	super keysAndValuesDo: [ :key :value |
			reads := reads + 1.
			aBlock value: key value: value ]
]

{ #category : 'accessing' }
JSONPathWatchedDictionary >> reads [

	^ reads
]
