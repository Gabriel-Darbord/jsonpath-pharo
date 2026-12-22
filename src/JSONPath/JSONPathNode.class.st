"
I am a value together with its place in the JSON it comes from: what RFC 9535 calls a node.

I know my parent and my key in it, a member name or an index counted from 0, and write my normalized path from them only when asked. The root has neither.

I am also the only one to look at what kind of value the JSON parser gave. Anything that is neither a dictionary nor a sequenceable collection, strings included, has no children.
"
Class {
	#name : 'JSONPathNode',
	#superclass : 'Object',
	#instVars : [
		'value',
		'parent',
		'key'
	],
	#category : 'JSONPath',
	#package : 'JSONPath'
}

{ #category : 'instance creation' }
JSONPathNode class >> root: aValue [

	^ self value: aValue parent: nil key: nil
]

{ #category : 'instance creation' }
JSONPathNode class >> value: aValue parent: aNode key: aNameOrIndex [

	^ self new initializeValue: aValue parent: aNode key: aNameOrIndex
]

{ #category : 'private' }
JSONPathNode >> childValue: aValue key: aNameOrIndex [

	^ self class value: aValue parent: self key: aNameOrIndex
]

{ #category : 'enumerating' }
JSONPathNode >> childrenDo: aBlock [

	self isObject ifTrue: [
		^ value keysAndValuesDo: [ :name :member | aBlock value: (self childValue: member key: name) ] ].
	0 to: self elementCount - 1 do: [ :index | aBlock value: (self elementAt: index) ]
]

{ #category : 'accessing' }
JSONPathNode >> elementAt: anIndex [
	"The index counts from 0 and is within bounds."

	^ self childValue: (value at: anIndex + 1) key: anIndex
]

{ #category : 'accessing' }
JSONPathNode >> elementCount [
	"Answer 0 for a value that is not an array: it has no element to select."

	^ self isArray
		  ifTrue: [ value size ]
		  ifFalse: [ 0 ]
]

{ #category : 'initialization' }
JSONPathNode >> initializeValue: aValue parent: aNode key: aNameOrIndex [

	value := aValue.
	parent := aNode.
	key := aNameOrIndex
]

{ #category : 'testing' }
JSONPathNode >> isArray [

	^ value isCollection and: [ value isSequenceable and: [ value isString not ] ]
]

{ #category : 'testing' }
JSONPathNode >> isObject [

	^ value isDictionary
]

{ #category : 'accessing' }
JSONPathNode >> memberAt: aName ifPresent: aBlock [
	"A member set to null is present, with nil as its value."

	self isObject ifFalse: [ ^ self ].
	value at: aName ifPresent: [ :member | aBlock value: (self childValue: member key: aName) ]
]

{ #category : 'accessing' }
JSONPathNode >> path [
	"Answer the normalized path of RFC 9535, section 2.7."

	^ String streamContents: [ :stream | self writePathOn: stream ]
]

{ #category : 'printing' }
JSONPathNode >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(.
	self writePathOn: aStream.
	aStream
		nextPutAll: ' -> ';
		print: value;
		nextPut: $)
]

{ #category : 'accessing' }
JSONPathNode >> value [

	^ value
]

{ #category : 'enumerating' }
JSONPathNode >> withDescendantsDo: aBlock [
	"Visit a node before its children, and the elements of an array in their order."

	aBlock value: self.
	self childrenDo: [ :child | child withDescendantsDo: aBlock ]
]

{ #category : 'writing' }
JSONPathNode >> writeNameCharacter: aCharacter on: aStream [

	| codePoint escape |
	codePoint := aCharacter codePoint.
	escape := #( 8 9 10 12 13 39 92 ) indexOf: codePoint.
	escape > 0 ifTrue: [
			^ aStream
				  nextPut: $\;
				  nextPut: ('btnfr''\' at: escape) ].
	codePoint >= 16r20 ifTrue: [ ^ aStream nextPut: aCharacter ].
	aStream
		nextPutAll: '\u';
		nextPutAll: (codePoint printStringBase: 16 length: 4 padded: true) asLowercase
]

{ #category : 'writing' }
JSONPathNode >> writePathOn: aStream [

	parent ifNil: [ ^ aStream nextPut: $$ ].
	parent writePathOn: aStream.
	aStream nextPut: $[.
	key isString
		ifTrue: [
				aStream nextPut: $'.
				key do: [ :character | self writeNameCharacter: character on: aStream ].
				aStream nextPut: $' ]
		ifFalse: [ aStream print: key ].
	aStream nextPut: $]
]
