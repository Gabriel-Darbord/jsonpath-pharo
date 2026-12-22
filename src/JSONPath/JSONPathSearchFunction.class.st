"
I am `search`: whether a part of the string matches the regular expression.
"
Class {
	#name : 'JSONPathSearchFunction',
	#superclass : 'JSONPathRegexpFunction',
	#category : 'JSONPath-Functions',
	#package : 'JSONPath',
	#tag : 'Functions'
}

{ #category : 'accessing' }
JSONPathSearchFunction class >> functionName [

	^ 'search'
]

{ #category : 'evaluating' }
JSONPathSearchFunction >> does: aRegexp accept: aString [

	^ aRegexp isFoundIn: aString
]
