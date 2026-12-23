"
I remove and replace the matches of each case of the JSONPath compliance test suite.

What to expect comes from the paths in the suite, never from the library: I walk the original document once, and write the path of each value on the way in my own code.

The folder replay of the repository has a stronger check, with another language and other libraries. This one needs only Pharo.
"
Class {
	#name : 'JSONPathEditComplianceTest',
	#superclass : 'TestCase',
	#instVars : [
		'suite',
		'nothing',
		'found'
	],
	#category : 'JSONPath-Tests-Compliance',
	#package : 'JSONPath-Tests',
	#tag : 'Compliance'
}

{ #category : 'asserting' }
JSONPathEditComplianceTest >> assert: aBlock changes: aCase at: paths with: newValueBlock [

	| before conflicts |
	before := STONJSON toString: aCase document.
	conflicts := paths select: [ :path |
		             paths anySatisfy: [ :other | (self is: path inside: other) or: [ self is: other inside: path ] ] ].
	conflicts
		ifEmpty: [
				found := 0.
				self assert: aBlock value equals: (self
						 edited: aCase document
						 at: '$'
						 changing: paths
						 with: newValueBlock).
				self assert: found equals: paths size ]
		ifNotEmpty: [
				self
					should: aBlock
					raise: JSONPathEditConflict
					withExceptionDo: [ :error | self assertCollection: error paths hasSameElements: conflicts ] ].
	self assert: (STONJSON toString: aCase document) equals: before
]

{ #category : 'private' }
JSONPathEditComplianceTest >> edited: aValue at: aPath changing: paths with: aBlock [
	"Walk the whole value, and look for the path of each value among the ones to change."

	| edited |
	(paths includes: aPath) ifTrue: [
			found := found + 1.
			^ aBlock cull: aPath cull: aValue ].
	aValue isDictionary ifTrue: [
			edited := Dictionary new.
			aValue keysAndValuesDo: [ :name :child |
					edited at: name put: (self
							 edited: child
							 at: ('{1}[''{2}'']' format: {
										  aPath.
										  (self escape: name) })
							 changing: paths
							 with: aBlock) ].
			^ edited reject: [ :child | child == nothing ] ].
	aValue isArray ifFalse: [ ^ aValue ].
	edited := aValue withIndexCollect: [ :child :index |
			          self
				          edited: child
				          at: ('{1}[{2}]' format: {
							           aPath.
							           (index - 1) })
				          changing: paths
				          with: aBlock ].
	^ edited reject: [ :child | child == nothing ]
]

{ #category : 'private' }
JSONPathEditComplianceTest >> escape: aName [

	| names |
	names := Dictionary newFromPairs: {
			         Character backspace.
			         'b'.
			         Character tab.
			         't'.
			         Character lf.
			         'n'.
			         Character newPage.
			         'f'.
			         Character cr.
			         'r'.
			         $'.
			         ''''.
			         $\.
			         '\' }.
	^ String streamContents: [ :stream |
			  aName do: [ :character |
					  names
						  at: character
						  ifPresent: [ :name |
								  stream
									  nextPut: $\;
									  nextPutAll: name ]
						  ifAbsent: [
								  character codePoint < 32
									  ifTrue: [
											  stream
												  nextPutAll: '\u';
												  nextPutAll: (character codePoint printPaddedWith: $0 to: 4 base: 16) asLowercase ]
									  ifFalse: [ stream nextPut: character ] ] ] ]
]

{ #category : 'private' }
JSONPathEditComplianceTest >> is: aPath inside: anotherPath [

	^ aPath size > anotherPath size and: [ (aPath beginsWith: anotherPath) and: [ (aPath at: anotherPath size + 1) = $[ ] ]
]

{ #category : 'running' }
JSONPathEditComplianceTest >> setUp [

	super setUp.
	suite := JSONPathComplianceSuite fromFile: JSONPathComplianceSuite file.
	nothing := Object new
]

{ #category : 'tests' }
JSONPathEditComplianceTest >> testInvalidExpressions [

	| cases |
	cases := suite cases select: [ :case | case isInvalid ].
	self assert: cases size equals: 270.
	cases do: [ :case |
			self should: [ JSONPathEdit new remove: case selector ] raise: JSONPathInvalidExpression.
			self should: [ JSONPathEdit new replace: case selector with: 1 ] raise: JSONPathInvalidExpression ]
]

{ #category : 'tests' }
JSONPathEditComplianceTest >> testRemove [

	self validCasesDo: [ :case :paths |
			| edit |
			edit := [ case selector asJSONPath removeIn: case document ].
			(paths includes: '$')
				ifTrue: [ self should: edit raise: JSONPathRootRemoval ]
				ifFalse: [
						self
							assert: edit
							changes: case
							at: paths
							with: [ nothing ] ] ]
]

{ #category : 'tests' }
JSONPathEditComplianceTest >> testReplace [

	self validCasesDo: [ :case :paths |
			self
				assert: [ case selector asJSONPath replaceIn: case document using: [ :node | node path -> node value ] ]
				changes: case
				at: paths
				with: [ :path :value | path -> value ] ]
]

{ #category : 'running' }
JSONPathEditComplianceTest >> validCasesDo: aBlock [
	"Give each case with the paths to change, each one once."

	| cases |
	cases := suite cases reject: [ :case | case isInvalid ].
	self assert: cases size equals: 483.
	cases do: [ :case |
			| paths |
			paths := case selector asJSONPath pathsIn: case document.
			self assert: (case acceptedPaths includes: paths).
			aBlock value: case value: paths asSet ]
]
