"
I am what a JSONPathEdit does to one document, worked out but not done yet.

	| plan |
	plan := JSONPathEdit new
		        remove: '$[?@ > 1]';
		        planFor: #( 1 2 3 ).
	plan changes. ""what will change, with the paths in the original document""
	plan result. ""#(1)""
	plan jsonPatch. ""the same changes, for another program""

I am made for the document as it was then, and for no other. The expressions and the blocks of the edit are not evaluated again, and I kept a copy of each object and array I have to change. So changing one of these in place later does not change what I answer.

I answer a new document each time, with a new copy of each new value. It shares with the original one the values that no change touches. When nothing changes, it is the original one.
"
Class {
	#name : 'JSONPathEditPlan',
	#superclass : 'Object',
	#instVars : [
		'root',
		'branches',
		'changes'
	],
	#category : 'JSONPath-Edits',
	#package : 'JSONPath',
	#tag : 'Edits'
}

{ #category : 'instance creation' }
JSONPathEditPlan class >> root: aLocation branches: aCollection changes: anArray [
	"The branches are the locations that hold others, each one after the one it is in."

	^ self new initializeRoot: aLocation branches: aCollection changes: anArray
]

{ #category : 'accessing' }
JSONPathEditPlan >> changes [
	"Answer a JSONPathChange for each location that changes: rule after rule, each one in the order of its matches."

	^ changes
]

{ #category : 'testing' }
JSONPathEditPlan >> hasChanges [

	^ changes isNotEmpty
]

{ #category : 'initialization' }
JSONPathEditPlan >> initializeRoot: aLocation branches: aCollection changes: anArray [

	root := aLocation.
	branches := aCollection.
	changes := anArray
]

{ #category : 'converting' }
JSONPathEditPlan >> jsonPatch [
	"Answer the changes as a JSON Patch, RFC 6902: an Array of dictionaries that a JSON writer can write. It is for the original document.

	The operations are done one after the other, and removing an element moves the ones after it. So an array is changed from its end to its start: each index is still the original one when its turn comes."

	| pending |
	pending := OrderedCollection with: root.
	^ Array new: changes size streamContents: [ :stream |
			  [ pending isEmpty ] whileFalse: [
					  | location |
					  location := pending removeLast.
					  location change ifNotNil: [ :change | stream nextPut: change asPatchOperation ].
					  location childrenFromLastToFirst reverseDo: [ :each | pending addLast: each ] ] ]
]

{ #category : 'printing' }
JSONPathEditPlan >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: changes size;
		space;
		nextPutAll: ('change' asPluralBasedOn: changes size);
		nextPut: $)
]

{ #category : 'evaluating' }
JSONPathEditPlan >> result [
	"Answer the edited document. Each object or array that holds others is made after them."

	| results |
	results := IdentityDictionary new: branches size.
	branches reverseDo: [ :each | results at: each put: (each editedContentsIn: results) ].
	^ root resultIn: results
]
