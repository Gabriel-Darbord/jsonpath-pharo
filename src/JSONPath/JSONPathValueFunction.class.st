"
I am `value`: the value of the node a query selects. When it selects none, or more than one, there is no value.
"
Class {
	#name : 'JSONPathValueFunction',
	#superclass : 'JSONPathFunction',
	#category : 'JSONPath-Functions',
	#package : 'JSONPath',
	#tag : 'Functions'
}

{ #category : 'accessing' }
JSONPathValueFunction class >> functionName [

	^ 'value'
]

{ #category : 'accessing' }
JSONPathValueFunction class >> parameterTypes [

	^ #( #nodes )
]

{ #category : 'accessing' }
JSONPathValueFunction class >> resultType [

	^ #value
]

{ #category : 'evaluating' }
JSONPathValueFunction >> valueFor: aNode in: anEvaluation [

	| found |
	arguments first nodesFor: aNode in: anEvaluation do: [ :node |
			found ifNotNil: [ ^ JSONPathNothing uniqueInstance ].
			found := node ].
	^ found
		  ifNil: [ JSONPathNothing uniqueInstance ]
		  ifNotNil: [ found value ]
]
