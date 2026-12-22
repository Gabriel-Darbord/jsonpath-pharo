"
I give the members of an object that have children themselves.

	(JSONPathStructuredChildren of: (JSONPathNode root: (Dictionary with: 'a' -> #( 2 )))) next. ""a JSONPathNode($['a'] -> #(2))""

A dictionary gives its members one after the other, always from the first one, and cannot wait between two of them. So I read them in groups, and a group starts again from the first member. Each group ends four times further than the one before. The time to find a member then depends on its position and not on the size of the object, and reading all the members costs at most a few times more than reading them once.
"
Class {
	#name : 'JSONPathStructuredMembers',
	#superclass : 'JSONPathStructuredChildren',
	#instVars : [
		'group'
	],
	#category : 'JSONPath-Core',
	#package : 'JSONPath',
	#tag : 'Core'
}

{ #category : 'accessing' }
JSONPathStructuredMembers class >> firstGroupSize [
	"Most objects have fewer members, and are read once."

	^ 16
]

{ #category : 'initialization' }
JSONPathStructuredMembers >> initialize [

	super initialize.
	group := #(  )
]

{ #category : 'accessing' }
JSONPathStructuredMembers >> next [

	[ group isEmpty and: [ position < count ] ] whileTrue: [ self readGroup ].
	group isEmpty ifTrue: [ ^ nil ].
	^ group removeFirst
]

{ #category : 'private' }
JSONPathStructuredMembers >> readGroup [

	| end |
	end := position * 4 max: self class firstGroupSize.
	group := node structuredMembersFrom: position + 1 to: end.
	position := end
]
