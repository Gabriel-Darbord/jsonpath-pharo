"
I am signaled for an edit whose changes exclude each other: two rules change the same location, or one location to change is inside another one.

	[ '$..a' asJSONPath removeIn: (Dictionary with: 'a' -> (Dictionary with: 'a' -> 1)) ]
		on: JSONPathEditConflict
		do: [ :error | error paths ] ""#('$[''a'']' '$[''a''][''a'']')""

I know every location in a conflict, each one once. A location comes after the ones it is inside.
"
Class {
	#name : 'JSONPathEditConflict',
	#superclass : 'JSONPathEditError',
	#instVars : [
		'nodes'
	],
	#category : 'JSONPath-Errors',
	#package : 'JSONPath',
	#tag : 'Errors'
}

{ #category : 'signaling' }
JSONPathEditConflict class >> signalForNodes: aCollection [

	^ self new
		  initializeNodes: aCollection;
		  signal
]

{ #category : 'initialization' }
JSONPathEditConflict >> initializeNodes: aCollection [

	nodes := aCollection
]

{ #category : 'accessing' }
JSONPathEditConflict >> messageText [
	"There can be many locations, and very long paths. The message shows the start."

	^ String streamContents: [ :stream |
			  | shown |
			  shown := nodes first: (nodes size min: 5).
			  stream nextPutAll: 'Changes in conflict at '.
			  shown do: [ :node | stream nextPutAll: (node path contractTo: 100) ] separatedBy: [ stream nextPutAll: ', ' ].
			  nodes size > shown size ifTrue: [
					  stream
						  nextPutAll: ' and ';
						  print: nodes size - shown size;
						  nextPutAll: ' more' ] ]
]

{ #category : 'accessing' }
JSONPathEditConflict >> nodes [
	"Answer a node for each location in a conflict."

	^ nodes
]

{ #category : 'accessing' }
JSONPathEditConflict >> paths [
	"Answer the normalized path of each location in a conflict."

	^ nodes collect: [ :node | node path ]
]
