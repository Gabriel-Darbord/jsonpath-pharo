"
I hold the library to the JSONPath compliance test suite. See JSONPathComplianceSuite to run it by hand and look at each case.
"
Class {
	#name : 'JSONPathComplianceTest',
	#superclass : 'TestCase',
	#instVars : [
		'suite'
	],
	#category : 'JSONPath-Tests-Compliance',
	#package : 'JSONPath-Tests',
	#tag : 'Compliance'
}

{ #category : 'running' }
JSONPathComplianceTest >> setUp [

	super setUp.
	suite := JSONPathComplianceSuite run
]

{ #category : 'tests' }
JSONPathComplianceTest >> testCounts [
	"The suite is pinned, so are its counts. They change with what the library supports."

	self assert: suite printString equals: '753 cases: 339 passed, 0 failed, 414 not supported'
]

{ #category : 'tests' }
JSONPathComplianceTest >> testNoCaseFails [

	self assertEmpty: (suite casesWithOutcome: #failed)
]

{ #category : 'tests' }
JSONPathComplianceTest >> testOnlyFiltersAreNotSupported [
	"Else a case the library should handle could hide among the ones it does not support."

	self
		assertCollection: (suite casesWithOutcome: #notSupported)
		hasSameElements: (suite cases select: [ :each | each usesFilter ])
]
