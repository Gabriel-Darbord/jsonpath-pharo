"
I give the children of an object or an array that have children themselves, one at a time.

I look at an element of an array only when it is asked for, as the first match can be long before the end of a large array.
"
Class {
	#name : 'JSONPathStructuredChildren',
	#superclass : 'Object',
	#instVars : [
		'node',
		'members',
		'position',
		'count'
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
	node isObject
		ifTrue: [
				members := node structuredMembers.
				count := members size ]
		ifFalse: [ count := node elementCount ]
]

{ #category : 'accessing' }
JSONPathStructuredChildren >> next [
	"Answer nil when there is none left."

	[ position < count ] whileTrue: [
			position := position + 1.
			members ifNotNil: [ ^ members at: position ].
			(JSONPathNode isStructured: (node value at: position)) ifTrue: [ ^ node elementAt: position - 1 ] ].
	^ nil
]
