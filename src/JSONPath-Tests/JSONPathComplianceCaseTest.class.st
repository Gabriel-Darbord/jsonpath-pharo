"
I check that the outcome of a compliance case can be trusted, on cases made to fail.
"
Class {
	#name : 'JSONPathComplianceCaseTest',
	#superclass : 'TestCase',
	#category : 'JSONPath-Tests-Compliance',
	#package : 'JSONPath-Tests',
	#tag : 'Compliance'
}

{ #category : 'asserting' }
JSONPathComplianceCaseTest >> assert: aString hasOutcome: aSymbol [

	| case |
	case := JSONPathComplianceCase fromJSON: (STONJSON fromString: aString).
	case run.
	self assert: case outcome equals: aSymbol.
	self assert: case detail isNotNil equals: aSymbol = #failed
]

{ #category : 'tests' }
JSONPathComplianceCaseTest >> testAnyListedResultPasses [

	self
		assert:
			'{"name": "", "selector": "$[0]", "document": [1], "results": [[2], [1]], "results_paths": [["$[1]"], ["$[0]"]]}'
		hasOutcome: #passed.
	self
		assert:
			'{"name": "", "selector": "$[0]", "document": [1], "results": [[2], [1]], "results_paths": [["$[0]"], ["$[1]"]]}'
		hasOutcome: #failed
]

{ #category : 'tests' }
JSONPathComplianceCaseTest >> testFilterIsNotSupported [

	self
		assert: '{"name": "", "selector": "$[?@]", "document": [1], "result": [1], "result_paths": ["$[0]"]}'
		hasOutcome: #notSupported.
	self assert: '{"name": "", "selector": "$[?]", "invalid_selector": true}' hasOutcome: #notSupported
]

{ #category : 'tests' }
JSONPathComplianceCaseTest >> testInvalidExpression [

	self assert: '{"name": "", "selector": "$[", "invalid_selector": true}' hasOutcome: #passed.
	self assert: '{"name": "", "selector": "$", "invalid_selector": true}' hasOutcome: #failed.
	self
		assert: '{"name": "", "selector": "$[", "document": 1, "result": [], "result_paths": []}'
		hasOutcome: #failed
]

{ #category : 'tests' }
JSONPathComplianceCaseTest >> testValuesAndPathsMustBothMatch [

	self
		assert: '{"name": "", "selector": "$[*]", "document": [1, 1], "result": [1, 1], "result_paths": ["$[0]", "$[1]"]}'
		hasOutcome: #passed.
	self
		assert: '{"name": "", "selector": "$[*]", "document": [1, 1], "result": [1], "result_paths": ["$[0]", "$[1]"]}'
		hasOutcome: #failed.
	self
		assert: '{"name": "", "selector": "$[*]", "document": [1, 1], "result": [1, 1], "result_paths": ["$[1]", "$[0]"]}'
		hasOutcome: #failed
]
