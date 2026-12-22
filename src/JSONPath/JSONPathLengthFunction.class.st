"
I am `length`: the number of characters of a string, of elements of an array or of members of an object. Any other value, and a missing one, has no length.

	'$[?length(@) == 2]' asJSONPath valuesIn: #( 'ab' #( 7 8 ) 2 ). ""#('ab' #(7 8))""
"
Class {
	#name : 'JSONPathLengthFunction',
	#superclass : 'JSONPathFunction',
	#category : 'JSONPath-Functions',
	#package : 'JSONPath',
	#tag : 'Functions'
}

{ #category : 'accessing' }
JSONPathLengthFunction class >> functionName [

	^ 'length'
]

{ #category : 'accessing' }
JSONPathLengthFunction class >> parameterTypes [

	^ #( #value )
]

{ #category : 'accessing' }
JSONPathLengthFunction class >> resultType [

	^ #value
]

{ #category : 'evaluating' }
JSONPathLengthFunction >> valueFor: aNode in: anEvaluation [

	| value |
	value := arguments first valueFor: aNode in: anEvaluation.
	^ (value isString or: [ JSONPathNode isStructured: value ])
		  ifTrue: [ value size ]
		  ifFalse: [ JSONPathNothing uniqueInstance ]
]
