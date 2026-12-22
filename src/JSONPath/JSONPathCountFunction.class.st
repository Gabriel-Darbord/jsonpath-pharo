"
I am `count`: how many nodes a query selects.

	'$[?count(@.*) == 2]' asJSONPath valuesIn: #( #( 7 ) #( 7 8 ) ). ""#(#(7 8))""
"
Class {
	#name : 'JSONPathCountFunction',
	#superclass : 'JSONPathFunction',
	#category : 'JSONPath-Functions',
	#package : 'JSONPath',
	#tag : 'Functions'
}

{ #category : 'accessing' }
JSONPathCountFunction class >> functionName [

	^ 'count'
]

{ #category : 'accessing' }
JSONPathCountFunction class >> parameterTypes [

	^ #( #nodes )
]

{ #category : 'accessing' }
JSONPathCountFunction class >> resultType [

	^ #value
]

{ #category : 'evaluating' }
JSONPathCountFunction >> valueFor: aNode in: anEvaluation [

	| count |
	count := 0.
	arguments first nodesFor: aNode in: anEvaluation do: [ :node | count := count + 1 ].
	^ count
]
