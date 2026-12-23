"
I am one rule of a JSONPathEdit: an expression, and what to do with each of its matches. My subclasses say what.

	JSONPathRemovalRule path: '$.a' asJSONPath
"
Class {
	#name : 'JSONPathEditRule',
	#superclass : 'Object',
	#instVars : [
		'path'
	],
	#category : 'JSONPath-Edits',
	#package : 'JSONPath',
	#tag : 'Edits'
}

{ #category : 'testing' }
JSONPathEditRule class >> isAbstract [

	^ self == JSONPathEditRule
]

{ #category : 'instance creation' }
JSONPathEditRule class >> path: aJSONPath [

	^ self new initializePath: aJSONPath
]

{ #category : 'evaluating' }
JSONPathEditRule >> changeFor: aNode [
	"Answer the JSONPathChange to make at the location of the node."

	^ self subclassResponsibility
]

{ #category : 'evaluating' }
JSONPathEditRule >> checkTarget: aNode [
	"Signal a JSONPathEditError when I cannot change the location of the node, whatever the other rules do."

	
]

{ #category : 'initialization' }
JSONPathEditRule >> initializePath: aJSONPath [

	path := aJSONPath
]

{ #category : 'accessing' }
JSONPathEditRule >> path [

	^ path
]
