"
I give the children of an object or an array that have children themselves, one at a time.

I make the node of an element only when it is asked for, as the first match can be long before the end of a large array.
"
Class {
	#name : 'JSONPathStructuredChildren',
	#superclass : 'Object',
	#instVars : [
		'node',
		'members',
		'position'
	],
	#category : 'JSONPath',
	#package : 'JSONPath'
}

{ #category : 'instance creation' }
JSONPathStructuredChildren class >> of: aNode [

	^ self new initializeNode: aNode
]

{ #category : 'initialization' }
JSONPathStructuredChildren >> initializeNode: aNode [

	node := aNode.
	position := 0.
	node isObject ifTrue: [ members := Array streamContents: [ :stream | node childrenDo: [ :child | stream nextPut: child ] ] ]
]

{ #category : 'accessing' }
JSONPathStructuredChildren >> next [
	"Answer nil when there is none left."

	^ members
		  ifNil: [ self nextElement ]
		  ifNotNil: [ self nextMember ]
]

{ #category : 'private' }
JSONPathStructuredChildren >> nextElement [

	[ position < node elementCount ] whileTrue: [
			position := position + 1.
			(JSONPathNode isStructured: (node value at: position)) ifTrue: [ ^ node elementAt: position - 1 ] ].
	^ nil
]

{ #category : 'private' }
JSONPathStructuredChildren >> nextMember [

	[ position < members size ] whileTrue: [
			position := position + 1.
			(members at: position) isStructured ifTrue: [ ^ members at: position ] ].
	^ nil
]
