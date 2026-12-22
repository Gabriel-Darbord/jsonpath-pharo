"
I give the children of an object or an array that have children themselves, one at a time.

I do not look at all of them before I give the first one, as the first match can be long before the end of a large object or array. My subclasses say how: an array and an object are not read in the same way.

	(JSONPathStructuredChildren of: (JSONPathNode root: #( 1 #( 2 ) ))) next. ""a JSONPathNode($[1] -> #(2))""
"
Class {
	#name : 'JSONPathStructuredChildren',
	#superclass : 'Object',
	#instVars : [
		'node',
		'position',
		'count'
	],
	#category : 'JSONPath-Core',
	#package : 'JSONPath',
	#tag : 'Core'
}

{ #category : 'testing' }
JSONPathStructuredChildren class >> isAbstract [

	^ self == JSONPathStructuredChildren
]

{ #category : 'instance creation' }
JSONPathStructuredChildren class >> of: aNode [

	| class |
	class := aNode isObject
		         ifTrue: [ JSONPathStructuredMembers ]
		         ifFalse: [ JSONPathStructuredElements ].
	^ class new initializeNode: aNode
]

{ #category : 'initialization' }
JSONPathStructuredChildren >> initialize [

	super initialize.
	position := 0
]

{ #category : 'initialization' }
JSONPathStructuredChildren >> initializeNode: aNode [

	node := aNode.
	count := node value size
]

{ #category : 'accessing' }
JSONPathStructuredChildren >> next [
	"Answer nil when there is none left."

	^ self subclassResponsibility
]
