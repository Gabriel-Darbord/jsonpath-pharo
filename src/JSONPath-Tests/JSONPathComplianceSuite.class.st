"
I run the cases of the JSONPath compliance test suite, https://github.com/jsonpath-standard/jsonpath-compliance-test-suite, against the library. The suite is the file compliance/cts.json of the repository, as published at commit 9c3681e.

	JSONPathComplianceSuite run

answers a suite that prints how many cases passed, failed or are not supported. Its cases give the outcome of each.
"
Class {
	#name : 'JSONPathComplianceSuite',
	#superclass : 'Object',
	#instVars : [
		'cases'
	],
	#category : 'JSONPath-Tests-Compliance',
	#package : 'JSONPath-Tests',
	#tag : 'Compliance'
}

{ #category : 'accessing' }
JSONPathComplianceSuite class >> file [

	| file |
	file := self repositoryDirectory / 'compliance' / 'cts.json'.
	file exists ifFalse: [ ^ self error: 'The compliance suite is not at ' , file fullName ].
	^ file
]

{ #category : 'instance creation' }
JSONPathComplianceSuite class >> fromFile: aFileReference [

	^ aFileReference readStreamDo: [ :stream | self new initializeFromJSON: (STONJSON fromStream: stream) ]
]

{ #category : 'accessing' }
JSONPathComplianceSuite class >> repositoryDirectory [
	"Loading keeps no file of the repository but the packages, so I look for the directory they come from: the clone when Iceberg has one, else the directory that Metacello loaded."

	| registration description |
	(IceRepository registeredRepositoryIncludingPackage: self package) ifNotNil: [ :repository |
		repository location ifNotNil: [ :directory | ^ directory ] ].
	registration := MetacelloProjectRegistration
		                registrationForClassNamed: 'BaselineOfJSONPath'
		                ifAbsent: [ ^ self error: 'JSONPath was not loaded with its baseline: where is its repository?' ].
	description := registration repositoryDescriptions first.
	(description beginsWith: 'tonel://') ifFalse: [ ^ self error: 'No directory in ' , description ].
	^ (description withoutPrefix: 'tonel://') asFileReference parent
]

{ #category : 'instance creation' }
JSONPathComplianceSuite class >> run [

	^ (self fromFile: self file) run
]

{ #category : 'accessing' }
JSONPathComplianceSuite >> cases [

	^ cases
]

{ #category : 'accessing' }
JSONPathComplianceSuite >> casesWithOutcome: aSymbol [

	^ cases select: [ :each | each outcome = aSymbol ]
]

{ #category : 'initialization' }
JSONPathComplianceSuite >> initializeFromJSON: aDictionary [

	cases := (aDictionary at: 'tests') collect: [ :each | JSONPathComplianceCase fromJSON: each ]
]

{ #category : 'printing' }
JSONPathComplianceSuite >> printOn: aStream [

	aStream nextPutAll: ('{1} cases: {2} passed, {3} failed, {4} not supported' format: {
				 cases size.
				 (self casesWithOutcome: #passed) size.
				 (self casesWithOutcome: #failed) size.
				 (self casesWithOutcome: #notSupported) size })
]

{ #category : 'running' }
JSONPathComplianceSuite >> run [

	cases do: [ :each | each run ]
]
