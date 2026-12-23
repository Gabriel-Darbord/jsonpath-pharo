"
I make the JSONPathEditPlan of some rules for one document:

1. I evaluate the expression of each rule, and put its matches in a tree of JSONPathEditLocation. A location that a rule matches twice is there once.
2. I look for the locations that cannot all be changed, and signal JSONPathEditConflict when there are some.
3. I copy the objects and arrays to change, then ask each rule for its changes. Only here do the blocks of the user run.

	JSONPathEditPlanner planFor: #( 1 2 ) rules: { (JSONPathRemovalRule path: '$[0]' asJSONPath) }

I never walk the tree with a recursion, as a document can be very deep.
"
Class {
	#name : 'JSONPathEditPlanner',
	#superclass : 'Object',
	#instVars : [
		'document',
		'root',
		'locations',
		'claims'
	],
	#category : 'JSONPath-Edits',
	#package : 'JSONPath',
	#tag : 'Edits'
}

{ #category : 'instance creation' }
JSONPathEditPlanner class >> planFor: aValue rules: aCollection [

	^ (self new initializeDocument: aValue) planForRules: aCollection
]

{ #category : 'private' }
JSONPathEditPlanner >> checkConflicts [

	| conflicts |
	locations do: [ :each | each findCover ].
	conflicts := locations select: [ :each | each isInConflict ].
	conflicts ifNotEmpty: [ JSONPathEditConflict signalForNodes: (conflicts collect: [ :each | each node ] as: Array) ]
]

{ #category : 'private' }
JSONPathEditPlanner >> claimMatchesOf: aRule [
	"The matches of one expression share the nodes above them. Keeping the location of these nodes spares the walk to the root for each match, which is long in a deep document."

	| known |
	known := IdentityDictionary new.
	aRule path nodesIn: document do: [ :node |
			| location |
			aRule checkTarget: node.
			location := node isRoot
				            ifTrue: [ root ]
				            ifFalse: [ self locationOf: node in: (self locationOf: node parent known: known) ].
			(location claimFor: aRule) ifTrue: [ claims addLast: location ] ]
]

{ #category : 'initialization' }
JSONPathEditPlanner >> initializeDocument: aValue [

	document := aValue.
	root := JSONPathEditLocation node: (JSONPathNode root: aValue) parent: nil.
	locations := OrderedCollection with: root.
	claims := OrderedCollection new
]

{ #category : 'private' }
JSONPathEditPlanner >> locationOf: aNode in: aLocation [
	"A location is always added after the one it is in."

	^ aLocation childAt: aNode keyInDocument ifAbsentPut: [ locations addLast: (JSONPathEditLocation node: aNode parent: aLocation) ]
]

{ #category : 'private' }
JSONPathEditPlanner >> locationOf: aNode known: anIdentityDictionary [

	| missing node location |
	missing := OrderedCollection new.
	node := aNode.
	[ node isRoot or: [ anIdentityDictionary includesKey: node ] ] whileFalse: [
			missing addLast: node.
			node := node parent ].
	location := anIdentityDictionary at: node ifAbsent: [ root ].
	missing reverseDo: [ :each |
			location := self locationOf: each in: location.
			anIdentityDictionary at: each put: location ].
	^ location
]

{ #category : 'evaluating' }
JSONPathEditPlanner >> planForRules: aCollection [

	| branches |
	aCollection do: [ :rule | self claimMatchesOf: rule ].
	self checkConflicts.
	branches := locations select: [ :each | each hasChildren ].
	branches do: [ :each | each keepContents ].
	^ JSONPathEditPlan root: root branches: branches changes: (claims collect: [ :each | each makeChange ] as: Array)
]
