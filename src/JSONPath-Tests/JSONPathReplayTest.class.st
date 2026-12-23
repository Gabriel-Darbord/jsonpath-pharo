"
I check that JSONPathReplay writes what replay/replay.py reads. That program checks the edits themselves.
"
Class {
	#name : 'JSONPathReplayTest',
	#superclass : 'TestCase',
	#category : 'JSONPath-Tests-Edits',
	#package : 'JSONPath-Tests',
	#tag : 'Edits'
}

{ #category : 'private' }
JSONPathReplayTest >> resultsOf: aString [
	"Answer the results of one case, one for each reader."

	^ (String streamContents: [ :stream | JSONPathReplay new runCases: aString on: stream ]) lines collect: [ :line |
		  STONJSON fromString: line ]
]

{ #category : 'tests' }
JSONPathReplayTest >> testEdit [

	| results |
	results := self resultsOf:
		           '[{"id": "one", "document": {"a": [1, 2, 3]}, "rules": [{"op": "remove", "path": "$.a[0]"}, {"op": "replace", "path": "$.a[1]", "value": null}, {"op": "replace", "path": "$.a[2]"}]}]'.
	self assert: (results collect: [ :result | result at: 'reader' ]) equals: #( 'default' 'ordered' 'symbols' ).
	results do: [ :result |
			self assert: (result at: 'outcome') equals: 'result'.
			self assert: (result at: 'original').
			self assert: (result at: 'evaluations') equals: 1.
			self assert: (result at: 'matches') equals: #( #( '$[''a''][0]' ) #( '$[''a''][1]' ) #( '$[''a''][2]' ) ).
			self assert: (result at: 'preview') size equals: 3.
			self
				assert: (STONJSON fromString: (result at: 'result'))
				equals: (STONJSON fromString: '{"a": [null, {"path": "$[''a''][2]", "old": 3}]}').
			self
				assert: ((STONJSON fromString: (result at: 'patch')) collect: [ :operation | operation at: 'path' ])
				equals: #( '/a/2' '/a/1' '/a/0' ) ]
]

{ #category : 'tests' }
JSONPathReplayTest >> testRefusedEdits [

	#( '[{"op": "remove", "path": "$["}]' 'invalid' '[{"op": "remove", "path": "$"}]' 'root' '[{"op": "remove", "path": "$[0]"}, {"op": "replace", "path": "$[0]"}]'
	   'conflict' ) pairsDo: [ :rules :outcome |
			(self resultsOf: ('[{"id": "one", "document": [1], "rules": {1}}]' copyReplaceAll: '{1}' with: rules)) do: [ :result |
					self assert: (result at: 'outcome') equals: outcome.
					self assert: (result at: 'evaluations') equals: 0.
					self assert: (result at: 'original') ] ]
]
