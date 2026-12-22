"
I am an array that counts how many times its elements are read. A test uses me as a JSON array, to check that an expression does no needless work.
"
Class {
	#name : 'JSONPathWatchedArray',
	#superclass : 'SequenceableCollection',
	#instVars : [
		'elements',
		'reads'
	],
	#category : 'JSONPath-Tests-Resources',
	#package : 'JSONPath-Tests',
	#tag : 'Resources'
}

{ #category : 'instance creation' }
JSONPathWatchedArray class >> on: anArray [

	^ self basicNew initializeElements: anArray
]

{ #category : 'accessing' }
JSONPathWatchedArray >> at: anIndex [

	reads := reads + 1.
	^ elements at: anIndex
]

{ #category : 'initialization' }
JSONPathWatchedArray >> initializeElements: anArray [

	elements := anArray.
	reads := 0
]

{ #category : 'accessing' }
JSONPathWatchedArray >> reads [

	^ reads
]

{ #category : 'accessing' }
JSONPathWatchedArray >> size [

	^ elements size
]
