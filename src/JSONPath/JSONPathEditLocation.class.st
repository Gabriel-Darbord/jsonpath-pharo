"
I am a place in the document that a JSONPathEditPlan changes, or that holds such places. Together we are a tree with the shape of the document, without the parts where nothing changes.

A path leads to one location, whatever the number of nodes that have it. The document can hold the same Pharo collection in two places: these are two locations.

The rule that changes me claims me. The claims are in conflict when two rules claim me, or when I am claimed and am inside another claimed location.

	(JSONPathEditLocation node: (JSONPathNode root: #( 1 2 )) parent: nil) isClaimed. ""false""
"
Class {
	#name : 'JSONPathEditLocation',
	#superclass : 'Object',
	#instVars : [
		'node',
		'parent',
		'children',
		'rule',
		'isContested',
		'isCovered',
		'contents',
		'change'
	],
	#category : 'JSONPath-Edits',
	#package : 'JSONPath',
	#tag : 'Edits'
}

{ #category : 'instance creation' }
JSONPathEditLocation class >> node: aNode parent: aLocation [
	"The root has no parent."

	^ self new initializeNode: aNode parent: aLocation
]

{ #category : 'accessing' }
JSONPathEditLocation >> change [
	"Answer nil when I only hold other locations."

	^ change
]

{ #category : 'accessing' }
JSONPathEditLocation >> childAt: aNameOrIndex ifAbsentPut: aBlock [

	children ifNil: [ children := OrderedDictionary new: 1 ].
	^ children at: aNameOrIndex ifAbsentPut: aBlock
]

{ #category : 'enumerating' }
JSONPathEditLocation >> childrenAndPlacesDo: aBlock [
	"Give each child with its key in the Pharo collection, where the indices count from 1."

	self isArray ifFalse: [ ^ children keysAndValuesDo: [ :name :child | aBlock value: child value: name ] ].
	children keysAndValuesDo: [ :index :child | aBlock value: child value: index + 1 ]
]

{ #category : 'enumerating' }
JSONPathEditLocation >> childrenFromLastToFirst [
	"The elements of an array are from the highest index to the lowest. The members of an object are in the order they were found."

	self hasChildren ifFalse: [ ^ #(  ) ].
	self isArray ifFalse: [ ^ children values ].
	^ (children associations sorted: #key descending) collect: [ :each | each value ]
]

{ #category : 'claiming' }
JSONPathEditLocation >> claimFor: aRule [
	"Answer whether this is the first claim. A rule can match me several times."

	rule ifNil: [
			rule := aRule.
			^ true ].
	rule == aRule ifFalse: [ isContested := true ].
	^ false
]

{ #category : 'evaluating' }
JSONPathEditLocation >> editedContentsIn: aDictionary [
	"Answer a new object or array, with the values of my children. The removed ones are taken out all at once: taken out of an array one by one, each would move the rest of it."

	| edited nothing |
	edited := JSONPathNode editableCopyOf: contents.
	self childrenAndPlacesDo: [ :child :place | edited at: place put: (child resultIn: aDictionary) ].
	(children anySatisfy: [ :child | child isRemoved ]) ifFalse: [ ^ edited ].
	nothing := JSONPathNothing uniqueInstance.
	^ edited reject: [ :each | each == nothing ]
]

{ #category : 'claiming' }
JSONPathEditLocation >> findCover [
	"My parent must know it first."

	isCovered := parent isNotNil and: [ parent isClaimed or: [ parent isCovered ] ]
]

{ #category : 'testing' }
JSONPathEditLocation >> hasChildren [

	^ children isNotNil
]

{ #category : 'initialization' }
JSONPathEditLocation >> initialize [

	super initialize.
	isContested := false.
	isCovered := false
]

{ #category : 'initialization' }
JSONPathEditLocation >> initializeNode: aNode parent: aLocation [

	node := aNode.
	parent := aLocation
]

{ #category : 'testing' }
JSONPathEditLocation >> isArray [

	^ JSONPathNode isArray: contents
]

{ #category : 'testing' }
JSONPathEditLocation >> isClaimed [

	^ rule isNotNil
]

{ #category : 'testing' }
JSONPathEditLocation >> isCovered [
	"Whether I am inside a claimed location. Known once I was sent findCover."

	^ isCovered
]

{ #category : 'testing' }
JSONPathEditLocation >> isInConflict [
	"Every location without children is claimed. So a claimed one with children has another claimed one inside it."

	^ self isClaimed and: [ isContested or: [ isCovered or: [ self hasChildren ] ] ]
]

{ #category : 'testing' }
JSONPathEditLocation >> isRemoved [

	^ change isNotNil and: [ change isRemoval ]
]

{ #category : 'evaluating' }
JSONPathEditLocation >> keepContents [
	"Copy the object or array I am, as the document can change before it is edited."

	contents := JSONPathNode editableCopyOf: node value
]

{ #category : 'evaluating' }
JSONPathEditLocation >> makeChange [

	change := rule changeFor: node.
	^ change
]

{ #category : 'accessing' }
JSONPathEditLocation >> node [
	"Answer the first node found with my path."

	^ node
]

{ #category : 'evaluating' }
JSONPathEditLocation >> resultIn: aDictionary [
	"Answer my value in the edited document, a JSONPathNothing when I am removed. The dictionary has the values of the locations that hold others."

	change ifNotNil: [ ^ change newValue ].
	^ aDictionary at: self ifAbsent: [ node value ]
]
