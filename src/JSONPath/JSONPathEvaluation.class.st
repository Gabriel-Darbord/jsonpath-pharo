"
I am one evaluation of an expression on one value. I hold what its filters share while it runs, so that the expression itself never changes:

- the root, where the absolute queries of a filter start;
- the nodes these queries select. They are the same for each value the filter tests, so I look for them once;
- the regular expressions, by pattern. A pattern can come from the JSON.
"
Class {
	#name : 'JSONPathEvaluation',
	#superclass : 'Object',
	#instVars : [
		'root',
		'nodesByQuery',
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
	nodesByQuery := IdentityDictionary new.
	regexps := Dictionary new
]

{ #category : 'accessing' }
JSONPathEvaluation >> nodesOf: aQuery from: aBlock [
	"The block answers the nodes. It is evaluated the first time only."

	^ nodesByQuery at: aQuery ifAbsentPut: aBlock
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
JSONPathEvaluation >> root [

	^ root
]
