"
I am one change of a JSONPathEditPlan: what happens to one location of the document. My subclasses are the two operations.

	| change |
	change := (JSONPathEdit new
		           replace: '$.a' with: 2;
		           planFor: (Dictionary with: 'a' -> 1)) changes first.
	change operation. ""#replace""
	change path. ""'$[''a'']'""
	change oldValue. ""1""
	change newValue. ""2""

My path is the one in the original document, whatever the other changes do.
"
Class {
	#name : 'JSONPathChange',
	#superclass : 'Object',
	#instVars : [
		'node'
	],
	#category : 'JSONPath-Edits',
	#package : 'JSONPath',
	#tag : 'Edits'
}

{ #category : 'testing' }
JSONPathChange class >> isAbstract [

	^ self == JSONPathChange
]

{ #category : 'instance creation' }
JSONPathChange class >> node: aNode [

	^ self new initializeNode: aNode
]

{ #category : 'converting' }
JSONPathChange >> asPatchOperation [
	"Answer an operation of JSON Patch, RFC 6902, as a dictionary."

	^ OrderedDictionary new
		  at: 'op' put: self operation asString;
		  at: 'path' put: node pointer;
		  yourself
]

{ #category : 'initialization' }
JSONPathChange >> initializeNode: aNode [

	node := aNode
]

{ #category : 'testing' }
JSONPathChange >> isRemoval [

	^ false
]

{ #category : 'accessing' }
JSONPathChange >> newValue [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
JSONPathChange >> node [
	"Answer the match in the original document."

	^ node
]

{ #category : 'accessing' }
JSONPathChange >> oldValue [

	^ node value
]

{ #category : 'accessing' }
JSONPathChange >> operation [
	"Answer the name of the operation: #replace or #remove."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
JSONPathChange >> path [
	"Answer the normalized path in the original document."

	^ node path
]

{ #category : 'printing' }
JSONPathChange >> printOn: aStream [

	aStream
		nextPutAll: self operation;
		space;
		nextPutAll: self path;
		nextPutAll: ': ';
		print: self oldValue
]
