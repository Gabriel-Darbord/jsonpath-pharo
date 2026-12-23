"
I check the JSON Patch of an edit: its operations, their order and their pointers. I compare text, as another program gets text.

	self assert: [ :edit | edit remove: '$[0]' ] on: '[1]' writes: '[{""op"":""remove"",""path"":""/0""}]'

The folder replay of the repository has a program that applies such patches with another library.
"
Class {
	#name : 'JSONPathPatchTest',
	#superclass : 'TestCase',
	#category : 'JSONPath-Tests-Edits',
	#package : 'JSONPath-Tests',
	#tag : 'Edits'
}

{ #category : 'asserting' }
JSONPathPatchTest >> assert: aName isWritten: aString [
	"Check the last part of a pointer. The name can be a symbol, too."

	{
		aName.
		aName asSymbol } do: [ :key |
			| plan |
			plan := JSONPathEdit new
				        remove: '$[0].*';
				        planFor: { (Dictionary with: key -> 1) }.
			self assert: (plan jsonPatch first at: 'path') equals: ('/0/{1}' format: { aString }) ]
]

{ #category : 'asserting' }
JSONPathPatchTest >> assert: aBlock on: aString writes: aPatchString [
	"The block adds rules to an edit. Write the patch with both libraries."

	| edit plan |
	edit := JSONPathEdit new.
	aBlock value: edit.
	plan := edit planFor: (STONJSON fromString: aString).
	self assert: (STONJSON toString: plan jsonPatch) equals: aPatchString.
	self assert: (NeoJSONWriter toString: plan jsonPatch) equals: aPatchString
]

{ #category : 'tests' }
JSONPathPatchTest >> testArraysChangeFromTheirEnd [

	self
		assert: [ :edit | edit remove: '$[0, 2, 10, 1]' ]
		on: '[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10]'
		writes: '[{"op":"remove","path":"/10"},{"op":"remove","path":"/2"},{"op":"remove","path":"/1"},{"op":"remove","path":"/0"}]'.
	self
		assert: [ :edit |
				edit
					remove: '$[0]';
					replace: '$[1][1]' with: 'x';
					remove: '$[1][0]';
					replace: '$[2]' with: 'y' ]
		on: '[0, [1, 2], 3]'
		writes:
		'[{"op":"replace","path":"/2","value":"y"},{"op":"replace","path":"/1/1","value":"x"},{"op":"remove","path":"/1/0"},{"op":"remove","path":"/0"}]'
]

{ #category : 'tests' }
JSONPathPatchTest >> testOperations [

	self
		assert: [ :edit | edit replace: '$.a' with: #( 1 'x' ) ]
		on: '{"a": 1}'
		writes: '[{"op":"replace","path":"/a","value":[1,"x"]}]'.
	self assert: [ :edit | edit replace: '$.a' with: nil ] on: '{"a": 1}' writes: '[{"op":"replace","path":"/a","value":null}]'.
	self assert: [ :edit | edit remove: '$.a' ] on: '{"a": 1}' writes: '[{"op":"remove","path":"/a"}]'.
	self assert: [ :edit | edit remove: '$.b' ] on: '{"a": 1}' writes: '[]'
]

{ #category : 'tests' }
JSONPathPatchTest >> testPointers [

	#( #( '' '' ) #( 'a' 'a' ) #( '0' '0' ) #( '-' '-' ) #( 'a/b' 'a~1b' ) #( 'm~n' 'm~0n' ) #( '~1' '~01' ) #( '~/~' '~0~1~0' )
	   #( ' ' ' ' ) #( 'c%d' 'c%d' ) #( 'a''b"c\d' 'a''b"c\d' ) ) do: [ :each | self assert: each first isWritten: each second ].
	{
		(String with: Character tab with: Character null).
		(String with: (Character value: 16rE9) with: (Character value: 16r1D11E)) } do: [ :name | self assert: name isWritten: name ]
]

{ #category : 'tests' }
JSONPathPatchTest >> testPreviewKeepsTheOriginalPaths [

	| plan |
	plan := JSONPathEdit new
		        remove: '$[0, 1]';
		        planFor: #( 7 8 ).
	self assert: (plan changes collect: [ :each | each path ]) equals: #( '$[0]' '$[1]' ).
	self assert: (plan jsonPatch collect: [ :each | each at: 'path' ]) equals: #( '/1' '/0' )
]

{ #category : 'tests' }
JSONPathPatchTest >> testRoot [

	self assert: [ :edit | edit replace: '$' with: 1 ] on: '[]' writes: '[{"op":"replace","path":"","value":1}]'
]

{ #category : 'tests' }
JSONPathPatchTest >> testWriteControlCharacters [

	self assert: [ :edit | edit remove: '$["\"\n\\"]' ] on: '{"\"\n\\": 1}' writes: '[{"op":"remove","path":"/\"\n\\"}]'
]
