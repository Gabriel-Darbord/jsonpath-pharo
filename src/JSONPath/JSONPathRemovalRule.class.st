"
I remove each match of my expression. I refuse the root, as no JSON document would be left.

	JSONPathRemovalRule path: '$.a' asJSONPath
"
Class {
	#name : 'JSONPathRemovalRule',
	#superclass : 'JSONPathEditRule',
	#category : 'JSONPath-Edits',
	#package : 'JSONPath',
	#tag : 'Edits'
}

{ #category : 'evaluating' }
JSONPathRemovalRule >> changeFor: aNode [

	^ JSONPathRemoval node: aNode
]

{ #category : 'evaluating' }
JSONPathRemovalRule >> checkTarget: aNode [

	aNode isRoot ifTrue: [ JSONPathRootRemoval signal: 'The root of a document cannot be removed' ]
]
