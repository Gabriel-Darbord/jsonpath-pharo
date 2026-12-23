"
I replace each match of my expression with what my block answers for its node.

	JSONPathReplacementRule path: '$.a' asJSONPath block: [ :node | node value + 1 ]
"
Class {
	#name : 'JSONPathReplacementRule',
	#superclass : 'JSONPathEditRule',
	#instVars : [
		'block'
	],
	#category : 'JSONPath-Edits',
	#package : 'JSONPath',
	#tag : 'Edits'
}

{ #category : 'instance creation' }
JSONPathReplacementRule class >> path: aJSONPath block: aBlock [

	^ (self path: aJSONPath) initializeBlock: aBlock
]

{ #category : 'evaluating' }
JSONPathReplacementRule >> changeFor: aNode [

	^ JSONPathReplacement node: aNode newValue: (block value: aNode)
]

{ #category : 'initialization' }
JSONPathReplacementRule >> initializeBlock: aBlock [

	block := aBlock
]
