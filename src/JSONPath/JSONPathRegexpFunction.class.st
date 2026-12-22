"
I apply a regular expression, my second argument, to a string, my first one. The regular expression is an I-Regexp, see JSONPathRegexp.

I do not hold when one of them is not a string, or when the second one is not an I-Regexp. RFC 9535 says that this is no error.

	'$[?search(@, ""[0-9]"")]' asJSONPath valuesIn: #( 'a1' 'b' 1 ). ""#('a1')""
"
Class {
	#name : 'JSONPathRegexpFunction',
	#superclass : 'JSONPathFunction',
	#category : 'JSONPath-Functions',
	#package : 'JSONPath',
	#tag : 'Functions'
}

{ #category : 'accessing' }
JSONPathRegexpFunction class >> parameterTypes [

	^ #( #value #value )
]

{ #category : 'accessing' }
JSONPathRegexpFunction class >> resultType [

	^ #logical
]

{ #category : 'evaluating' }
JSONPathRegexpFunction >> does: aRegexp accept: aString [

	^ self subclassResponsibility
]

{ #category : 'evaluating' }
JSONPathRegexpFunction >> holdsFor: aNode in: anEvaluation [

	| string pattern |
	string := arguments first valueFor: aNode in: anEvaluation.
	string isString ifFalse: [ ^ false ].
	pattern := arguments second valueFor: aNode in: anEvaluation.
	pattern isString ifFalse: [ ^ false ].
	^ (anEvaluation regexpFor: pattern) ifNil: [ false ] ifNotNil: [ :regexp | self does: regexp accept: string ]
]
