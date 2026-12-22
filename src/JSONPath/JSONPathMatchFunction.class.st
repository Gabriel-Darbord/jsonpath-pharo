"
I am `match`: whether the whole string matches the regular expression.

	'$[?match(@, ""a.*"")]' asJSONPath valuesIn: #( 'abc' 'bac' ). ""#('abc')""
"
Class {
	#name : 'JSONPathMatchFunction',
	#superclass : 'JSONPathRegexpFunction',
	#category : 'JSONPath-Functions',
	#package : 'JSONPath',
	#tag : 'Functions'
}

{ #category : 'accessing' }
JSONPathMatchFunction class >> functionName [

	^ 'match'
]

{ #category : 'evaluating' }
JSONPathMatchFunction >> does: aRegexp accept: aString [

	^ aRegexp matches: aString
]
