"
I am a list of changes to make to the matches of JSONPath expressions. I never change a document: I answer an edited one.

	| json edit |
	json := STONJSON fromString: '{""customers"": [{""email"": ""a@b.c""}, {""email"": ""d@e.f"", ""expired"": true}], ""note"": 1}'.
	edit := JSONPathEdit new
		        replace: '$.note' with: nil;
		        replace: '$.customers[0].email' using: [ :node | node value copyWithout: $@ ];
		        remove: '$.customers[?@.expired == true]';
		        yourself.
	STONJSON toString: (edit applyTo: json).

Each message that adds a change is one rule. The expression is a string or a JSONPath. A rule changes all its matches, and one that matches nothing changes nothing.

To see what will change before you use it, or to give the changes to another program, ask for a plan:

	(edit planFor: json) changes.
	(edit planFor: json) jsonPatch.

All the expressions are evaluated on the original document, so no rule sees what another one does, and their order does not change the result. Two rules cannot change the same location, and nothing can change both a location and one inside it: that signals JSONPathEditConflict.

I can be used for any number of documents.
"
Class {
	#name : 'JSONPathEdit',
	#superclass : 'Object',
	#instVars : [
		'rules'
	],
	#category : 'JSONPath-Edits',
	#package : 'JSONPath',
	#tag : 'Edits'
}

{ #category : 'evaluating' }
JSONPathEdit >> applyTo: aValue [
	"Answer the edited document. The one given does not change, and shares with the answer the values that no rule changes."

	^ (self planFor: aValue) result
]

{ #category : 'initialization' }
JSONPathEdit >> initialize [

	super initialize.
	rules := OrderedCollection new
]

{ #category : 'evaluating' }
JSONPathEdit >> planFor: aValue [
	"Answer what the edit does to a document, without doing it. Signal a JSONPathEditError when it cannot be done."

	^ JSONPathEditPlanner planFor: aValue rules: rules
]

{ #category : 'adding' }
JSONPathEdit >> remove: aPathOrString [
	"Remove each match. The root cannot be removed."

	rules add: (JSONPathRemovalRule path: aPathOrString asJSONPath)
]

{ #category : 'adding' }
JSONPathEdit >> replace: aPathOrString using: aBlock [
	"Replace each match with what the block answers for its node. The block is evaluated once for each location, on the original document, and must not change it. It answers a JSON value."

	rules add: (JSONPathReplacementRule path: aPathOrString asJSONPath block: aBlock)
]

{ #category : 'adding' }
JSONPathEdit >> replace: aPathOrString with: aValue [
	"Replace each match with a JSON value. Each match gets its own copy of an object or array: STONJSON does not write a document that holds the same collection twice."

	self replace: aPathOrString using: [ :node | JSONPathNode separateCopyOf: aValue ]
]
