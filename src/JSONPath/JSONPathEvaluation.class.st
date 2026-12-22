"
I am one evaluation of an expression on one value. I hold what its filters share while it runs, so that the expression itself never changes:

- the root, where the absolute queries of a filter start;
- the results of the parts of a filter that are the same for each value it tests, see JSONPathFixedExpression;
- the regular expressions, by pattern. A pattern can come from the JSON.
"
Class {
	#name : 'JSONPathEvaluation',
	#superclass : 'Object',
	#instVars : [
		'root',
		'results',
		'regexps'
	],
	#category : 'JSONPath',
	#package : 'JSONPath'
}

{ #category : 'accessing' }
JSONPathEvaluation class >> maximumRegexps [
	"How many regular expressions to keep. The patterns can be as many as the values tested."

	^ 100
]

{ #category : 'instance creation' }
JSONPathEvaluation class >> on: aRootNode [

	^ self new initializeRoot: aRootNode
]

{ #category : 'initialization' }
JSONPathEvaluation >> initializeRoot: aNode [

	root := aNode.
	results := IdentityDictionary new.
	regexps := Dictionary new
]

{ #category : 'accessing' }
JSONPathEvaluation >> regexpFor: aString [
	"Answer nil when the string is not an I-Regexp."

	^ regexps at: aString ifAbsent: [
			  regexps size >= self class maximumRegexps ifTrue: [ regexps removeAll ].
			  regexps at: aString put: ([ JSONPathRegexp parse: aString ]
					   on: JSONPathInvalidExpression
					   do: [ :error | error return: nil ]) ]
]

{ #category : 'accessing' }
JSONPathEvaluation >> resultOf: anExpression from: aBlock [
	"The block answers the result. It is evaluated the first time only."

	^ results at: anExpression ifAbsentPut: aBlock
]

{ #category : 'accessing' }
JSONPathEvaluation >> root [

	^ root
]
