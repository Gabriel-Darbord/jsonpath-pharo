"
I run the cases of the JSONPath compliance test suite, https://github.com/jsonpath-standard/jsonpath-compliance-test-suite, against the library. The suite is the file compliance/cts.json of the repository, as published at commit 9c3681e.

	JSONPathComplianceSuite run

answers a suite that prints how many cases passed and how many failed. Its cases give the outcome of each.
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

	^ JSONPathRepository fileAt: #( 'compliance' 'cts.json' )
]

{ #category : 'instance creation' }
JSONPathComplianceSuite class >> fromFile: aFileReference [

	^ aFileReference readStreamDo: [ :stream | self new initializeFromJSON: (STONJSON fromStream: stream) ]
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

	aStream nextPutAll: ('{1} cases: {2} passed, {3} failed' format: {
				 cases size.
				 (self casesWithOutcome: #passed) size.
				 (self casesWithOutcome: #failed) size })
]

{ #category : 'running' }
JSONPathComplianceSuite >> run [

	cases do: [ :each | each run ]
]
