"
I am a value together with its place in the JSON it comes from: what RFC 9535 calls a node. A JSONPath gives me for each match.

	| json node |
	json := STONJSON fromString: '{""books"": [{""title"": ""Emma""}]}'.
	node := '$..title' asJSONPath firstNodeIn: json ifNone: [ nil ].
	node value. ""'Emma'""
	node path. ""'$[''books''][0][''title'']'""

My path is the normalized path of RFC 9535, section 2.7: a JSONPath expression that selects me and nothing else.

I know my parent and my key in it, a member name or an index counted from 0, and write my path from them only when asked. The root has neither.

My class is the only one to look at what kind of value the JSON parser gave. Anything that is neither a dictionary nor a sequenceable collection, strings included, has no children.
"
Class {
	#name : 'JSONPathNode',
	#superclass : 'Object',
	#instVars : [
		'value',
		'parent',
		'key'
	],
	#category : 'JSONPath-Core',
	#package : 'JSONPath',
	#tag : 'Core'
}

{ #category : 'editing' }
JSONPathNode class >> editableCopyOf: aCollection [
	"Answer a copy of an object or array that can hold any value at each place, with names that nothing else holds. An Array and an OrderedCollection keep their class. Another array becomes an Array: an Interval or a ByteArray cannot hold a string, and a SortedCollection would move it."

	(self isObject: aCollection) ifTrue: [ ^ self editableCopyOfObject: aCollection ].
	^ ({
		   Array.
		   OrderedCollection } includes: aCollection class)
		  ifTrue: [ aCollection copy ]
		  ifFalse: [ Array withAll: aCollection ]
]

{ #category : 'editing' }
JSONPathNode class >> editableCopyOfObject: aDictionary [
	"A copy of a dictionary holds the same names. Changing a name in place would then break both."

	| copy |
	copy := aDictionary copy.
	copy removeAll.
	aDictionary keysAndValuesDo: [ :key :member | copy at: (self separateName: key of: aDictionary) put: member ].
	^ copy
]

{ #category : 'testing' }
JSONPathNode class >> isArray: aValue [

	^ aValue isCollection and: [ aValue isSequenceable and: [ aValue isString not ] ]
]

{ #category : 'testing' }
JSONPathNode class >> isObject: aValue [

	^ aValue isDictionary
]

{ #category : 'testing' }
JSONPathNode class >> isStructured: aValue [
	"Whether it can have children."

	^ aValue isCollection and: [ (self isArray: aValue) or: [ self isObject: aValue ] ]
]

{ #category : 'instance creation' }
JSONPathNode class >> root: aValue [

	^ self value: aValue parent: nil key: nil
]

{ #category : 'editing' }
JSONPathNode class >> separateCopyOf: aValue [
	"Answer the same JSON value, in objects, arrays and strings that nothing else holds."

	| copy pending |
	copy := self separateShallowCopyOf: aValue.
	(self isStructured: copy) ifFalse: [ ^ copy ].
	pending := OrderedCollection with: copy.
	[ pending isEmpty ] whileFalse: [
			| each |
			each := pending removeLast.
			each keysAndValuesDo: [ :key :child |
					child isCollection ifTrue: [
							| childCopy |
							childCopy := self separateShallowCopyOf: child.
							each at: key put: childCopy.
							(self isStructured: childCopy) ifTrue: [ pending addLast: childCopy ] ] ] ].
	^ copy
]

{ #category : 'editing' }
JSONPathNode class >> separateName: aName of: aDictionary [
	"Answer a copy of the name of a member. A symbol is its own copy, and cannot change. A string stays the same one in a dictionary that compares its keys by identity: the copy would be another member."

	| copy |
	copy := aName copy.
	^ (copy == aName or: [ aDictionary includesKey: copy ])
		  ifTrue: [ copy ]
		  ifFalse: [ aName ]
]

{ #category : 'editing' }
JSONPathNode class >> separateShallowCopyOf: aValue [

	(self isStructured: aValue) ifTrue: [ ^ self editableCopyOf: aValue ].
	^ aValue isString
		  ifTrue: [ aValue copy ]
		  ifFalse: [ aValue ]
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

	self isObject ifTrue: [ ^ value keysAndValuesDo: [ :name :member | aBlock value: (self childValue: member key: name) ] ].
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

	^ self class isArray: value
]

{ #category : 'testing' }
JSONPathNode >> isObject [

	^ self class isObject: value
]

{ #category : 'private' }
JSONPathNode >> isRoot [

	^ parent isNil
]

{ #category : 'testing' }
JSONPathNode >> isStructured [

	^ self class isStructured: value
]

{ #category : 'private' }
JSONPathNode >> keepKey [
	"Copy my name, as the document holds it and can change it. Answer my key, which must not leave the library: key answers a copy."

	parent isObject ifTrue: [ key := self class separateName: key of: parent value ].
	^ key
]

{ #category : 'accessing' }
JSONPathNode >> key [
	"Answer my place in my parent: a member name, or an index counted from 0. The root has none. A name is a new string, as the document or the expression holds the other one."

	^ key isString
		  ifTrue: [ key asString copy ]
		  ifFalse: [ key ]
]

{ #category : 'accessing' }
JSONPathNode >> memberAt: aName ifPresent: aBlock [
	"A member set to null is present, with nil as its value."

	self isObject ifFalse: [ ^ self ].
	value at: aName ifPresent: [ :member | aBlock value: (self childValue: member key: aName) ]
]

{ #category : 'private' }
JSONPathNode >> nodesBelowRoot [
	"Answer the nodes on the way from the root to me, without the root."

	| nodes node |
	nodes := OrderedCollection new.
	node := self.
	[ node isRoot ] whileFalse: [
			nodes addLast: node.
			node := node parent ].
	^ nodes reversed
]

{ #category : 'private' }
JSONPathNode >> parent [

	^ parent
]

{ #category : 'accessing' }
JSONPathNode >> path [
	"Answer the normalized path of RFC 9535, section 2.7."

	^ String streamContents: [ :stream | self writePathOn: stream ]
]

{ #category : 'accessing' }
JSONPathNode >> pointer [
	"Answer the JSON Pointer of RFC 6901: '/books/0/title'. It is empty for the root."

	^ String streamContents: [ :stream |
			  self nodesBelowRoot do: [ :each |
					  stream
						  nextPut: $/;
						  nextPutAll: each pointerToken ] ]
]

{ #category : 'private' }
JSONPathNode >> pointerToken [
	"RFC 6901, section 3: a slash separates the keys, so one in a name is written ~1, and the tilde ~0. The order matters, as ~1 has a tilde."

	^ (key asString copyReplaceAll: '~' with: '~0') copyReplaceAll: '/' with: '~1'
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
JSONPathNode >> structuredMembersFrom: aPosition to: anotherPosition [
	"Answer the members of an object that have children themselves, among the ones between two positions, counted from 1. Do not look at the members after them."

	| members position |
	members := OrderedCollection new.
	position := 0.
	value keysAndValuesDo: [ :name :member |
			position := position + 1.
			(position >= aPosition and: [ self class isStructured: member ]) ifTrue: [
				members addLast: (self childValue: member key: name) ].
			position >= anotherPosition ifTrue: [ ^ members ] ].
	^ members
]

{ #category : 'evaluating' }
JSONPathNode >> value [

	^ value
]

{ #category : 'enumerating' }
JSONPathNode >> withStructuredDescendantsDo: aBlock [
	"Visit a node before its children, and the elements of an array in their order. Leave out the values without children, as nothing can be selected from them.

	The nodes on the way down are in a collection. A recursion would keep some contexts for each of them, which costs much more in a deep value."

	| pending |
	self isStructured ifFalse: [ ^ self ].
	aBlock value: self.
	pending := OrderedCollection with: (JSONPathStructuredChildren of: self).
	[ pending isEmpty ] whileFalse: [
			pending last next ifNil: [ pending removeLast ] ifNotNil: [ :child |
					aBlock value: child.
					pending addLast: (JSONPathStructuredChildren of: child) ] ]
]

{ #category : 'writing' }
JSONPathNode >> writeKeyOn: aStream [

	aStream nextPut: $[.
	key isString
		ifTrue: [
				aStream nextPut: $'.
				key do: [ :character | self writeNameCharacter: character on: aStream ].
				aStream nextPut: $' ]
		ifFalse: [ aStream print: key ].
	aStream nextPut: $]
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

	aStream nextPut: $$.
	self nodesBelowRoot do: [ :each | each writeKeyOn: aStream ]
]
