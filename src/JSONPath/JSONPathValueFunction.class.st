"
I am `value`: the value of the node a query selects. When it selects none, or more than one, there is no value.

	'$[?value(@.*) == 7]' asJSONPath valuesIn: #( #( 7 ) #( 7 8 ) ). ""#(#(7))""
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

	| nothing value |
	nothing := JSONPathNothing uniqueInstance.
	value := nothing.
	arguments first nodesFor: aNode in: anEvaluation do: [ :node |
			value == nothing ifFalse: [ ^ nothing ].
			value := node value ].
	^ value
]
