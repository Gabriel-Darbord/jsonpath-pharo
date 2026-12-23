"
I am one case of the JSONPath compliance test suite, and once run, its outcome:

- #passed: the library gave a result the suite accepts, or rejected as invalid an expression the suite says is invalid.
- #failed: anything else, an unexpected error included. My detail then says what happened.
"
Class {
	#name : 'JSONPathComplianceCase',
	#superclass : 'Object',
	#instVars : [
		'name',
		'selector',
		'document',
		'acceptedResults',
		'isInvalid',
		'outcome',
		'detail'
	],
	#category : 'JSONPath-Tests-Compliance',
	#package : 'JSONPath-Tests',
	#tag : 'Compliance'
}

{ #category : 'instance creation' }
JSONPathComplianceCase class >> fromJSON: aDictionary [

	^ self new initializeFromJSON: aDictionary
]

{ #category : 'accessing' }
JSONPathComplianceCase >> acceptedPaths [
	"Answer each list of paths that the suite accepts."

	^ acceptedResults collect: [ :result | result second ]
]

{ #category : 'accessing' }
JSONPathComplianceCase >> detail [

	^ detail
]

{ #category : 'accessing' }
JSONPathComplianceCase >> document [

	^ document
]

{ #category : 'running' }
JSONPathComplianceCase >> failWith: aString [

	detail := aString.
	^ #failed
]

{ #category : 'initialization' }
JSONPathComplianceCase >> initializeFromJSON: aDictionary [
	"A case has one result, or several when the order of the members of an object leaves a choice. Each comes with the paths that go with it."

	name := aDictionary at: 'name'.
	selector := aDictionary at: 'selector'.
	isInvalid := aDictionary at: 'invalid_selector' ifAbsent: [ false ].
	isInvalid ifTrue: [ ^ self ].
	document := aDictionary at: 'document'.
	acceptedResults := aDictionary
		                   at: 'results'
		                   ifPresent: [ :results |
				                   results with: (aDictionary at: 'results_paths') collect: [ :values :paths |
						                   {
							                   values.
							                   paths } ] ]
		                   ifAbsent: [
				                   { {
					                   (aDictionary at: 'result').
					                   (aDictionary at: 'result_paths') } } ]
]

{ #category : 'testing' }
JSONPathComplianceCase >> isInvalid [

	^ isInvalid
]

{ #category : 'accessing' }
JSONPathComplianceCase >> name [

	^ name
]

{ #category : 'accessing' }
JSONPathComplianceCase >> outcome [

	^ outcome
]

{ #category : 'running' }
JSONPathComplianceCase >> outcomeOfRejection: anError [
	"The library says that the expression is invalid."

	isInvalid ifTrue: [ ^ #passed ].
	^ self failWith: anError description
]

{ #category : 'printing' }
JSONPathComplianceCase >> printOn: aStream [

	aStream
		print: outcome;
		nextPutAll: ' ';
		nextPutAll: name;
		nextPutAll: ' ';
		print: selector.
	detail ifNotNil: [
			aStream
				nextPutAll: ': ';
				nextPutAll: detail ]
]

{ #category : 'running' }
JSONPathComplianceCase >> run [

	outcome := [ self runExpression ]
		           on: Error
		           do: [ :error | error return: (self failWith: error description) ]
]

{ #category : 'running' }
JSONPathComplianceCase >> runExpression [

	| path result |
	path := [ JSONPath parse: selector ]
		        on: JSONPathInvalidExpression
		        do: [ :error | ^ self outcomeOfRejection: error ].
	isInvalid ifTrue: [ ^ self failWith: 'the invalid expression was accepted' ].
	result := {
		          (path valuesIn: document).
		          (path pathsIn: document) }.
	(acceptedResults includes: result) ifTrue: [ ^ #passed ].
	^ self failWith: 'got ' , result printString
]

{ #category : 'accessing' }
JSONPathComplianceCase >> selector [

	^ selector
]
