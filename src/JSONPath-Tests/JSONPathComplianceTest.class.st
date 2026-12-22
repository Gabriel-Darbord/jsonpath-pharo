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
JSONPathComplianceTest >> testEveryCasePasses [
	"The number of cases shows that the whole suite ran."

	self assertEmpty: (suite cases reject: [ :each | each outcome = #passed ]).
	self assert: suite printString equals: '753 cases: 753 passed, 0 failed'
]
