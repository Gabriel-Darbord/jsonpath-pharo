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
JSONPathComplianceCase >> detail [

	^ detail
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
			                   results with: (aDictionary at: 'results_paths') collect: [ :values :paths | { values. paths } ] ]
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
JSONPathComplianceCase >> outcomeOf: anError [

	(isInvalid and: [ anError class = JSONPathInvalidExpression ]) ifTrue: [ ^ #passed ].
	detail := anError description.
	^ #failed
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
		           do: [ :error | error return: (self outcomeOf: error) ]
]

{ #category : 'running' }
JSONPathComplianceCase >> runExpression [

	| path result |
	path := JSONPath parse: selector.
	isInvalid ifTrue: [
			detail := 'the invalid expression was accepted'.
			^ #failed ].
	result := {
		          (path valuesIn: document).
		          (path pathsIn: document) }.
	(acceptedResults includes: result) ifTrue: [ ^ #passed ].
	detail := 'got ' , result printString.
	^ #failed
]

{ #category : 'accessing' }
JSONPathComplianceCase >> selector [

	^ selector
]
