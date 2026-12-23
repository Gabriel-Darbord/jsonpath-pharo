"
I am signaled for an edit that cannot be made on a document. The document is unchanged, and no part of the edit was made. My subclasses say why.

	[ '$' asJSONPath removeIn: #( 1 ) ]
		on: JSONPathEditError
		do: [ :error | error messageText ]
"
Class {
	#name : 'JSONPathEditError',
	#superclass : 'Error',
	#category : 'JSONPath-Errors',
	#package : 'JSONPath',
	#tag : 'Errors'
}

{ #category : 'testing' }
JSONPathEditError class >> isAbstract [

	^ self == JSONPathEditError
]
